import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:astara/common/widgets/loading/app_circular_progress.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_asset_server.dart';
import 'package:astara/presentation/film/film_narration_export.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_chart_identity.dart';
import 'package:astara/presentation/film/model/film_chart_payload.dart';
import 'package:astara/presentation/film/widgets/film_status_panel.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

bool _hasEnglishPeriodMeaning(ChartLifePeriod period) {
  final text = period.meaning?['en'];
  return text != null &&
      text.trim().isNotEmpty &&
      period.children.every(_hasEnglishPeriodMeaning);
}

/// Hosts the WebView scene with the authenticated user's chart payload.
class FilmScreen extends StatefulWidget {
  /// Creates the Film tab, pausing its scene whenever it is not selected.
  const FilmScreen({
    required this.isActive,
    required this.chartIdentity,
    super.key,
  });

  /// Whether the Home shell currently has the Film destination selected.
  final bool isActive;

  /// Authenticated user and birth inputs that own the provided chart bloc.
  final FilmChartIdentity chartIdentity;

  @override
  State<FilmScreen> createState() => _FilmScreenState();
}

class _FilmScreenState extends State<FilmScreen>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  static const _filmLocaleTag = 'en-US';

  FilmAssetServer? _assetServer;
  FilmNarrationExport? _narrationExport;
  WebViewController? _controller;
  bool _appForeground = true;
  bool _pageLoaded = false;
  bool _webReady = false;
  bool _chartSent = false;
  bool _chartRendered = false;
  bool _loadFailed = false;
  String? _localeTag;
  String? _lastChartPayload;
  PartnerChartResult? _filmEnglishSourceChart;
  PartnerChartResult? _filmEnglishChart;
  Future<PartnerChartResult?>? _filmEnglishChartRequest;
  int _loadGeneration = 0;
  int _chartSendGeneration = 0;
  Future<void> _javascriptQueue = Future<void>.value();
  bool _webViewClosing = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appForeground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    unawaited(_openFilm());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_localeTag != _filmLocaleTag) {
      _localeTag = _filmLocaleTag;
      _lastChartPayload = null;
      _chartSent = false;
      _chartRendered = false;
      unawaited(_sendChartIfReady());
    }
  }

  @override
  void didUpdateWidget(covariant FilmScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) unawaited(_syncActivity());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appForeground = state == AppLifecycleState.resumed;
    unawaited(_syncActivity());
  }

  Future<void> _openFilm() async {
    final generation = ++_loadGeneration;
    _webViewClosing = false;
    final assetServer = FilmAssetServer();
    try {
      final uri = await assetServer.start();
      if (!mounted || generation != _loadGeneration) {
        await assetServer.close();
        return;
      }

      var creationParams = const PlatformWebViewControllerCreationParams();
      if (WebViewPlatform.instance is WebKitWebViewPlatform) {
        creationParams =
            WebKitWebViewControllerCreationParams.fromPlatformWebViewControllerCreationParams(
              creationParams,
              mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
              allowsInlineMediaPlayback: true,
            );
      }

      final controller = WebViewController.fromPlatformCreationParams(
        creationParams,
      );
      if (controller.platform is AndroidWebViewController) {
        await (controller.platform as AndroidWebViewController)
            .setMediaPlaybackRequiresUserGesture(false);
      }
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(Colors.black);
      await controller.addJavaScriptChannel(
        'AstaraFilmChannel',
        onMessageReceived: (message) => _onBridgeMessage(message.message),
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final nextUri = Uri.tryParse(request.url);
            return nextUri != null && nextUri.origin == uri.origin
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
          onPageFinished: (_) {
            if (!mounted || generation != _loadGeneration) return;
            setState(() => _pageLoaded = true);
            unawaited(_syncActivity());
            unawaited(_sendChartIfReady());
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame != true ||
                !mounted ||
                generation != _loadGeneration) {
              return;
            }
            setState(() => _loadFailed = true);
          },
        ),
      );

      _assetServer = assetServer;
      _controller = controller;
      _narrationExport = FilmNarrationExport(
        assetServer: assetServer,
        baseUri: uri,
        runJavaScript: (script) => _runFilmJavaScript(
          script,
          controller: controller,
          generation: generation,
        ),
      );
      await controller.loadRequest(uri);
      if (mounted && generation == _loadGeneration) setState(() {});
    } catch (_) {
      if (generation == _loadGeneration && _assetServer == assetServer) {
        final narration = _narrationExport;
        _narrationExport = null;
        _assetServer = null;
        unawaited(narration?.dispose());
      }
      await assetServer.close();
      if (!mounted || generation != _loadGeneration) return;
      setState(() => _loadFailed = true);
    }
  }

  void _onBridgeMessage(String message) {
    if (message.startsWith('{')) {
      try {
        final payload = jsonDecode(message);
        if (payload is Map<String, dynamic>) {
          unawaited(_narrationExport?.handleWebMessage(payload));
          return;
        }
      } on FormatException {
        // Continue handling the existing simple Film lifecycle messages.
      }
    }
    switch (message) {
      case 'ready':
        if (!_webReady) {
          setState(() => _webReady = true);
          unawaited(_syncActivity());
        }
        unawaited(_sendChartIfReady());
      case 'chartRendered':
        if (!_chartRendered) setState(() => _chartRendered = true);
        unawaited(_syncActivity());
    }
  }

  Future<void> _sendChartIfReady() async {
    if (!mounted || !_pageLoaded || !_webReady) return;
    final generation = ++_chartSendGeneration;
    final controller = _controller;
    if (controller == null) return;

    final user = context.read<AuthBloc>().state.user;
    if (filmChartIdentity(user) != widget.chartIdentity) {
      ++_chartSendGeneration;
      _chartSent = false;
      _chartRendered = false;
      unawaited(_clearChartInWeb());
      return;
    }
    final sourceChart = context.read<LifeMapChartBloc>().state.chart;
    if (sourceChart == null || user == null) {
      ++_chartSendGeneration;
      _chartSent = false;
      _chartRendered = false;
      unawaited(_clearChartInWeb());
      return;
    }

    if (filmChartIdentity(user) != widget.chartIdentity) return;
    final chart = await _chartForFilm(sourceChart);
    if (!mounted ||
        generation != _chartSendGeneration ||
        context.read<LifeMapChartBloc>().state.chart != sourceChart ||
        filmChartIdentity(context.read<AuthBloc>().state.user) !=
            widget.chartIdentity) {
      return;
    }

    final payload = FilmChartPayload.fromChart(
      chart: chart,
      birthTimeVerified: widget.chartIdentity.birthTimeVerified,
      locale: _filmLocaleTag,
      referenceDate: DateTime.now(),
      birthDate: widget.chartIdentity.birthDate,
      birthHour: widget.chartIdentity.birthHour,
      birthMinute: widget.chartIdentity.birthMinute,
      birthTimezone: widget.chartIdentity.birthTimezone,
      birthLatitude: widget.chartIdentity.birthLatitude,
      birthLongitude: widget.chartIdentity.birthLongitude,
    ).toJson();
    final payloadJson = jsonEncode(payload);
    if (_chartSent && _lastChartPayload == payloadJson) return;

    _chartSent = false;
    _chartRendered = false;
    if (mounted) setState(() {});
    try {
      await _runFilmJavaScript(
        'window.AstaraFilm.setChart(JSON.parse(${jsonEncode(payloadJson)}));',
        controller: controller,
        generation: _loadGeneration,
      );
      if (!mounted || generation != _chartSendGeneration) return;
      if (context.read<LifeMapChartBloc>().state.chart != sourceChart ||
          filmChartIdentity(context.read<AuthBloc>().state.user) !=
              widget.chartIdentity) {
        unawaited(_clearChartInWeb());
        return;
      }
      _lastChartPayload = payloadJson;
      setState(() => _chartSent = true);
    } on PlatformException {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<PartnerChartResult> _chartForFilm(
    PartnerChartResult sourceChart,
  ) async {
    if (_filmEnglishSourceChart != sourceChart) {
      _filmEnglishSourceChart = sourceChart;
      _filmEnglishChart = null;
      _filmEnglishChartRequest = null;
    }
    if (sourceChart.mode != AstrologyMode.vedic ||
        !widget.chartIdentity.birthTimeVerified ||
        sourceChart.lifePeriods.isEmpty ||
        sourceChart.lifePeriods.every(_hasEnglishPeriodMeaning)) {
      return sourceChart;
    }
    final cached = _filmEnglishChart;
    if (cached != null) return cached;

    final request = _filmEnglishChartRequest ??= context
        .read<LifeMapChartBloc>()
        .loadEnglishChartForFilm();
    try {
      final englishChart = await request;
      if (!mounted ||
          context.read<LifeMapChartBloc>().state.chart != sourceChart ||
          filmChartIdentity(context.read<AuthBloc>().state.user) !=
              widget.chartIdentity) {
        return sourceChart;
      }
      if (englishChart != null &&
          englishChart.mode == sourceChart.mode &&
          (sourceChart.lifePeriods.isEmpty ||
              englishChart.lifePeriods.isNotEmpty)) {
        _filmEnglishChart = englishChart;
        return englishChart;
      }
    } on AppFailure {
      // The current chart still supplies the periods for an English fallback.
    }
    return sourceChart;
  }

  Future<void> _clearChartInWeb() async {
    final controller = _controller;
    if (!_pageLoaded || !_webReady || controller == null) return;
    try {
      await _runFilmJavaScript(
        'window.AstaraFilm?.clearChart?.();',
        controller: controller,
        generation: _loadGeneration,
      );
    } on PlatformException {
      // The platform view may be closing while its chart is being cleared.
    }
  }

  Future<void> _syncActivity() async {
    if (!_pageLoaded || !_webReady) return;
    final controller = _controller;
    if (controller == null) return;
    final active = widget.isActive && _appForeground;
    try {
      await _runFilmJavaScript(
        'window.astaraFilmSetActive?.($active);',
        controller: controller,
        generation: _loadGeneration,
      );
    } on PlatformException {
      // The platform view may be closing while the Home shell changes tabs.
    }
  }

  Future<void> _runFilmJavaScript(
    String script, {
    required WebViewController controller,
    required int generation,
  }) {
    if (!mounted ||
        _webViewClosing ||
        generation != _loadGeneration ||
        !identical(controller, _controller)) {
      return Future<void>.value();
    }
    final operation = _javascriptQueue.then((_) async {
      if (!mounted ||
          _webViewClosing ||
          generation != _loadGeneration ||
          !identical(controller, _controller)) {
        return;
      }
      await controller.runJavaScript(script);
    });
    _javascriptQueue = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  void _chartStateChanged(BuildContext context, LifeMapChartState state) {
    if (state.chart == null) {
      ++_chartSendGeneration;
      _filmEnglishSourceChart = null;
      _filmEnglishChart = null;
      _filmEnglishChartRequest = null;
      _lastChartPayload = null;
      _chartSent = false;
      _chartRendered = false;
      unawaited(_clearChartInWeb());
      if (mounted) setState(() {});
      return;
    }
    unawaited(_sendChartIfReady());
  }

  void _authStateChanged(BuildContext context, AuthState _) {
    ++_chartSendGeneration;
    _filmEnglishSourceChart = null;
    _filmEnglishChart = null;
    _filmEnglishChartRequest = null;
    _lastChartPayload = null;
    _chartSent = false;
    _chartRendered = false;
    unawaited(_clearChartInWeb());
    if (mounted) setState(() {});
  }

  Future<void> _retryFilm() async {
    _webViewClosing = true;
    ++_loadGeneration;
    ++_chartSendGeneration;
    await _javascriptQueue;
    final oldServer = _assetServer;
    _assetServer = null;
    final oldNarration = _narrationExport;
    _narrationExport = null;
    _controller = null;
    _pageLoaded = false;
    _webReady = false;
    _chartSent = false;
    _chartRendered = false;
    _lastChartPayload = null;
    setState(() => _loadFailed = false);
    await oldNarration?.dispose();
    await oldServer?.close();
    if (mounted) await _openFilm();
  }

  void _retryChart(BuildContext context) {
    context.read<LifeMapChartBloc>().add(const LifeMapChartEvent.refreshed());
  }

  @override
  void dispose() {
    _webViewClosing = true;
    ++_loadGeneration;
    ++_chartSendGeneration;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_narrationExport?.dispose());
    unawaited(_assetServer?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;

    return MultiBlocListener(
      listeners: [
        BlocListener<LifeMapChartBloc, LifeMapChartState>(
          listenWhen: (previous, current) =>
              previous.status != current.status ||
              previous.chart != current.chart,
          listener: _chartStateChanged,
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              filmChartIdentity(previous.user) !=
              filmChartIdentity(current.user),
          listener: _authStateChanged,
        ),
      ],
      child: Builder(
        builder: (context) {
          final chartState = context.watch<LifeMapChartBloc>().state;
          final chart = chartState.chart;
          final chartIdentityCurrent =
              filmChartIdentity(context.read<AuthBloc>().state.user) ==
              widget.chartIdentity;
          final chartUnavailable =
              chartState.status == AppBlocStatus.success && chart == null;
          final chartFailed = chartState.status == AppBlocStatus.failure;
          final waitingForFilm =
              chart != null &&
              (!_pageLoaded || !_webReady || !_chartSent || !_chartRendered);
          final showingLoading =
              !_loadFailed &&
              (!chartIdentityCurrent || chartState.isBusy || waitingForFilm);
          final showChartMessage =
              !_loadFailed &&
              chartIdentityCurrent &&
              (chartUnavailable || chartFailed);

          return ColoredBox(
            key: FilmKey.screen,
            color: Colors.black,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_controller case final controller?)
                  WebViewWidget(key: FilmKey.webView, controller: controller),
                if (showingLoading)
                  Center(
                    key: FilmKey.loading,
                    child: AppCircularProgress(size: 24.r),
                  ),
                if (_loadFailed)
                  FilmStatusPanel(
                    message: l10n.filmLoadFailed,
                    messageKey: FilmKey.loadError,
                    retryLabel: l10n.tryAgain,
                    onRetry: _retryFilm,
                    retryKey: FilmKey.retryButton,
                  ),
                if (showChartMessage)
                  FilmStatusPanel(
                    message: chartUnavailable
                        ? l10n.filmChartUnavailable
                        : l10n.filmLoadFailed,
                    messageKey: chartUnavailable
                        ? FilmKey.chartUnavailable
                        : FilmKey.loadError,
                    retryLabel: l10n.tryAgain,
                    onRetry: () => _retryChart(context),
                    retryKey: FilmKey.retryButton,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
