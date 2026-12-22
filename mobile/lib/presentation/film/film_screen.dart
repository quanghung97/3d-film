import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/toast/app_toast_type.dart';
import 'package:astara/data/film/film_voice_catalog.dart';
import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/conversation/entities/conversation_transit.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/film/film_locale.dart';
import 'package:astara/domain/film/film_manifest.dart';
import 'package:astara/domain/film/film_preferences.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/storage/film_preferences_store.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:astara/domain/film/i_film_repository.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:astara/common/widgets/loading/app_circular_progress.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_asset_server.dart';
import 'package:astara/presentation/film/film_device_voices.dart';
import 'package:astara/presentation/film/film_narration_controller.dart';
import 'package:astara/presentation/film/film_onnx_voice.dart';
import 'package:astara/presentation/film/film_voice_host.dart';
import 'package:astara/presentation/film/film_sky_bridge.dart';
import 'package:astara/presentation/film/film_upcoming_bridge.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_chart_identity.dart';
import 'package:astara/presentation/film/model/film_chart_payload.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_chrome.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_credits_sheet.dart';
import 'package:astara/presentation/film/widgets/film_status_panel.dart';
import 'package:astara/presentation/film/widgets/film_voice_sheet.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

/// Hosts the WebView scene with the authenticated user's chart payload.
class FilmScreen extends StatefulWidget {
  /// Creates the Film tab, pausing its scene whenever it is not selected.
  const FilmScreen({
    required this.isActive,
    required this.chartIdentity,
    this.nativeChrome = false,
    this.localOverview = false,
    this.downloadMissingVoicePack = false,
    this.onOpenSidebar,
    this.repository,
    this.skyRepository,
    this.upcomingRepository,
    this.voicePack,
    this.upcomingEvent,
    this.voiceBridgeFactory,
    super.key,
  });

  /// Whether the Home shell currently has the Film destination selected.
  final bool isActive;
  final bool nativeChrome;

  /// Builds a short Film from the Birth Chart already loaded on the device.
  final bool localOverview;

  /// Downloads the Film language pack when narration first needs it.
  final bool downloadMissingVoicePack;
  final VoidCallback? onOpenSidebar;

  /// Authenticated user and birth inputs that own the provided chart bloc.
  final FilmChartIdentity chartIdentity;

  /// Content source supplied by the authenticated Home route.
  final IFilmRepository? repository;

  /// Supplies live sky samples to the chart WebView.
  final IFilmSkyRepository? skyRepository;
  final IFilmUpcomingRepository? upcomingRepository;

  /// Opens the single event selected in the Flutter Home list.
  final ({String id, int at, String language})? upcomingEvent;

  /// The local Film voice asset store, supplied by device tests when isolated.
  final FilmVoicePackStore? voicePack;

  /// Allows a device journey to supply deterministic voice replies.
  final FilmOnnxVoice Function(Future<void> Function(String))?
  voiceBridgeFactory;

  @override
  State<FilmScreen> createState() => _FilmScreenState();
}

class _FilmScreenState extends State<FilmScreen>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  final _voicePacks = <String, FilmVoicePackStore>{};
  bool _voiceSheetOpen = false;
  bool _nativeSettingsOpen = false;
  bool _questionOpen = false;
  FilmAssetServer? _assetServer;
  FilmNarrationController? _narration;
  FilmSkyBridge? _skyBridge;
  FilmUpcomingBridge? _upcomingBridge;
  bool _webHandlesBack = false;
  WebViewController? _controller;
  bool _appForeground = true;
  bool _pageLoaded = false;
  bool _webReady = false;
  bool _chartSent = false;
  bool _chartRendered = false;
  bool _upcomingEventOpened = false;
  bool _loadFailed = false;
  final _filmUi = ValueNotifier<FilmUiState?>(null);
  String _filmLocale = 'en';
  FilmReadingVoice? _voiceOverride;
  String? _loadingVoiceLocale;
  FilmLineStyle _lineStyle = FilmLineStyle.blue;
  FilmPreferencesStore? _preferences;
  bool _preferencesLoaded = false;
  CancelToken? _preferenceDownload;
  double _storyTextScale = 1;
  StreamSubscription<FilmManifest>? _filmSubscription;
  bool _filmRequested = false;
  ({String owner, String slot, String chart, bool Function() sessionCurrent})?
  _filmCacheScope;
  FilmManifest? _manifestToCache;
  FilmManifest? _validatedManifest;
  ({String filmId, double seconds, bool playing})? _playbackCheckpoint;
  bool _rendererRecoveryAttempted = false;
  bool _recoveringRenderer = false;
  bool _restoringCachedManifest = false;
  FilmAction? _playWhenReady;
  int _filmGeneration = 0;
  String? _lastChartPayload;
  int _loadGeneration = 0;
  int _chartSendGeneration = 0;
  ({int generation, String payload, PartnerChartResult source})?
  _pendingChartSend;
  Future<void> _javascriptQueue = Future<void>.value();
  final _pendingRendererCommands = <Completer<void>>{};
  bool _webViewClosing = false;
  bool get _sendingChart =>
      _pendingChartSend?.generation == _chartSendGeneration;
  bool get _waitForVoice =>
      widget.localOverview || widget.downloadMissingVoicePack;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appForeground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if ((widget.nativeChrome, widget.chartIdentity.userId) case (
      true,
      final String userId,
    )) {
      _preferences = FilmPreferencesStore(userId);
      unawaited(_restorePreferences());
    } else {
      _preferencesLoaded = true;
    }
    unawaited(_openFilm());
  }

  Future<void> _restorePreferences() async {
    final preferences = _preferences!;
    try {
      final style = await preferences.readStyle();
      if (!mounted) return;
      _lineStyle = style;
    } catch (_) {
      // Film can use the app language and default style if storage is unavailable.
    }
    if (!mounted) return;
    while (mounted) {
      final locale = _filmLocale;
      await _restoreVoice(locale);
      if (locale == _filmLocale) break;
    }
    if (!mounted) return;
    setState(() => _preferencesLoaded = true);
    unawaited(_sendChartIfReady());
  }

  Future<void> _restoreVoice(String locale) async {
    _loadingVoiceLocale = locale;
    FilmReadingVoice? voice;
    try {
      final name = await _preferences?.readVoice(locale);
      if (name != null) {
        final options = await filmVoiceOptions(locale, preferredVoice: name);
        voice = options.where((option) => option.name == name).firstOrNull;
      }
    } on Exception {
      // The language's default narrator is available if storage cannot be read.
    }
    if (!mounted || _filmLocale != locale) return;
    setState(() {
      _voiceOverride = voice;
      _loadingVoiceLocale = null;
    });
  }

  void _useFilmLocale() {
    final locale = normalizeFilmLocale(
      Localizations.localeOf(context).languageCode,
    );
    if (_filmLocale == locale) return;
    _filmLocale = locale;
    _voiceOverride = null;
    ++_chartSendGeneration;
    _invalidateManifest();
    _lastChartPayload = null;
    _chartSent = false;
    _chartRendered = false;
    _upcomingEventOpened = false;
  }

  Future<void> _changeVoice(
    FilmReadingVoice voice,
    ValueChanged<double> progress,
  ) async {
    if (voice.locale != _filmLocale) return;
    final pack = voice.usesDevice ? null : _voicePackFor(voice.locale);
    final previous = _voiceOverride ?? FilmReadingVoice.defaultFor(_filmLocale);
    final token = CancelToken();
    _preferenceDownload = token;
    try {
      final needsInstall = pack != null && !await pack.isInstalled();
      if (needsInstall) {
        progress(0);
        await pack.install(
          cancelToken: token,
          onProgress: (bytes) =>
              progress((bytes / pack.downloadBytes).clamp(0.0, 1.0)),
        );
      }
      if (!mounted || _filmLocale != voice.locale) return;
      await _preferences?.saveVoice(voice);
      if (!mounted || _filmLocale != voice.locale) return;
      setState(() => _voiceOverride = voice);
      if (previous.name != voice.name || needsInstall) {
        await _narration?.refreshVoice(voice.locale);
      }
    } finally {
      if (_preferenceDownload == token) _preferenceDownload = null;
    }
  }

  Future<void> _changeStyle(FilmLineStyle style) async {
    await _preferences?.saveStyle(style);
    if (!mounted) return;
    setState(() => _lineStyle = style);
    final controller = _controller;
    if (_webReady && controller != null) {
      await _runFilmJavaScript(
        'window.AstaraFilm?.setLineStyle?.(${jsonEncode(style.name)});',
        controller: controller,
        generation: _loadGeneration,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Unitless ratio passed to the WebView. Its panel owns all text geometry.
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    if (_storyTextScale != textScale) {
      _storyTextScale = textScale;
      unawaited(_syncUpcomingTextScale());
    }
    final previous = _filmLocale;
    _useFilmLocale();
    if (previous != _filmLocale && _preferencesLoaded) {
      unawaited(_restoreVoice(_filmLocale).then((_) => _sendChartIfReady()));
    }
  }

  @override
  void didUpdateWidget(covariant FilmScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      unawaited(_syncActivity());
      if (widget.isActive) unawaited(_requestManifest());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appForeground = state == AppLifecycleState.resumed;
    unawaited(_syncActivity());
    if (_appForeground) {
      _openUpcomingIfReady();
      unawaited(_requestManifest());
    }
  }

  Future<void> _openFilm() async {
    if (WebViewPlatform.instance == null) {
      setState(() => _loadFailed = true);
      return;
    }
    final generation = ++_loadGeneration;
    _webViewClosing = false;
    final playbackCache = context.read<IFilmPlaybackCache?>();
    final previousServer = _assetServer;
    final assetServer =
        previousServer ??
        FilmAssetServer(
          voicePackFor: _voicePackFor,
          nativeChrome: widget.nativeChrome,
        );
    try {
      final base = await assetServer.start();
      final uri = _rendererRecoveryAttempted
          ? base.replace(
              queryParameters: {...base.queryParameters, 'recovery': '1'},
            )
          : base;
      if (!mounted || generation != _loadGeneration) {
        if (previousServer == null) await assetServer.close();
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
        onMessageReceived: (message) {
          if (mounted && generation == _loadGeneration) {
            _onBridgeMessage(message.message);
          }
        },
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final nextUri = Uri.tryParse(request.url);
            return nextUri != null &&
                    nextUri.scheme == uri.scheme &&
                    nextUri.host == uri.host &&
                    nextUri.port == uri.port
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
            appTalker.warning(
              'Film renderer failed (${error.errorType}, ${error.errorCode}, load $generation)',
            );
            if (error.errorType ==
                    WebResourceErrorType.webContentProcessTerminated ||
                error.errorType == WebResourceErrorType.webViewInvalidated) {
              unawaited(_recoverRenderer());
            } else {
              setState(() => _loadFailed = true);
            }
          },
        ),
      );

      if (!mounted || generation != _loadGeneration) {
        if (previousServer == null) await assetServer.close();
        return;
      }
      _assetServer = assetServer;
      _controller = controller;
      _narration ??= FilmNarrationController(
        voicePackFor: _voicePackFor,
        selectedVoice: () => _voiceOverride,
        downloadMissingVoicePack: _waitForVoice,
        playbackCache: playbackCache,
        cacheScope: () {
          final scope = _filmCacheScope;
          return scope != null && scope.sessionCurrent()
              ? (owner: scope.owner, slot: scope.slot, chart: scope.chart)
              : null;
        },
        runJavaScript: _runNarrationJavaScript,
        voice:
            widget.voiceBridgeFactory?.call(_runNarrationJavaScript) ??
            FilmVoiceHost(assetServer).voice,
      );
      if (widget.skyRepository case final repository?) {
        _skyBridge = FilmSkyBridge(
          repository,
          runJavaScript: (script) => _runFilmJavaScript(
            script,
            controller: controller,
            generation: generation,
          ),
        );
      }
      if (widget.upcomingRepository case final repository?) {
        _upcomingBridge = FilmUpcomingBridge(
          repository,
          runJavaScript: (script) => _runFilmJavaScript(
            script,
            controller: controller,
            generation: generation,
          ),
        );
      }
      await controller.loadRequest(uri);
      if (mounted && generation == _loadGeneration) setState(() {});
    } catch (_) {
      if (previousServer == null &&
          generation == _loadGeneration &&
          _assetServer == assetServer) {
        final narration = _narration;
        _skyBridge?.cancel();
        _upcomingBridge?.cancel();
        _skyBridge = null;
        _upcomingBridge = null;
        _narration = null;
        _assetServer = null;
        unawaited(narration?.dispose());
      }
      if (previousServer == null) await assetServer.close();
      if (!mounted || generation != _loadGeneration) return;
      setState(() => _loadFailed = true);
    }
  }

  void _onBridgeMessage(String message) {
    if (message.startsWith('{')) {
      try {
        final payload = jsonDecode(message);
        if (payload is Map<String, dynamic>) {
          if (payload['type'] == 'film.rendererLost') {
            unawaited(_recoverRenderer());
            return;
          }
          if (payload['type'] == 'film.playback') {
            if (payload['active'] == false) {
              if (!_recoveringRenderer) _playbackCheckpoint = null;
            } else if (payload case {
              'filmId': final String filmId,
              'seconds': final num seconds,
              'playing': final bool playing,
            } when seconds.isFinite && seconds >= 0) {
              _playbackCheckpoint = (
                filmId: filmId,
                seconds: seconds.toDouble(),
                playing: playing,
              );
            }
            return;
          }
          if (payload case {
            'type': 'film.manifestRejected',
            'generation': final int generation,
          }) {
            if (generation == _filmGeneration) {
              _manifestToCache = null;
              if (_restoringCachedManifest) {
                if (_recoveringRenderer) {
                  _validatedManifest = null;
                  _playbackCheckpoint = null;
                  _recoveringRenderer = false;
                  unawaited(_narration?.clear());
                }
                _restoringCachedManifest = false;
                _filmRequested = false;
                unawaited(_requestManifest(skipCache: true));
              } else {
                _showManifestFailure(
                  const AppFailure(AppFailureReason.filmInvalidManifest),
                );
              }
            }
            return;
          }
          if (widget.nativeChrome && payload['type'] == 'film.ui') {
            if (_chartSent || _sendingChart) {
              final ui = FilmUiState(payload);
              _filmUi.value = ui;
              final queuedPlay = _playWhenReady;
              if (queuedPlay != null) {
                if ((ui.view != FilmView.overview &&
                        ui.view != FilmView.reading) ||
                    ui.playStatus == FilmPlayStatus.failed ||
                    ui.playStatus == FilmPlayStatus.unavailable) {
                  _playWhenReady = null;
                } else if (ui.playStatus == FilmPlayStatus.voiceFailed) {
                  _playWhenReady = null;
                  _showPlaybackToast(ui.playStatus);
                } else if (ui.active && ui.playStatus == FilmPlayStatus.ready) {
                  _playWhenReady = null;
                  _nativeAction(queuedPlay);
                }
              }
            }
            return;
          }
          if (widget.nativeChrome && payload['type'] == 'film.credits') {
            if (widget.isActive && _appForeground) {
              unawaited(
                AppBottomSheet.show<void>(
                  context: context,
                  builder: (_) => FilmCreditsSheet(
                    key: FilmKey.creditsSheet,
                    entries: payload.objects('entries').toList(),
                  ),
                ),
              );
            }
            return;
          }
          if (payload case {
            'type': 'film.back',
            'enabled': final bool enabled,
          }) {
            if (_webHandlesBack != enabled) {
              setState(() => _webHandlesBack = enabled);
            }
            return;
          }
          if (_skyBridge?.handleMessage(payload) ?? false) return;
          if (_upcomingBridge?.handleMessage(payload) ?? false) return;
          if (_handleQuestion(payload)) return;
          if (payload['type'] == 'narration.prepare') {
            final cached = _restoringCachedManifest;
            _restoringCachedManifest = false;
            _cacheValidatedManifest(payload['filmId'], persist: !cached);
            if (_recoveringRenderer) {
              unawaited(_restoreRendererNarration(payload));
              return;
            }
          }
          unawaited(_narration?.handleWebMessage(payload));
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
      case 'retryManifest':
        unawaited(_requestManifest(retry: true));
      case 'voiceSettings':
        unawaited(_openVoiceSettings());
      case 'chartRendered':
        if (!_chartRendered) setState(() => _chartRendered = true);
        unawaited(_syncActivity());
        _openUpcomingIfReady();
    }
  }

  Future<void> _runNarrationJavaScript(String script) async {
    final controller = _controller;
    final generation = _loadGeneration;
    if (controller == null || !_webReady || _webViewClosing) return;
    try {
      await _runFilmJavaScript(
        script,
        controller: controller,
        generation: generation,
      );
    } on PlatformException catch (error) {
      if (mounted && generation == _loadGeneration && !_webViewClosing) {
        appTalker.warning(
          'Film narration renderer bridge failed (${error.code})',
        );
        // Native audio can keep its completed WAVs even if its renderer died.
        unawaited(_recoverRenderer());
      }
    }
  }

  Future<void> _restoreRendererNarration(Map<String, dynamic> payload) async {
    final narration = _narration;
    final filmId = payload['filmId'];
    final load = _loadGeneration;
    if (narration == null || filmId is! String) return;
    await narration.handleWebMessage(payload);
    if (!mounted || load != _loadGeneration || !_recoveringRenderer) return;
    final restored = await narration.restoreRenderer(filmId);
    if (!mounted || load != _loadGeneration || !_recoveringRenderer) return;
    final checkpoint = _playbackCheckpoint;
    _recoveringRenderer = false;
    if (restored && checkpoint?.filmId == filmId) {
      final saved = checkpoint!;
      await _runNarrationJavaScript(
        'window.AstaraFilm?.restorePlayback?.(${jsonEncode(filmId)}, ${saved.seconds}, ${saved.playing && widget.isActive && _appForeground});',
      );
    }
  }

  void _openUpcomingIfReady() {
    final event = widget.upcomingEvent;
    if (event == null ||
        _upcomingEventOpened ||
        !_appForeground ||
        !_chartRendered ||
        !_chartSent) {
      return;
    }
    _upcomingEventOpened = true;
    _nativeAction(FilmAction.openUpcomingEvent, {
      'id': event.id,
      'at': event.at,
      'language': event.language,
    });
  }

  void _nativeAction(FilmAction action, [Object? value]) {
    final controller = _controller;
    if (controller == null ||
        (!_chartSent && !_sendingChart) ||
        !widget.isActive) {
      return;
    }
    if (action == FilmAction.retryNarration) {
      unawaited(_retryNarration(controller));
      return;
    }
    final ui = _filmUi.value;
    final status = ui?.playStatus;
    // Film playback always starts with its narration, never as a silent scene.
    if ((action == FilmAction.play || action == FilmAction.replayFilm) &&
        ui?.playing != true &&
        status != FilmPlayStatus.ready) {
      if (status == FilmPlayStatus.pending ||
          status == FilmPlayStatus.preparing) {
        if (_playWhenReady == null) _showPlaybackToast(status);
        _playWhenReady = action;
        if (!widget.localOverview) unawaited(_requestManifest());
      } else {
        _showPlaybackToast(status);
      }
      return;
    }
    if (action == FilmAction.reading ||
        action == FilmAction.sky ||
        action == FilmAction.upcoming ||
        action == FilmAction.overview) {
      _playWhenReady = null;
    }
    unawaited(
      _runFilmJavaScript(
        'window.AstaraFilm?.nativeAction?.(${jsonEncode(action.name)},${jsonEncode(value)});',
        controller: controller,
        generation: _loadGeneration,
      ).onError<PlatformException>((_, _) {}),
    );
  }

  Future<void> _retryNarration(WebViewController controller) async {
    final generation = _loadGeneration;
    try {
      await _runFilmJavaScript(
        'window.AstaraFilm?.retryNarration?.();',
        controller: controller,
        generation: generation,
      );
    } on PlatformException {
      return;
    }
    if (!mounted || generation != _loadGeneration) return;
    _playWhenReady = FilmAction.play;
    _showPlaybackToast(FilmPlayStatus.preparing);
    await _narration?.retryPreparation();
  }

  void _showPlaybackToast(FilmPlayStatus? status) {
    if (!mounted || !widget.isActive || !_appForeground) return;
    final l10n = AppLocalizations.of(context)!;
    final unavailable = _filmUi.value?.labels.text('unavailable') ?? '';
    final (message, type) = switch (status) {
      FilmPlayStatus.voiceFailed => (
        l10n.filmNarrationFailed,
        AppToastType.error,
      ),
      FilmPlayStatus.failed => (l10n.filmGenerationFailed, AppToastType.error),
      FilmPlayStatus.unavailable => (
        unavailable.isEmpty ? l10n.filmChartUnavailable : unavailable,
        AppToastType.warning,
      ),
      FilmPlayStatus.pending => (l10n.filmGenerating, AppToastType.info),
      _ => (l10n.filmNarrationPreparing, AppToastType.info),
    };
    AppToast.show(
      message: message,
      type: type,
      duration: const Duration(seconds: 4),
      messageKey: FilmKey.playbackToast,
    );
  }

  bool _handleQuestion(Map<String, dynamic> payload) {
    switch (payload) {
      case {
        'type': 'film.ask.reading',
        'question': final String question,
        'mode': final String mode,
      }:
        if (context.read<LifeMapChartBloc>().state.chart?.mode.wireValue ==
            mode) {
          unawaited(_openQuestion(question));
        }
        return true;
      case {
        'type': 'film.ask.upcoming',
        'atUtcMs': final int atUtcMs,
        'eventId': final String eventId,
        'topicId': final String topicId,
      }:
        final selection = _upcomingBridge?.questionTopic(
          atUtcMs: atUtcMs,
          eventId: eventId,
          topicId: topicId,
        );
        if (selection case (card: final card, topic: final topic)) {
          unawaited(
            _openQuestion(
              topic.chatQuestion,
              transit: ConversationTransit(
                eventId: card.id,
                title: card.masterTitle,
                planet:
                    card.scene?.aspect?.actorBodyId ??
                    card.scene?.bodyIds.firstOrNull ??
                    AstrologyPlanet.unknown,
                occursAt: card.sortAtUtc,
                description: topic.narrative,
                entryAt: card.entryAtUtc,
                exitAt: card.exitAtUtc,
              ),
            ),
          );
        }
        return true;
      default:
        return false;
    }
  }

  Future<void> _openQuestion(
    String suggestion, {
    ConversationTransit? transit,
  }) async {
    if (!widget.isActive ||
        !_appForeground ||
        !_chartSent ||
        _questionOpen ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    final auth = context.read<AuthBloc>();
    final mode = context.read<LifeMapChartBloc>().state.chart?.mode;
    final router = GoRouter.maybeOf(context);
    final question = CreateConversationInput.messageFromSuggestion(suggestion);
    if (auth.isEndingSession ||
        filmChartIdentity(auth.state.user) != widget.chartIdentity ||
        mode == null ||
        router == null ||
        question.isEmpty) {
      return;
    }
    _questionOpen = true;
    unawaited(_syncActivity());
    try {
      await router.push<void>(
        Routes.conversationDraft,
        extra: ConversationDraftArgs(
          question: question,
          fromFilm: true,
          transit: transit,
          mode: mode,
        ),
      );
    } finally {
      _questionOpen = false;
      if (mounted) unawaited(_syncActivity());
    }
  }

  FilmVoicePackStore? _voicePackFor(String locale) {
    if (!filmVoicePacks.containsKey(locale)) {
      return null;
    }
    return _voicePacks.putIfAbsent(locale, () {
      final override = widget.voicePack;
      return override != null && override.locale == locale
          ? override
          : FilmVoicePackStore.shared(locale);
    });
  }

  Future<void> _openVoiceSettings() async {
    final narration = _narration;
    final pack = _voicePackFor(_filmLocale);
    if (!mounted ||
        !widget.isActive ||
        !_appForeground ||
        !_chartRendered ||
        _voiceSheetOpen ||
        pack == null ||
        narration == null) {
      return;
    }
    final sample = AppLocalizations.of(context)!.filmVoiceSample;
    _voiceSheetOpen = true;
    final wasInstalled = await pack.isInstalled().catchError((_) => false);
    try {
      if (!mounted ||
          !widget.isActive ||
          !_appForeground ||
          _filmLocale != pack.locale ||
          !identical(narration, _narration)) {
        return;
      }
      await AppBottomSheet.show<void>(
        context: context,
        builder: (context) => FilmVoiceSheet(
          pack: pack,
          onPreview: () => narration.playVoicePreview(pack.locale, sample),
          onStopPreview: narration.stopVoicePreview,
          onRemove: narration.releaseVoice,
        ),
      );
      await narration.stopVoicePreview();
      if (mounted &&
          widget.isActive &&
          _filmLocale == pack.locale &&
          identical(narration, _narration) &&
          await pack.isInstalled().catchError((_) => false) != wasInstalled) {
        await narration.refreshVoice(pack.locale);
      }
    } on PlatformException {
      // Film can close while the sheet returns to its WebView.
    } finally {
      _voiceSheetOpen = false;
    }
  }

  Future<void> _sendChartIfReady() async {
    if (!mounted ||
        _webViewClosing ||
        !_preferencesLoaded ||
        _loadingVoiceLocale != null ||
        !_pageLoaded ||
        !_webReady) {
      return;
    }
    final controller = _controller;
    if (controller == null) return;

    final user = context.read<AuthBloc>().state.user;
    if (filmChartIdentity(user) != widget.chartIdentity) {
      ++_chartSendGeneration;
      _chartSent = false;
      _chartRendered = false;
      _upcomingEventOpened = false;
      unawaited(_clearChartInWeb());
      return;
    }
    final sourceChart = context.read<LifeMapChartBloc>().state.chart;
    if (sourceChart == null || user == null) {
      ++_chartSendGeneration;
      _chartSent = false;
      _chartRendered = false;
      _upcomingEventOpened = false;
      unawaited(_clearChartInWeb());
      return;
    }

    if (filmChartIdentity(user) != widget.chartIdentity) return;
    final payload = FilmChartPayload.fromChart(
      chart: sourceChart,
      birthTimeVerified: widget.chartIdentity.birthTimeVerified,
      locale: _filmLocale,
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
    if (_sendingChart && _pendingChartSend?.payload == payloadJson) {
      _pendingChartSend = (
        generation: _chartSendGeneration,
        payload: payloadJson,
        source: sourceChart,
      );
      return;
    }

    final generation = ++_chartSendGeneration;
    final load = _loadGeneration;
    final sameRecovery =
        _recoveringRenderer && _lastChartPayload == payloadJson;
    if (!sameRecovery &&
        _lastChartPayload != null &&
        _lastChartPayload != payloadJson) {
      _rendererRecoveryAttempted = false;
    }
    bool isCurrent() =>
        mounted &&
        !_webViewClosing &&
        load == _loadGeneration &&
        generation == _chartSendGeneration &&
        identical(controller, _controller);
    _invalidateManifest(preservePlayback: sameRecovery);
    _skyBridge?.cancel();
    _upcomingBridge?.cancel();
    if (!sameRecovery) {
      _recoveringRenderer = false;
      unawaited(_narration?.clear());
    }
    _chartSent = false;
    _chartRendered = false;
    _upcomingEventOpened = false;
    _filmUi.value = null;
    if (mounted) setState(() {});
    _pendingChartSend = (
      generation: generation,
      payload: payloadJson,
      source: sourceChart,
    );
    try {
      final l10n = AppLocalizations.of(context)!;
      final skyNames = _skyBridge == null
          ? null
          : {
              'planets': {
                for (final planet in AstrologyPlanet.values)
                  if (planet != AstrologyPlanet.unknown)
                    planet.wireValue: planet.displayName(
                      l10n,
                      mode: sourceChart.mode,
                    ),
              },
              'signs': [
                for (final sign in ZodiacSign.values.take(12))
                  sign.displayName(l10n, mode: AstrologyMode.western),
              ],
            };
      await _runFilmJavaScript(
        'window.AstaraFilm.setChart(JSON.parse(${jsonEncode(payloadJson)}),${widget.localOverview});'
        'window.AstaraFilm.configureSky?.(${jsonEncode(skyNames)});'
        'window.AstaraFilm.setLineStyle?.(${jsonEncode(_lineStyle.name)});'
        'window.AstaraFilm.configureUpcoming?.(${_upcomingBridge != null && _skyBridge != null});'
        'window.AstaraFilm.setUpcomingTextScale?.($_storyTextScale);',
        controller: controller,
        generation: load,
        requestCurrent: isCurrent,
        retryOperation: 'setChart',
      );
      if (!mounted || !isCurrent()) return;
      if (context.read<LifeMapChartBloc>().state.chart !=
              _pendingChartSend?.source ||
          filmChartIdentity(context.read<AuthBloc>().state.user) !=
              widget.chartIdentity) {
        unawaited(_clearChartInWeb());
        return;
      }
      _lastChartPayload = payloadJson;
      setState(() {
        _chartSent = true;
        _loadFailed = false;
      });
      _openUpcomingIfReady();
      unawaited(_requestManifest());
    } on PlatformException catch (error) {
      if (isCurrent()) {
        appTalker.warning(
          'Film WebView setChart failed (load $load, chart $generation, ${error.code})',
        );
        setState(() => _loadFailed = true);
      }
    } finally {
      if (_pendingChartSend?.generation == generation) _pendingChartSend = null;
    }
  }

  void _invalidateManifest({bool preservePlayback = false}) {
    _filmGeneration++;
    _filmRequested = false;
    _manifestToCache = null;
    if (!preservePlayback) {
      _filmCacheScope = null;
      _validatedManifest = null;
      _playbackCheckpoint = null;
    }
    _restoringCachedManifest = false;
    _playWhenReady = null;
    unawaited(_filmSubscription?.cancel());
    _filmSubscription = null;
  }

  void _showManifestFailure(AppFailure failure) {
    if (!mounted ||
        !widget.isActive ||
        !_appForeground ||
        _nativeSettingsOpen ||
        _questionOpen ||
        failure.isCancelled) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final message = switch (failure.reason) {
      AppFailureReason.filmGenerationFailed => l10n.filmGenerationFailed,
      AppFailureReason.filmInvalidManifest => l10n.filmInvalidManifest,
      AppFailureReason.invalidResourceState => l10n.filmChartUnavailable,
      AppFailureReason.aiUnavailable => l10n.filmServiceUnavailable,
      _ => failure.displayMessage(l10n),
    };
    AppToast.show(
      message: message,
      type: AppToastType.error,
      duration: const Duration(seconds: 5),
      messageKey: FilmKey.generationErrorToast,
    );
  }

  void _cacheValidatedManifest(Object? filmId, {required bool persist}) {
    final scope = _filmCacheScope;
    final manifest = _manifestToCache;
    if (manifest == null || manifest.filmId != filmId) return;
    if (scope != null && !scope.sessionCurrent()) return;
    _validatedManifest = manifest;
    _manifestToCache = null;
    if (scope == null || !persist) return;
    unawaited(
      context.read<IFilmPlaybackCache?>()?.writeManifest(
        scope.owner,
        scope.slot,
        scope.chart,
        manifest,
      ),
    );
  }

  Future<void> _requestManifest({
    bool retry = false,
    bool skipCache = false,
  }) async {
    if (widget.localOverview ||
        widget.upcomingEvent != null ||
        !mounted ||
        !widget.isActive ||
        !_appForeground ||
        !_chartSent ||
        !widget.chartIdentity.birthTimeVerified ||
        (_filmRequested && !retry) ||
        _filmSubscription != null) {
      return;
    }
    final controller = _controller;
    final chart = context.read<LifeMapChartBloc>().state.chart;
    final auth = context.read<AuthBloc>();
    if (controller == null ||
        chart == null ||
        auth.isEndingSession ||
        filmChartIdentity(auth.state.user) != widget.chartIdentity) {
      return;
    }

    _filmRequested = true;
    final generation = ++_filmGeneration;
    final load = _loadGeneration;
    final requestedLocale = _filmLocale;
    final cache = context.read<IFilmPlaybackCache?>();
    final owner = widget.chartIdentity.userId;
    final chartJson = _lastChartPayload;
    if (cache != null && owner != null && chartJson != null) {
      final session = auth.cacheSessionRevision;
      final identity = jsonDecode(chartJson) as Map<String, dynamic>
        ..remove('referenceDate');
      _filmCacheScope = (
        owner: owner,
        slot: '${chart.mode.wireValue}.$requestedLocale',
        chart: sha256.convert(utf8.encode(jsonEncode(identity))).toString(),
        sessionCurrent: () =>
            !auth.isEndingSession &&
            auth.state.user?.id == owner &&
            auth.cacheSessionRevision == session,
      );
    }
    bool isCurrent() =>
        mounted &&
        !_webViewClosing &&
        _chartSent &&
        load == _loadGeneration &&
        identical(controller, _controller) &&
        generation == _filmGeneration &&
        (_filmCacheScope?.sessionCurrent() ?? true);
    Future<void> send(String method, Object data) async {
      if (!isCurrent()) return;
      final manifestArguments = method == 'setManifest'
          ? ', false, $generation'
          : '';
      try {
        await _runFilmJavaScript(
          'window.AstaraFilm?.$method?.(JSON.parse(${jsonEncode(jsonEncode(data))})$manifestArguments);',
          controller: controller,
          generation: load,
          requestCurrent: isCurrent,
          retryOperation: method,
        );
        if (method == 'setManifest' && isCurrent() && _loadFailed) {
          setState(() => _loadFailed = false);
        }
      } on PlatformException catch (error) {
        if (isCurrent()) {
          appTalker.warning(
            'Film WebView $method failed (load $load, film $generation, ${error.code})',
          );
          setState(() => _loadFailed = true);
        }
      }
    }

    Future<void> deliver(FilmManifest manifest) {
      _manifestToCache = manifest;
      return send('setManifest', manifest.toJson());
    }

    bool matchesRequest(FilmManifest manifest) =>
        manifest.locale == requestedLocale && manifest.mode == chart.mode;

    final scope = _filmCacheScope;
    final recoveredManifest = _validatedManifest;
    if (_recoveringRenderer &&
        !retry &&
        !skipCache &&
        recoveredManifest != null &&
        matchesRequest(recoveredManifest)) {
      _restoringCachedManifest = true;
      await deliver(recoveredManifest);
      return;
    }
    if (!retry && !skipCache && cache != null && scope != null) {
      final cached = await cache.readManifest(
        scope.owner,
        scope.slot,
        scope.chart,
      );
      if (!isCurrent() || !scope.sessionCurrent()) return;
      if (cached != null && matchesRequest(cached)) {
        _restoringCachedManifest = true;
        await deliver(cached);
        return;
      }
    }

    final repository = widget.repository;
    if (repository == null) {
      await send('setFilmRequest', 'unavailable');
      return;
    }
    if (retry && widget.nativeChrome) _playWhenReady = FilmAction.play;
    await send('setFilmRequest', 'pending');
    if (!isCurrent()) return;
    _filmSubscription = repository
        .watch(mode: chart.mode, locale: requestedLocale, retry: retry)
        .listen(
          (manifest) {
            if (!isCurrent()) return;
            if (!matchesRequest(manifest)) {
              _showManifestFailure(
                const AppFailure(AppFailureReason.filmInvalidManifest),
              );
              unawaited(send('setFilmRequest', 'failed'));
              return;
            }
            unawaited(deliver(manifest));
          },
          onError: (Object error, StackTrace _) {
            if (!isCurrent()) return;
            final failure = error is AppFailure
                ? error
                : const AppFailure(AppFailureReason.unknown);
            if (failure.isCancelled) return;
            final unavailable =
                failure.reason == AppFailureReason.invalidResourceState;
            _showManifestFailure(failure);
            unawaited(
              send('setFilmRequest', unavailable ? 'unavailable' : 'failed'),
            );
          },
          onDone: () {
            if (isCurrent()) _filmSubscription = null;
          },
        );
  }

  Future<void> _clearChartInWeb() async {
    if (mounted) _filmUi.value = null;
    _invalidateManifest();
    _skyBridge?.cancel();
    _upcomingBridge?.cancel();
    unawaited(_narration?.clear());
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

  Future<void> _syncUpcomingTextScale() async {
    final controller = _controller;
    if (!_webReady || controller == null || _upcomingBridge == null) return;
    try {
      await _runFilmJavaScript(
        'window.AstaraFilm?.setUpcomingTextScale?.($_storyTextScale);',
        controller: controller,
        generation: _loadGeneration,
      );
    } on PlatformException {
      // The WebView can close during a system text-size change.
    }
  }

  Future<void> _syncActivity() async {
    if (!_pageLoaded || !_webReady) return;
    final controller = _controller;
    if (controller == null) return;
    final active =
        widget.isActive &&
        _appForeground &&
        !_questionOpen &&
        !_nativeSettingsOpen;
    if (!active) _playWhenReady = null;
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
    bool Function()? requestCurrent,
    String? retryOperation,
  }) {
    bool canRun() =>
        mounted &&
        !_webViewClosing &&
        generation == _loadGeneration &&
        identical(controller, _controller) &&
        (requestCurrent?.call() ?? true);
    if (!canRun()) return Future<void>.value();
    final completion = Completer<void>();
    _pendingRendererCommands.add(completion);
    final delivery = _javascriptQueue.then((_) async {
      if (!canRun()) return;
      try {
        await controller.runJavaScript(script);
      } on PlatformException catch (error) {
        if (retryOperation == null || !canRun()) rethrow;
        // State-setting commands can be replayed for the same current request.
        appTalker.warning(
          'Film WebView $retryOperation retry (load $generation, ${error.code})',
        );
        await controller.runJavaScript(script);
      }
    });
    unawaited(
      delivery.then<void>(
        (_) {
          if (!completion.isCompleted) completion.complete();
          _pendingRendererCommands.remove(completion);
        },
        onError: (Object error, StackTrace stack) {
          if (!completion.isCompleted) completion.completeError(error, stack);
          _pendingRendererCommands.remove(completion);
        },
      ),
    );
    final operation = completion.future;
    _javascriptQueue = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  void _stopRendererCommands() {
    for (final completion in _pendingRendererCommands) {
      if (!completion.isCompleted) completion.complete();
    }
    _pendingRendererCommands.clear();
  }

  void _chartStateChanged(BuildContext context, LifeMapChartState state) {
    if (state.chart == null) {
      ++_chartSendGeneration;
      _lastChartPayload = null;
      _chartSent = false;
      _chartRendered = false;
      _upcomingEventOpened = false;
      unawaited(_clearChartInWeb());
      if (mounted) setState(() {});
      return;
    }
    unawaited(_sendChartIfReady());
  }

  void _authStateChanged(BuildContext context, AuthState _) {
    ++_chartSendGeneration;
    _lastChartPayload = null;
    _webHandlesBack = false;
    _chartSent = false;
    _chartRendered = false;
    _upcomingEventOpened = false;
    unawaited(_clearChartInWeb());
    if (mounted) setState(() {});
  }

  Future<void> _recoverRenderer() async {
    if (!mounted || _webViewClosing) return;
    final alreadyAttempted = _rendererRecoveryAttempted;
    _rendererRecoveryAttempted = true;
    _recoveringRenderer = !alreadyAttempted;
    _webViewClosing = true;
    final generation = ++_loadGeneration;
    _stopRendererCommands();
    ++_chartSendGeneration;
    final preservePlayback = _filmCacheScope?.sessionCurrent() ?? true;
    _invalidateManifest(preservePlayback: preservePlayback);
    _skyBridge?.cancel();
    _upcomingBridge?.cancel();
    _skyBridge = null;
    _upcomingBridge = null;
    // A dead WKWebView can leave an evaluateJavaScript future outstanding.
    // Fence it by generation and give the replacement its own command queue.
    _javascriptQueue = Future<void>.value();
    _pageLoaded = false;
    _webReady = false;
    _chartSent = false;
    _chartRendered = false;
    _upcomingEventOpened = false;
    _filmUi.value = null;
    setState(() {
      _webHandlesBack = false;
      _controller = null;
      _loadFailed = alreadyAttempted;
    });
    await _narration?.suspendRenderer();
    if (!preservePlayback) await _narration?.clear();
    if (!mounted || generation != _loadGeneration || alreadyAttempted) return;
    appTalker.warning(
      'Recreating the Film renderer with a reduced resource budget.',
    );
    await _openFilm();
  }

  Future<void> _retryFilm() async {
    if (_rendererRecoveryAttempted &&
        _validatedManifest != null &&
        _lastChartPayload != null &&
        _assetServer != null) {
      // User-initiated retries after the automatic attempt can still reuse
      // the native buffer and the lower-memory renderer profile.
      _rendererRecoveryAttempted = false;
      _webViewClosing = false;
      await _recoverRenderer();
      return;
    }
    _rendererRecoveryAttempted = false;
    _recoveringRenderer = false;
    _webViewClosing = true;
    ++_loadGeneration;
    _stopRendererCommands();
    ++_chartSendGeneration;
    _invalidateManifest();
    _skyBridge?.cancel();
    _upcomingBridge?.cancel();
    _skyBridge = null;
    _upcomingBridge = null;
    await _javascriptQueue;
    final oldServer = _assetServer;
    _assetServer = null;
    final oldNarration = _narration;
    _narration = null;
    _controller = null;
    _pageLoaded = false;
    _webReady = false;
    _chartSent = false;
    _chartRendered = false;
    _upcomingEventOpened = false;
    _lastChartPayload = null;
    _filmUi.value = null;
    setState(() {
      _webHandlesBack = false;
      _loadFailed = false;
    });
    await oldNarration?.dispose();
    await oldServer?.close();
    if (mounted) await _openFilm();
  }

  void _retryChart(BuildContext context) {
    context.read<LifeMapChartBloc>().add(const LifeMapChartEvent.refreshed());
  }

  @override
  void dispose() {
    _preferenceDownload?.cancel();
    _filmUi.dispose();
    _webViewClosing = true;
    ++_loadGeneration;
    _stopRendererCommands();
    ++_chartSendGeneration;
    _invalidateManifest();
    _skyBridge?.cancel();
    _upcomingBridge?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_narration?.dispose());
    unawaited(_assetServer?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      key: FilmKey.backScope,
      canPop:
          widget.upcomingEvent != null || !widget.isActive || !_webHandlesBack,
      onPopInvokedWithResult: (didPop, _) {
        final scaffold = Scaffold.maybeOf(context);
        if (!didPop && widget.isActive && scaffold?.isDrawerOpen == true) {
          scaffold!.closeDrawer();
          return;
        }
        final controller = _controller;
        if (!didPop &&
            widget.isActive &&
            _webHandlesBack &&
            controller != null) {
          unawaited(
            _runFilmJavaScript(
              'window.astaraFilmBack?.();',
              controller: controller,
              generation: _loadGeneration,
            ),
          );
        }
      },
      child: MultiBlocListener(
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

            final film = ColoredBox(
              key: FilmKey.screen,
              color: Colors.black,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_controller case final controller?)
                    KeyedSubtree(
                      key: ValueKey<int>(_loadGeneration),
                      child: WebViewWidget(
                        key: FilmKey.webView,
                        controller: controller,
                      ),
                    ),
                  if (widget.nativeChrome)
                    FilmChrome(
                      ui: _filmUi,
                      narrationProgress: _narration?.preparationProgress,
                      action: _nativeAction,
                      onOpenSidebar: widget.onOpenSidebar,
                      onCloseUpcoming: widget.upcomingEvent == null
                          ? null
                          : () => Navigator.of(context).pop(),
                      voice:
                          _voiceOverride ??
                          FilmReadingVoice.defaultFor(_filmLocale),
                      lineStyle: _lineStyle,
                      onVoiceChanged:
                          _preferencesLoaded && _loadingVoiceLocale == null
                          ? _changeVoice
                          : null,
                      onStyleChanged: _preferencesLoaded ? _changeStyle : null,
                      onSettingsVisibilityChanged: (open) {
                        _nativeSettingsOpen = open;
                        unawaited(_syncActivity());
                      },
                    ),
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
            return widget.nativeChrome
                ? AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle.light,
                    child: film,
                  )
                : film;
          },
        ),
      ),
    );
  }
}
