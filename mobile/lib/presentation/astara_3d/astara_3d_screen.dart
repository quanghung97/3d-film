import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/common/display/nakshatra_display.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/common/widgets/app_segmented_tabs.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_birth_clock_overlay.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_caption_card.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen/widgets/astara_3d_compact_explore_menu.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen/widgets/astara_3d_chart_target_picker.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen/widgets/astara_3d_focus_breadcrumb.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen/widgets/astara_3d_transit_timeline.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_explore_controls.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_film_controls.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_fullscreen_toolbar.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_loading_state.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_nakshatra_picker.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_selection_details.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_status_card.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_transit_body_picker.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_transit_legend.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_transition_overlay.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/audio/astara_3d_audio_controller.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_session_checkpoint.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_transit_playback.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_transit_snapshots.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_coordinates.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_scene.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_constellations.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_zodiac_wheel_geometry.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

/// The authenticated user's cinematic chart viewer and interactive scene.
class Astara3dScreen extends StatefulWidget {
  const Astara3dScreen({
    required this.isActive,
    this.isFullscreen = false,
    this.createChartBloc,
    this.createAudioController,
    this.loadTransits,
    this.loadTransitSnapshots,
    this.sceneBuilder,
    this.checkpointStore,
    super.key,
  });

  /// Whether this retained Home tab is currently selected.
  final bool isActive;

  /// Whether this screen owns the full-screen route and overlays its controls.
  final bool isFullscreen;

  /// Creates the chart reader lazily when the user opens this tab.
  final LifeMapChartBloc Function()? createChartBloc;

  /// Creates the audio controller; tests can supply a native-free fake.
  final Astara3dAudioController Function()? createAudioController;

  /// Loads current transit positions for the active account and chart mode.
  final Astara3dTransitLoader? loadTransits;

  /// Loads the demo's snapshot asset; tests may supply a controlled source.
  final Future<String> Function()? loadTransitSnapshots;

  /// Supplies a native-free viewport for controlled widget tests.
  final Astara3dSceneBuilder? sceneBuilder;

  /// Session-scoped checkpoint store shared by the Home route and this route.
  final Astara3dSessionCheckpointStore? checkpointStore;

  @override
  State<Astara3dScreen> createState() => _Astara3dScreenState();
}

class _Astara3dScreenState extends State<Astara3dScreen>
    with WidgetsBindingObserver {
  // Match the dark translucent pill treatment in the source interactive UI.
  static const _hudPillBackground = Color(0xff080c1e);

  static const _filmTab = 0;
  static const _exploreTab = 1;
  static const _transitRefreshInterval = Duration(minutes: 15);
  // Keep this subset aligned with the bodies rendered by Astara3dScene.
  static const _transitBodyOrder = <AstrologyPlanet>[
    AstrologyPlanet.sun,
    AstrologyPlanet.moon,
    AstrologyPlanet.mercury,
    AstrologyPlanet.venus,
    AstrologyPlanet.mars,
    AstrologyPlanet.jupiter,
    AstrologyPlanet.saturn,
    AstrologyPlanet.rahu,
    AstrologyPlanet.ketu,
  ];

  LifeMapChartBloc? _chartBloc;
  Timer? _playbackTimer;
  final Stopwatch _playbackClock = Stopwatch();
  Timer? _transitRefreshTimer;
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;
  int _mode = _exploreTab;
  bool _routeVisible = true;
  int _positionMilliseconds = 0;
  int _playbackAnchorMilliseconds = 0;
  int _playbackDurationMilliseconds = 0;
  int _playbackGeneration = 0;
  int _timelineSeekRevision = 0;
  bool _playing = false;
  bool _showTransits = true;
  bool _showDasha = true;
  DateTime? _selectedTransitDate;
  String? _selectedTargetId;
  String? _selectedNakshatraParentSignId;
  int _sceneRetryRevision = 0;
  _ChartIdentity? _chartIdentity;
  String _transitTimezone = '';
  int _sessionRevision = 0;
  PartnerChartResult? _timelineSource;
  bool? _timelineBirthTimeVerified;
  DateTime? _timelineReferenceDay;
  String? _timelineLocaleName;
  Astara3dChart? _normalizedChart;
  Astara3dTimeline? _timeline;
  PlanetTransitResult? _transitResult;
  Astara3dTransitPlayback? _transitPlayback;
  bool _loadingTransitTimeline = false;
  bool _transitLoading = false;
  String? _transitLoadKey;
  int _transitLoadGeneration = 0;
  String? _checkpointRestoredChartVersion;
  String? _pendingTransitCheckpointTargetId;
  String? _pendingTransitCheckpointChartVersion;
  bool _checkpointToolbarRefreshScheduled = false;
  final GlobalKey _fullscreenSceneBoundsKey = GlobalKey();
  final GlobalKey _fullscreenTopHudBoundsKey = GlobalKey();
  final GlobalKey _fullscreenBottomHudBoundsKey = GlobalKey();
  final GlobalKey _inlineSceneBoundsKey = GlobalKey();
  final GlobalKey _inlineTransitLegendBoundsKey = GlobalKey();
  Rect _focusSafeRectNormalized = Rect.zero;
  late final Astara3dAudioController _audioController;
  bool _soundEnabled = true;

  bool get _rendererActive =>
      widget.isActive &&
      _routeVisible &&
      _lifecycle == AppLifecycleState.resumed;

  bool get _showTransitLegend =>
      _mode == _exploreTab &&
      _showTransits &&
      (_transitLoading || _transitResult != null);

  String get _transitTimezoneLabel {
    if (_transitPlayback != null) return 'UTC';
    final result = _transitResult;
    if (result?.status == PlanetTransitResultStatus.approximate &&
        _transitTimezone.isNotEmpty) {
      return _transitTimezone;
    }
    return result?.evaluatedAtUtc?.toLocal().timeZoneName ??
        DateTime.now().timeZoneName;
  }

  List<PlanetTransitPosition> get _availableTransitPositions {
    final result = _transitResult;
    if (_mode != _exploreTab ||
        !_showTransits ||
        _transitLoading ||
        result == null ||
        result.status != PlanetTransitResultStatus.approximate) {
      return const [];
    }

    final positionsByPlanet = <AstrologyPlanet, PlanetTransitPosition>{};
    for (final position in result.positions) {
      final longitude = position.longitudeDegrees;
      if (!_transitBodyOrder.contains(position.planet) ||
          !longitude.isFinite ||
          longitude < 0 ||
          longitude >= 360) {
        continue;
      }
      positionsByPlanet.putIfAbsent(position.planet, () => position);
    }

    final availablePositions = <PlanetTransitPosition>[];
    for (final planet in _transitBodyOrder) {
      final position = positionsByPlanet[planet];
      if (position != null) availablePositions.add(position);
    }
    return List.unmodifiable(availablePositions);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _audioController =
        widget.createAudioController?.call() ?? Astara3dAudioController();
    if (widget.isActive) _scheduleNextTransitRefresh();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routeVisible = ModalRoute.isCurrentOf(context) ?? true;
    if (_routeVisible != routeVisible) {
      _routeVisible = routeVisible;
      if (!routeVisible) {
        _pausePlayback();
        _transitPlayback?.pause();
        _cancelTransitRefresh();
      } else {
        _scheduleNextTransitRefresh();
      }
    }
    unawaited(_audioController.setActive(_rendererActive));
    _ensureChartBloc();
  }

  @override
  void didUpdateWidget(covariant Astara3dScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFullscreen != widget.isFullscreen) {
      _focusSafeRectNormalized = Rect.zero;
    }
    if (oldWidget.isActive != widget.isActive) {
      unawaited(_audioController.setActive(_rendererActive));
      if (widget.isActive) {
        _ensureChartBloc();
        _scheduleNextTransitRefresh();
      } else {
        _pausePlayback();
        _transitPlayback?.pause();
        _cancelTransitRefresh();
      }
    }
  }

  void _ensureChartBloc() {
    if (!widget.isActive || _chartBloc != null) return;
    final auth = context.read<AuthBloc>();
    final user = auth.state.user;
    _chartIdentity = _chartIdentityFromUser(user);
    _transitTimezone = _transitTimezoneFromUser(user);
    _sessionRevision = auth.cacheSessionRevision;
    final create = widget.createChartBloc;
    if (create == null) return;
    final bloc = create();
    _chartBloc = bloc;
    bloc.add(const LifeMapChartEvent.started());
  }

  void _onAuthStateChanged(AuthState state) {
    final previousIdentity = _chartIdentity;
    final nextIdentity = _chartIdentityFromUser(state.user);
    final nextTransitTimezone = _transitTimezoneFromUser(state.user);
    final transitTimezoneChanged = nextTransitTimezone != _transitTimezone;
    final nextSessionRevision = context.read<AuthBloc>().cacheSessionRevision;
    final sessionRevisionChanged = nextSessionRevision != _sessionRevision;
    final languageOnlyChange =
        !sessionRevisionChanged &&
        !transitTimezoneChanged &&
        _isLanguageOnlyIdentityChange(previousIdentity, nextIdentity);
    _transitTimezone = nextTransitTimezone;
    _sessionRevision = nextSessionRevision;
    if (nextIdentity == previousIdentity && !sessionRevisionChanged) {
      if (transitTimezoneChanged) {
        _invalidateTransitLoad(clearResult: true);
        _scheduleNextTransitRefresh();
        if (mounted) setState(() {});
      }
      return;
    }
    if (languageOnlyChange) {
      _chartIdentity = nextIdentity;
      final chartBloc = _chartBloc;
      if (chartBloc != null) {
        chartBloc.add(const LifeMapChartEvent.refreshed());
      } else if (widget.isActive) {
        _ensureChartBloc();
      }
      if (mounted) setState(() {});
      return;
    }

    _chartIdentity = nextIdentity;
    widget.checkpointStore?.clear();
    _pausePlayback();
    _disposeTransitPlayback();
    _selectedTargetId = null;
    _selectedNakshatraParentSignId = null;
    _mode = _exploreTab;
    _positionMilliseconds = 0;
    _soundEnabled = true;
    _showTransits = true;
    _showDasha = true;
    _selectedTransitDate = null;
    _checkpointRestoredChartVersion = null;
    _clearPendingTransitCheckpoint();
    _timelineSource = null;
    _timelineBirthTimeVerified = null;
    _timelineReferenceDay = null;
    _timelineLocaleName = null;
    _normalizedChart = null;
    _timeline = null;
    _invalidateTransitLoad(clearResult: true);
    _sceneFailed = false;
    final previousBloc = _chartBloc;
    _chartBloc = null;
    if (previousBloc != null) unawaited(previousBloc.close());
    if (widget.isActive) {
      _ensureChartBloc();
      _scheduleNextTransitRefresh();
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_lifecycle == state) return;
    _lifecycle = state;
    if (state == AppLifecycleState.resumed) {
      if (_transitPlayback == null) _invalidateTransitLoad(clearResult: true);
      _scheduleNextTransitRefresh();
    } else {
      _transitPlayback?.pause();
      _cancelTransitRefresh();
    }
    unawaited(_audioController.setActive(_rendererActive));
    if (state != AppLifecycleState.resumed) _pausePlayback();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pausePlayback();
    _disposeTransitPlayback();
    _transitRefreshTimer?.cancel();
    _saveCheckpoint();
    _audioController.dispose();
    final bloc = _chartBloc;
    if (bloc != null) unawaited(bloc.close());
    super.dispose();
  }

  void _toggleMode(int mode) {
    if (_mode == mode) return;
    _clearPendingTransitCheckpoint();
    if (mode != _exploreTab) _transitPlayback?.pause();
    if (mode == _exploreTab) {
      _pausePlayback();
    }
    setState(() {
      _mode = mode;
      _selectedTargetId = null;
      _selectedNakshatraParentSignId = null;
    });
  }

  void _togglePlayback(int durationMilliseconds) {
    if (_playing) {
      _pausePlayback();
      setState(() {});
      return;
    }
    if (!_rendererActive || durationMilliseconds <= 0) return;
    if (_positionMilliseconds >= durationMilliseconds) {
      _positionMilliseconds = 0;
    }
    _startPlaybackClock(durationMilliseconds);
    setState(() => _playing = true);
    unawaited(
      _audioController.seekTo(Duration(milliseconds: _positionMilliseconds)),
    );
    if (_soundEnabled) {
      unawaited(_audioController.play());
      if (_positionMilliseconds == 0) {
        unawaited(_audioController.playOpeningCue());
      }
    }
  }

  void _pausePlayback() {
    if (_playing) {
      final durationMilliseconds =
          _timeline?.durationMilliseconds ?? _playbackDurationMilliseconds;
      _positionMilliseconds = _samplePlaybackPosition(durationMilliseconds);
    }
    _cancelPlaybackClock();
    _playing = false;
    unawaited(_audioController.pause());
  }

  void _startPlaybackClock(int durationMilliseconds) {
    _cancelPlaybackClock();
    _playbackDurationMilliseconds = durationMilliseconds;
    _playbackAnchorMilliseconds = _positionMilliseconds;
    _playbackClock
      ..reset()
      ..start();
    final generation = ++_playbackGeneration;
    _playbackTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (generation != _playbackGeneration ||
          !identical(_playbackTimer, timer)) {
        return;
      }
      if (!mounted || !_rendererActive || !_playing) {
        _pausePlayback();
        return;
      }
      final currentDurationMilliseconds =
          _timeline?.durationMilliseconds ?? _playbackDurationMilliseconds;
      final position = _samplePlaybackPosition(currentDurationMilliseconds);
      if (position >= currentDurationMilliseconds) {
        _finishPlayback(currentDurationMilliseconds);
        return;
      }
      if (position != _positionMilliseconds) {
        setState(() => _positionMilliseconds = position);
      }
    });
  }

  void _cancelPlaybackClock() {
    _playbackGeneration++;
    _playbackTimer?.cancel();
    _playbackTimer = null;
    _playbackClock
      ..stop()
      ..reset();
  }

  int _samplePlaybackPosition(int durationMilliseconds) {
    final position =
        _playbackAnchorMilliseconds + _playbackClock.elapsedMilliseconds;
    if (position <= 0) return 0;
    if (position >= durationMilliseconds) return durationMilliseconds;
    return position;
  }

  void _reanchorPlaybackClock(
    int positionMilliseconds,
    int durationMilliseconds,
  ) {
    if (!_playing) return;
    _playbackAnchorMilliseconds = positionMilliseconds;
    _playbackDurationMilliseconds = durationMilliseconds;
    _playbackClock
      ..reset()
      ..start();
  }

  void _finishPlayback(int durationMilliseconds) {
    _cancelPlaybackClock();
    setState(() {
      _positionMilliseconds = durationMilliseconds;
      _playing = false;
    });
    unawaited(_audioController.pause());
  }

  void _onSeek(double value) {
    final durationMilliseconds =
        _timeline?.durationMilliseconds ?? _playbackDurationMilliseconds;
    final requestedPosition = value.round();
    final position = requestedPosition < 0
        ? 0
        : durationMilliseconds > 0 && requestedPosition > durationMilliseconds
        ? durationMilliseconds
        : requestedPosition;
    final wasPlaying = _playing;
    final finishesPlayback =
        wasPlaying &&
        durationMilliseconds > 0 &&
        position >= durationMilliseconds;
    if (finishesPlayback) {
      _cancelPlaybackClock();
    } else if (wasPlaying) {
      _reanchorPlaybackClock(position, durationMilliseconds);
    }
    setState(() {
      _positionMilliseconds = position;
      _timelineSeekRevision++;
      if (finishesPlayback) _playing = false;
    });
    unawaited(_audioController.seekTo(Duration(milliseconds: position)));
    if (finishesPlayback) unawaited(_audioController.pause());
  }

  void _onSceneSelection(String targetId) {
    _selectTarget(targetId, requireActiveRenderer: true);
  }

  void _onPickerSelection(String targetId) {
    _selectTarget(targetId, requireActiveRenderer: false);
  }

  void _selectTarget(String targetId, {required bool requireActiveRenderer}) {
    final chart = _normalizedChart;
    if (!mounted ||
        (requireActiveRenderer && !_rendererActive) ||
        chart == null ||
        !_isChartTargetValid(chart, targetId)) {
      return;
    }
    final nakshatraIndex = _nakshatraIndexFromTarget(targetId);
    final nakshatraParentSignId = nakshatraIndex == null
        ? null
        : _signTargetForNakshatraSelection(
            chart,
            _selectedTargetId,
            nakshatraIndex,
          );
    _clearPendingTransitCheckpoint();
    _pausePlayback();
    setState(() {
      _mode = _exploreTab;
      _selectedTargetId = targetId;
      _selectedNakshatraParentSignId = nakshatraParentSignId;
    });
  }

  void _selectOverview() {
    if (_selectedTargetId == null && _selectedNakshatraParentSignId == null) {
      return;
    }
    setState(() {
      _selectedTargetId = null;
      _selectedNakshatraParentSignId = null;
    });
  }

  void _toggleTransits() {
    setState(() {
      _showTransits = !_showTransits;
      if (!_showTransits) {
        _clearPendingTransitCheckpoint();
        if (_selectedTargetId?.startsWith('transit-') == true) {
          _selectedTargetId = null;
          _selectedNakshatraParentSignId = null;
        }
      }
    });
  }

  void _toggleDasha() => setState(() => _showDasha = !_showDasha);

  void _retryTransits() {
    final user = context.read<AuthBloc>().state.user;
    final chart = _normalizedChart;
    if (user == null || chart == null) return;
    setState(() {
      _transitResult = null;
      _transitLoading = true;
      _transitLoadKey = null;
    });
    _ensureTransitPositions(
      user: user,
      mode: chart.mode,
      languageCode: Localizations.localeOf(context).languageCode,
    );
  }

  Future<void> _chooseTransitDate(BuildContext context) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate:
          _transitPlayback?.position.toLocal() ??
          _selectedTransitDate ??
          DateTime.now(),
      firstDate: DateTime(1),
      // The transit interpolation also requests the following calendar day.
      lastDate: DateTime(9999, 12, 30),
    );
    if (selectedDate == null || !mounted) return;

    final date = DateUtils.dateOnly(selectedDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _selectTransitDate(date == today ? null : date);
  }

  void _selectTransitDate(DateTime? date) {
    final normalizedDate = date == null ? null : DateUtils.dateOnly(date);
    if (_transitPlayback == null && _selectedTransitDate == normalizedDate) {
      return;
    }

    _disposeTransitPlayback();
    setState(() {
      _selectedTransitDate = normalizedDate;
      _invalidateTransitLoad(clearResult: true);
    });
    _scheduleNextTransitRefresh();
  }

  DateTime _transitEvaluationTime(DateTime now) {
    final playback = _transitPlayback;
    if (playback != null) return playback.position;
    final selectedDate = _selectedTransitDate;
    if (selectedDate == null) return now;
    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      now.hour,
      now.minute,
      now.second,
      now.millisecond,
      now.microsecond,
    );
  }

  DateTime get _dashaReferenceDay {
    final at = _transitEvaluationTime(DateTime.now()).toUtc();
    return DateTime.utc(at.year, at.month, at.day);
  }

  Future<void> _openTransitTimeline(BuildContext context) async {
    if (_loadingTransitTimeline) return;
    var playback = _transitPlayback;
    if (playback == null) {
      final identity = _chartIdentity;
      _loadingTransitTimeline = true;
      try {
        final source =
            await (widget.loadTransitSnapshots?.call() ??
                rootBundle.loadString('assets/astara_3d/demo-transits.json'));
        if (!mounted ||
            !widget.isActive ||
            !identical(identity, _chartIdentity)) {
          return;
        }
        final snapshots = Astara3dTransitSnapshots.fromJson(
          jsonDecode(source) as Map<String, dynamic>,
        );
        playback = Astara3dTransitPlayback(
          snapshots: snapshots,
          initial: _transitEvaluationTime(DateTime.now()),
        );
        _cancelTransitRefresh();
        _transitPlayback = playback;
        playback.addListener(_onTransitPlaybackChanged);
        setState(() {
          _showTransits = true;
          _transitResult = snapshots.at(playback!.position);
          _transitLoading = false;
        });
      } on Object catch (error) {
        appTalker.warning(
          'Astara 3D transit timeline failed: ${error.runtimeType}',
        );
        if (mounted && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.threeDTransitUnavailable,
              ),
            ),
          );
        }
        return;
      } finally {
        _loadingTransitTimeline = false;
      }
    }
    if (!mounted || !context.mounted) return;
    final controller = playback;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xff10152a),
      builder: (sheetContext) => Astara3dTransitTimeline(
        playback: controller,
        onClose: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }

  void _onTransitPlaybackChanged() {
    final playback = _transitPlayback;
    if (!mounted || playback == null) return;
    setState(() {
      _transitResult = playback.snapshots.at(playback.position);
      _transitLoading = false;
    });
  }

  void _disposeTransitPlayback() {
    final playback = _transitPlayback;
    if (playback == null) return;
    playback.removeListener(_onTransitPlaybackChanged);
    playback.dispose();
    _transitPlayback = null;
  }

  void _openNakshatraPicker(BuildContext context) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: context.appColors.surface.overlay,
        builder: (sheetContext) => SafeArea(
          top: false,
          child: Astara3dNakshatraPicker(
            selectedIndex: _selectedNakshatraIndex,
            onSelected: (index) {
              Navigator.of(sheetContext).pop();
              _onPickerSelection('nakshatra-$index');
            },
          ),
        ),
      ),
    );
  }

  void _openTransitBodyPicker(BuildContext context, Astara3dChart chart) {
    final positions = _availableTransitPositions;
    final result = _transitResult;
    if (positions.isEmpty || result == null) return;

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: context.appColors.surface.overlay,
        builder: (sheetContext) => SafeArea(
          top: false,
          child: Astara3dTransitBodyPicker(
            positions: positions,
            mode: chart.mode,
            evaluatedAtUtc: result.evaluatedAtUtc,
            selectedTargetId: _selectedTargetId,
            onSelected: (targetId) {
              Navigator.of(sheetContext).pop();
              final stillAvailable = _availableTransitPositions.any(
                (position) =>
                    'transit-${position.planet.wireValue.toLowerCase()}' ==
                    targetId,
              );
              if (mounted && stillAvailable) _onPickerSelection(targetId);
            },
          ),
        ),
      ),
    );
  }

  void _openChartTargetPicker(
    BuildContext context,
    List<({String id, String label})> options,
  ) {
    if (options.isEmpty) return;

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: context.appColors.surface.overlay,
        builder: (sheetContext) => SafeArea(
          top: false,
          child: Astara3dChartTargetPicker(
            options: options,
            selectedTargetId: _selectedTargetId,
            onSelected: (targetId) {
              Navigator.of(sheetContext).pop();
              // Chart data can change while this snapshot picker is open.
              final chart = _normalizedChart;
              if (mounted &&
                  chart != null &&
                  _isChartTargetValid(chart, targetId)) {
                _onPickerSelection(targetId);
              }
            },
          ),
        ),
      ),
    );
  }

  List<({String id, String label})> _chartTargetOptions(
    Astara3dChart chart,
    AppLocalizations l10n,
  ) {
    final labelsById = <String, String>{};
    void add(String id, String label) {
      if (_isChartTargetValid(chart, id)) {
        labelsById.putIfAbsent(id, () => label);
      }
    }

    for (final body in chart.bodies) {
      add(body.id, body.planet.displayName(l10n, mode: chart.mode));
    }

    final ascendantSign = chart.ascendantSign;
    if (ascendantSign != null) {
      add(
        'ascendant',
        l10n.rectificationQaResultAscendantLabel(
          ascendantSign.displayName(l10n, mode: chart.mode),
        ),
      );
    }

    for (final sign in ZodiacSign.values.take(12)) {
      add(
        'sign-${sign.name.toLowerCase()}',
        sign.displayName(l10n, mode: chart.mode),
      );
    }

    for (final house in chart.houses) {
      add(house.id, l10n.homeTransitHouseLabel(house.number));
    }

    for (final aspect in chart.aspects) {
      add(
        aspect.id,
        l10n.threeDFilmAspect(
          aspect.sourcePlanet.displayName(l10n, mode: chart.mode),
          l10n.homeTransitHouseLabel(aspect.targetHouseNumber),
        ),
      );
    }

    return List.unmodifiable([
      for (final entry in labelsById.entries)
        (id: entry.key, label: entry.value),
    ]);
  }

  int? get _selectedNakshatraIndex {
    const prefix = 'nakshatra-';
    final targetId = _selectedTargetId;
    if (targetId == null || !targetId.startsWith(prefix)) return null;
    final index = int.tryParse(targetId.substring(prefix.length));
    return index != null &&
            index >= 0 &&
            index < Astara3dNakshatraConstellations.patterns.length
        ? index
        : null;
  }

  void _retry() => _chartBloc?.add(const LifeMapChartEvent.refreshed());

  void _restoreCheckpoint(Astara3dChart chart, Astara3dTimeline timeline) {
    final modeBeforeRestore = _mode;
    final targetBeforeRestore = _selectedTargetId;
    final nakshatraParentBeforeRestore = _selectedNakshatraParentSignId;
    final chartVersion = _chartContentVersion(chart);
    if (_pendingTransitCheckpointChartVersion != null &&
        _pendingTransitCheckpointChartVersion != chartVersion) {
      _clearPendingTransitCheckpoint();
    }
    final store = widget.checkpointStore;
    final identity = _chartIdentity;
    final currentTargetId = _selectedTargetId;
    if (currentTargetId != null &&
        !_isChartTargetValid(chart, currentTargetId) &&
        !(currentTargetId.startsWith('transit-') && _transitLoading)) {
      _selectedTargetId = null;
      _selectedNakshatraParentSignId = null;
      _mode = _exploreTab;
    }
    if (_checkpointRestoredChartVersion == chartVersion) {
      _refreshToolbarIfStateChanged(
        modeBeforeRestore,
        targetBeforeRestore,
        nakshatraParentBeforeRestore,
      );
      return;
    }
    _selectedNakshatraParentSignId = null;
    _checkpointRestoredChartVersion = chartVersion;
    if (store == null || identity == null || identity.id.isEmpty) {
      _refreshToolbarIfStateChanged(
        modeBeforeRestore,
        targetBeforeRestore,
        nakshatraParentBeforeRestore,
      );
      return;
    }
    final checkpoint = store.restore(
      identityVersion: _chartIdentityVersion(identity, _sessionRevision),
      chartVersion: chartVersion,
    );
    if (checkpoint == null) {
      _refreshToolbarIfStateChanged(
        modeBeforeRestore,
        targetBeforeRestore,
        nakshatraParentBeforeRestore,
      );
      return;
    }

    _pausePlayback();
    final selectedTargetId = checkpoint.selectedTargetId;
    _positionMilliseconds = checkpoint.positionMilliseconds.clamp(
      0,
      timeline.durationMilliseconds,
    );
    _playbackDurationMilliseconds = timeline.durationMilliseconds;
    if (!checkpoint.isExploring) {
      _clearPendingTransitCheckpoint();
      _mode = _filmTab;
      _selectedTargetId = null;
      _selectedNakshatraParentSignId = null;
    } else if (selectedTargetId != null &&
        selectedTargetId.startsWith('transit-')) {
      _mode = _exploreTab;
      if (_transitLoading || _transitResult == null) {
        _pendingTransitCheckpointTargetId = selectedTargetId;
        _pendingTransitCheckpointChartVersion = chartVersion;
        _selectedTargetId = null;
        _selectedNakshatraParentSignId = null;
      } else if (_isChartTargetValid(chart, selectedTargetId)) {
        _clearPendingTransitCheckpoint();
        _selectedTargetId = selectedTargetId;
        _selectedNakshatraParentSignId = null;
      } else {
        _clearPendingTransitCheckpoint();
        _selectedTargetId = null;
        _selectedNakshatraParentSignId = null;
      }
    } else {
      _clearPendingTransitCheckpoint();
      final hasValidSelection =
          selectedTargetId == null ||
          _isChartTargetValid(chart, selectedTargetId);
      _mode = _exploreTab;
      _selectedTargetId = hasValidSelection ? selectedTargetId : null;
      final parentSignId = checkpoint.selectedNakshatraParentSignId;
      final selectedNakshatraIndex = selectedTargetId == null
          ? null
          : _nakshatraIndexFromTarget(selectedTargetId);
      if (hasValidSelection &&
          selectedNakshatraIndex != null &&
          parentSignId != null &&
          _isNakshatraParentSignValid(
            chart,
            parentSignId,
            selectedNakshatraIndex,
          )) {
        _selectedNakshatraParentSignId = parentSignId;
      }
    }
    _refreshToolbarIfStateChanged(
      modeBeforeRestore,
      targetBeforeRestore,
      nakshatraParentBeforeRestore,
    );
  }

  /// The chart builder restores content inside BlocBuilder, while the mode
  /// toolbar is its sibling and needs the owning screen to rebuild.
  void _refreshToolbarIfStateChanged(
    int previousMode,
    String? previousTargetId,
    String? previousNakshatraParentSignId,
  ) {
    if ((_mode == previousMode &&
            _selectedTargetId == previousTargetId &&
            _selectedNakshatraParentSignId == previousNakshatraParentSignId) ||
        _checkpointToolbarRefreshScheduled) {
      return;
    }
    _checkpointToolbarRefreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkpointToolbarRefreshScheduled = false;
      if (mounted) setState(() {});
    });
  }

  void _saveCheckpoint() {
    final store = widget.checkpointStore;
    final identity = _chartIdentity;
    final chart = _normalizedChart;
    final timeline = _timeline;
    if (store == null ||
        identity == null ||
        identity.id.isEmpty ||
        chart == null ||
        timeline == null) {
      return;
    }
    if (_playing) {
      _positionMilliseconds = _samplePlaybackPosition(
        timeline.durationMilliseconds,
      );
    }
    final chartVersion = _chartContentVersion(chart);
    final pendingTargetId =
        _pendingTransitCheckpointChartVersion == chartVersion
        ? _pendingTransitCheckpointTargetId
        : null;
    final targetId = _selectedTargetId ?? pendingTargetId;
    final hasValidSelection =
        targetId == null ||
        (targetId.startsWith('transit-') && _transitLoading) ||
        _isChartTargetValid(chart, targetId);
    final isExploring = _mode == _exploreTab && hasValidSelection;
    final selectedNakshatraParentSignId = _selectedNakshatraParentSignId;
    final selectedNakshatraIndex = targetId == null
        ? null
        : _nakshatraIndexFromTarget(targetId);
    final nakshatraParentSignId =
        isExploring &&
            selectedNakshatraIndex != null &&
            selectedNakshatraParentSignId != null &&
            _isNakshatraParentSignValid(
              chart,
              selectedNakshatraParentSignId,
              selectedNakshatraIndex,
            )
        ? selectedNakshatraParentSignId
        : null;
    store.save(
      Astara3dSessionCheckpoint(
        identityVersion: _chartIdentityVersion(identity, _sessionRevision),
        chartVersion: _chartContentVersion(chart),
        positionMilliseconds: _positionMilliseconds.clamp(
          0,
          timeline.durationMilliseconds,
        ),
        isExploring: isExploring,
        selectedTargetId: isExploring ? targetId : null,
        selectedNakshatraParentSignId: nakshatraParentSignId,
      ),
    );
  }

  bool _isChartTargetValid(Astara3dChart chart, String targetId) {
    if (targetId.startsWith('nakshatra-')) {
      final index = int.tryParse(targetId.substring('nakshatra-'.length));
      return index != null &&
          index >= 0 &&
          index < Astara3dNakshatraConstellations.patterns.length;
    }
    if (targetId.startsWith('transit-')) {
      return _mode == _exploreTab &&
          _availableTransitPositions.any(
            (position) =>
                'transit-${position.planet.wireValue.toLowerCase()}' ==
                targetId,
          );
    }

    bool hasPlanetPosition(Astara3dBody body) =>
        Astara3dCoordinates.planetPosition(
          sign: body.sign,
          degree: body.degree,
        ) !=
        null;

    final houseSigns = Astara3dZodiacWheelGeometry.houseSignRecords(
      chart.houses,
      birthTimeVerified: chart.birthTimeVerified,
    );
    bool hasHousePosition(Astara3dHouse house) =>
        Astara3dZodiacWheelGeometry.houseNumberRadiusFor(
          house.number,
          houseSigns,
        ) !=
        null;

    if (targetId == 'ascendant') {
      return Astara3dCoordinates.planetPosition(
            sign: chart.ascendantSign,
            degree: chart.ascendantDegree,
          ) !=
          null;
    }
    if (chart.bodies.any(
      (body) => body.id == targetId && hasPlanetPosition(body),
    )) {
      return true;
    }
    if (chart.houses.any(
      (house) => house.id == targetId && hasHousePosition(house),
    )) {
      return true;
    }
    if (chart.aspects.any(
      (aspect) =>
          aspect.id == targetId &&
          chart.bodies.any(
            (body) =>
                body.planet == aspect.sourcePlanet && hasPlanetPosition(body),
          ) &&
          chart.houses.any(
            (house) =>
                house.id == 'house-${aspect.targetHouseNumber}' &&
                hasHousePosition(house),
          ),
    )) {
      return true;
    }
    if (ZodiacSign.values
        .take(12)
        .any((sign) => targetId == 'sign-${sign.name.toLowerCase()}')) {
      return true;
    }
    return false;
  }

  void _onSceneError(Object _) {
    if (mounted) setState(() => _sceneFailed = true);
  }

  void _ensureTransitPositions({
    required UserEntity? user,
    required AstrologyMode mode,
    required String languageCode,
  }) {
    if (!_rendererActive || _transitPlayback != null) return;
    final load = widget.loadTransits;
    if (load == null || user == null) {
      final alreadyUnavailable =
          !_transitLoading &&
          _transitResult?.status == PlanetTransitResultStatus.unavailable &&
          _transitResult?.unavailableReason ==
              PlanetTransitUnavailableReason.dependencyUnavailable;
      if (!alreadyUnavailable) {
        _transitLoadGeneration++;
        _transitLoadKey = null;
        _transitLoading = false;
        _transitResult = PlanetTransitResult(
          status: PlanetTransitResultStatus.unavailable,
          unavailableReason:
              PlanetTransitUnavailableReason.dependencyUnavailable,
          evaluatedAtUtc: DateTime.now().toUtc(),
        );
      }
      return;
    }
    final timezone = _transitTimezoneFromUser(user);
    final at = _transitEvaluationTime(DateTime.now());
    final localDate = at.toLocal();
    final key = [
      user.id,
      mode.wireValue,
      timezone,
      localDate.year,
      localDate.month,
      localDate.day,
    ].join('|');
    if (_transitLoadKey == key) return;

    _transitLoadKey = key;
    _transitLoading = true;
    final generation = ++_transitLoadGeneration;
    unawaited(() async {
      late final PlanetTransitResult result;
      try {
        result = await load(
          at: at,
          timezone: timezone,
          mode: mode,
          languageCode: languageCode,
        );
      } on Object catch (error) {
        appTalker.warning(
          'Astara 3D transit loading failed: ${error.runtimeType}',
        );
        result = PlanetTransitResult(
          status: PlanetTransitResultStatus.unavailable,
          unavailableReason: PlanetTransitUnavailableReason.requestFailed,
          evaluatedAtUtc: at.toUtc(),
        );
      }
      if (!mounted || generation != _transitLoadGeneration) return;
      setState(() {
        _transitResult = result;
        _transitLoading = false;
        final pendingTargetId = _pendingTransitCheckpointTargetId;
        final pendingChartVersion = _pendingTransitCheckpointChartVersion;
        _clearPendingTransitCheckpoint();
        final currentChart = _normalizedChart;
        if (pendingTargetId != null &&
            currentChart != null &&
            pendingChartVersion == _chartContentVersion(currentChart) &&
            _mode == _exploreTab &&
            _availableTransitPositions.any(
              (position) =>
                  'transit-${position.planet.wireValue.toLowerCase()}' ==
                  pendingTargetId,
            )) {
          _selectedTargetId = pendingTargetId;
        }
        final selectedTargetId = _selectedTargetId;
        if (selectedTargetId?.startsWith('transit-') == true &&
            !_availableTransitPositions.any(
              (position) =>
                  'transit-${position.planet.wireValue.toLowerCase()}' ==
                  selectedTargetId,
            )) {
          _selectedTargetId = null;
          _selectedNakshatraParentSignId = null;
        }
      });
      _scheduleNextTransitRefresh();
    }());
  }

  void _clearPendingTransitCheckpoint() {
    _pendingTransitCheckpointTargetId = null;
    _pendingTransitCheckpointChartVersion = null;
  }

  void _scheduleNextTransitRefresh() {
    _transitRefreshTimer?.cancel();
    if (_transitPlayback != null) return;
    if (widget.loadTransits == null || !_rendererActive) return;
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final untilMidnight = nextMidnight.difference(now);
    final refreshAtMidnight = untilMidnight <= _transitRefreshInterval;
    _transitRefreshTimer = Timer(
      refreshAtMidnight ? untilMidnight : _transitRefreshInterval,
      () {
        if (!mounted || !_rendererActive) return;
        if (_transitLoading) {
          _scheduleNextTransitRefresh();
          return;
        }
        _invalidateTransitLoad(clearResult: refreshAtMidnight);
        setState(() {});
        _scheduleNextTransitRefresh();
      },
    );
  }

  void _cancelTransitRefresh() {
    _transitRefreshTimer?.cancel();
    _transitRefreshTimer = null;
    _invalidateTransitLoad(clearResult: false);
  }

  void _invalidateTransitLoad({required bool clearResult}) {
    _transitLoadGeneration++;
    _transitLoadKey = null;
    _transitLoading = false;
    if (clearResult) _transitResult = null;
  }

  void _retryScene() {
    setState(() {
      _sceneFailed = false;
      _sceneRetryRevision++;
    });
  }

  Future<void> _showAssetCredits(
    BuildContext context,
    AppLocalizations l10n,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: SingleChildScrollView(
          child: SelectableText(
            '${l10n.threeDAssetCreditsBody}\n\n'
            'The Moon sharp — kongle — CC BY-SA 4.0 '
            '(https://sketchfab.com/3d-models/the-moon-sharp-1bc61d056d934523a3de63d713ce3377). '
            'Venus — kongle — CC BY-SA 4.0 '
            '(https://sketchfab.com/3d-models/venus-b306aaadbf2b4fcea1afa2db5ed75b4f). '
            'https://creativecommons.org/licenses/by-sa/4.0/',
            key: Astara3dKey.assetCreditsBody,
            style: context.textTheme.body.text4Intrinsic.copyWith(
              color: context.appColors.text.primary,
            ),
          ),
        ),
      ),
    ),
  );

  void _toggleSound() {
    final durationMilliseconds =
        _timeline?.durationMilliseconds ?? _playbackDurationMilliseconds;
    final positionMilliseconds = _playing
        ? _samplePlaybackPosition(durationMilliseconds)
        : _positionMilliseconds;
    setState(() {
      _soundEnabled = !_soundEnabled;
      if (_playing) _positionMilliseconds = positionMilliseconds;
    });
    if (_soundEnabled && _playing) {
      unawaited(
        _audioController.seekTo(Duration(milliseconds: positionMilliseconds)),
      );
      unawaited(_audioController.play());
    } else {
      unawaited(_audioController.pause());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final focusChart = _normalizedChart;
    final exploreActions = _mode == _exploreTab
        ? Astara3dCompactExploreMenu(
            showTransits: _showTransits,
            showDasha: _showDasha,
            canOpenTransitTimeline: focusChart?.mode == AstrologyMode.vedic,
            hasAvailableTransitBodies: _availableTransitPositions.isNotEmpty,
            selectedTransitDate:
                _transitPlayback?.position.toLocal() ?? _selectedTransitDate,
            onOverview: _selectOverview,
            onToggleTransits: _toggleTransits,
            onToggleDasha: _toggleDasha,
            onOpenTransitTimeline: () =>
                unawaited(_openTransitTimeline(context)),
            onChooseTransitBody: () {
              final chart = _normalizedChart;
              if (chart != null) _openTransitBodyPicker(context, chart);
            },
            onChooseNakshatra: () => _openNakshatraPicker(context),
            onChooseTransitDate: () => _chooseTransitDate(context),
            onReturnTransitToLive: () => _selectTransitDate(null),
          )
        : null;
    final content = _chartBloc == null
        ? _buildNoChartBloc(l10n)
        : BlocProvider<LifeMapChartBloc>.value(
            value: _chartBloc!,
            child: BlocBuilder<LifeMapChartBloc, LifeMapChartState>(
              builder: (context, state) =>
                  _buildChartContent(context, l10n, state),
            ),
          );
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          _chartIdentityFromUser(previous.user) !=
              _chartIdentityFromUser(current.user) ||
          _transitTimezoneFromUser(previous.user) !=
              _transitTimezoneFromUser(current.user) ||
          context.read<AuthBloc>().cacheSessionRevision != _sessionRevision,
      listener: (_, state) => _onAuthStateChanged(state),
      child: widget.isFullscreen
          ? KeyedSubtree(
              key: Astara3dKey.fullscreen,
              child: Scaffold(
                key: Astara3dKey.screen,
                backgroundColor: const Color(0xff080b16),
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: Color(0xff080b16)),
                    Positioned.fill(child: content),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: KeyedSubtree(
                        key: _fullscreenTopHudBoundsKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Astara3dFullscreenToolbar(
                              selectedMode: _mode,
                              onModeChanged: _toggleMode,
                              onBack: _backFromFullscreen,
                              onShowCredits: () =>
                                  _showAssetCredits(context, l10n),
                              exploreActions: exploreActions,
                            ),
                            if (_showTransitLegend)
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  AppSpacing.md,
                                  AppSpacing.xs,
                                  AppSpacing.md,
                                  0,
                                ),
                                child: Astara3dTransitLegend(
                                  isLoading: _transitLoading,
                                  result: _transitResult,
                                  timezone: _transitTimezoneLabel,
                                  onRetry: _retryTransits,
                                ),
                              ),
                            if (_mode == _exploreTab)
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  AppSpacing.md,
                                  AppSpacing.xs,
                                  AppSpacing.md,
                                  0,
                                ),
                                child: _buildFocusBreadcrumb(focusChart, l10n),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : AppScaffold(
              key: Astara3dKey.screen,
              title: l10n.threeDExperience,
              subtitle: l10n.threeDDiscoverHint,
              hasAppBarLeading: false,
              body: content,
            ),
    );
  }

  void _backFromFullscreen() {
    _pausePlayback();
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go(Routes.home);
    }
  }

  Widget _buildNoChartBloc(AppLocalizations l10n) => Astara3dStatusCard(
    key: Astara3dKey.emptyState,
    icon: Icons.auto_awesome,
    message: l10n.lifeMapChartEmpty,
    messageKey: Astara3dKey.emptyMessage,
    actionLabel: l10n.onboardingCreateBirthChart,
    actionKey: Astara3dKey.createChart,
    onAction: () => context.go(Routes.onboarding),
  );

  Widget _buildChartContent(
    BuildContext context,
    AppLocalizations l10n,
    LifeMapChartState state,
  ) {
    if (state.isBusy) {
      return const Astara3dLoadingState(key: Astara3dKey.loading);
    }
    if (state.status == AppBlocStatus.failure) {
      return Astara3dStatusCard(
        key: Astara3dKey.errorState,
        icon: Icons.cloud_off_outlined,
        message: l10n.lifeMapChartFailure,
        messageKey: Astara3dKey.errorMessage,
        actionLabel: l10n.journalRetryCta,
        actionKey: Astara3dKey.retry,
        onAction: _retry,
      );
    }
    if (state.isEmpty) {
      return Astara3dStatusCard(
        key: Astara3dKey.emptyState,
        icon: Icons.auto_awesome,
        message: l10n.lifeMapChartEmpty,
        messageKey: Astara3dKey.emptyMessage,
        actionLabel: l10n.onboardingCreateBirthChart,
        actionKey: Astara3dKey.createChart,
        onAction: () => context.go(Routes.onboarding),
      );
    }

    final sourceChart = state.chart;
    if (sourceChart == null) return const SizedBox.shrink();
    final user = context.read<AuthBloc>().state.user;
    final birthTimeVerified = user?.hasVerifiedBirthTime ?? false;
    final today = DateTime.now();
    final referenceDay = DateTime.utc(today.year, today.month, today.day);
    final sameTimelineInputs =
        identical(_timelineSource, sourceChart) &&
        _timelineBirthTimeVerified == birthTimeVerified &&
        _timelineReferenceDay == referenceDay;
    final localeChanged = _timelineLocaleName != l10n.localeName;
    if (!sameTimelineInputs || localeChanged) {
      final previousChart = _normalizedChart;
      final previousTimeline = _timeline;
      if (_playing && previousTimeline != null) {
        _positionMilliseconds = _samplePlaybackPosition(
          previousTimeline.durationMilliseconds,
        );
      }
      final previousCue = previousTimeline == null
          ? null
          : _currentCue(previousTimeline);
      final previousCueProgress = previousCue == null
          ? null
          : ((_positionMilliseconds - previousCue.startMilliseconds) /
                    previousCue.durationMilliseconds)
                .clamp(0.0, 1.0)
                .toDouble();
      final nextChart = Astara3dChart.fromResult(
        sourceChart,
        birthTimeVerified: birthTimeVerified,
      );
      final canPreserveProgress =
          previousChart != null &&
          previousCue != null &&
          previousCueProgress != null &&
          _chartGeometryVersion(previousChart) ==
              _chartGeometryVersion(nextChart) &&
          (previousCue.targetId == null ||
              _isChartTargetValid(nextChart, previousCue.targetId!)) &&
          (_selectedTargetId == null ||
              _isChartTargetValid(nextChart, _selectedTargetId!));
      _timelineSource = sourceChart;
      _timelineBirthTimeVerified = birthTimeVerified;
      _timelineReferenceDay = referenceDay;
      _timelineLocaleName = l10n.localeName;
      _normalizedChart = nextChart;
      _timeline = Astara3dTimeline.create(
        chart: _normalizedChart!,
        referenceDate: today,
        l10n: l10n,
      );
      var preservedProgress = false;
      if (canPreserveProgress) {
        Astara3dTimelineCue? localizedCue;
        for (final cue in _timeline!.cues) {
          if (cue.id == previousCue.id &&
              cue.kind == previousCue.kind &&
              cue.targetId == previousCue.targetId) {
            localizedCue = cue;
            break;
          }
        }
        if (localizedCue != null) {
          _positionMilliseconds =
              localizedCue.startMilliseconds +
              (localizedCue.durationMilliseconds * previousCueProgress).round();
          preservedProgress = true;
          _reanchorPlaybackClock(
            _positionMilliseconds,
            _timeline!.durationMilliseconds,
          );
        }
      }
      if (previousTimeline != null && !preservedProgress) {
        if (_playing) _pausePlayback();
        _positionMilliseconds = 0;
      }
    }
    final chart = _normalizedChart!;
    final timeline = _timeline!;
    _ensureTransitPositions(
      user: user,
      mode: chart.mode,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    _restoreCheckpoint(chart, timeline);
    final availableTransitBodyPositions = _availableTransitPositions;
    final cue = _currentCue(timeline);
    final caption = _mode == _exploreTab
        ? _selectedTargetId == null
              ? l10n.threeDDiscoverHint
              : _captionForTarget(chart, _selectedTargetId!, l10n) ??
                    l10n.threeDDiscoverHint
        : cue?.caption ?? l10n.threeDDiscoverHint;
    final duration = timeline.durationMilliseconds;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (widget.isFullscreen) {
          return _buildFullscreenReadyContent(
            context,
            chart: chart,
            timeline: timeline,
            caption: caption,
            birthMoment: cue?.birthMoment,
            constraints: constraints,
            l10n: l10n,
          );
        }
        final sceneHeight = math.min(constraints.maxHeight * 0.52, 400.h);
        return SingleChildScrollView(
          key: Astara3dKey.contentScroll,
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSegmentedTabs(
                items: [
                  AppSegmentedTabItem(
                    label: l10n.threeDFilm,
                    itemKey: Astara3dKey.filmMode,
                    isExpanded: true,
                    selectedSemantics: true,
                  ),
                  AppSegmentedTabItem(
                    label: l10n.threeDExplore,
                    itemKey: Astara3dKey.exploreMode,
                    isExpanded: true,
                    selectedSemantics: true,
                  ),
                ],
                selectedIndex: _mode,
                onChanged: _toggleMode,
              ),
              SizedBox(height: AppSpacing.md),
              if (_mode == _exploreTab) ...[
                _buildFocusBreadcrumb(chart, l10n),
                SizedBox(height: AppSpacing.xs),
              ],
              SizedBox(
                key: Astara3dKey.scene,
                height: sceneHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: KeyedSubtree(
                    key: _inlineSceneBoundsKey,
                    child: _buildScene(
                      context,
                      chart: chart,
                      timeline: timeline,
                    ),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.md),
              Astara3dCaptionCard(caption: caption),
              if (_mode == _exploreTab && _selectedTargetId != null) ...[
                SizedBox(height: AppSpacing.sm),
                Astara3dSelectionDetails(
                  chart: chart,
                  targetId: _selectedTargetId,
                  transitResult: _showTransits ? _transitResult : null,
                  showDasha: _showDasha,
                  referenceDay: _dashaReferenceDay,
                  showTitle: false,
                ),
              ],
              SizedBox(height: AppSpacing.sm),
              if (_mode == _filmTab)
                Astara3dFilmControls(
                  isPlaying: _playing,
                  soundEnabled: _soundEnabled,
                  positionMilliseconds: _positionMilliseconds,
                  durationMilliseconds: duration,
                  onToggle: () => _togglePlayback(duration),
                  onToggleSound: _toggleSound,
                  onSeek: _onSeek,
                )
              else
                Astara3dExploreControls(
                  onOverview: _selectOverview,
                  showTransits: _showTransits,
                  showDasha: _showDasha,
                  canOpenTransitTimeline: chart.mode == AstrologyMode.vedic,
                  hasAvailableTransitBodies:
                      availableTransitBodyPositions.isNotEmpty,
                  onToggleTransits: _toggleTransits,
                  onToggleDasha: _toggleDasha,
                  onOpenTransitTimeline: () =>
                      unawaited(_openTransitTimeline(context)),
                  onChooseTransitBody: () =>
                      _openTransitBodyPicker(context, chart),
                  onChooseNakshatra: () => _openNakshatraPicker(context),
                  selectedTransitDate:
                      _transitPlayback?.position.toLocal() ??
                      _selectedTransitDate,
                  onChooseTransitDate: () => _chooseTransitDate(context),
                  onReturnTransitToLive: () => _selectTransitDate(null),
                ),
              TextButton.icon(
                key: Astara3dKey.assetCreditsButton,
                onPressed: () => _showAssetCredits(context, l10n),
                icon: const Icon(Icons.info_outline),
                label: Text(l10n.threeDAssetCredits),
              ),
              if (_sceneFailed)
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(
                        l10n.lifeMapChartFailure,
                        key: Astara3dKey.sceneError,
                        style: context.textTheme.body.text4Intrinsic.copyWith(
                          color: context.appColors.status.error,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: Astara3dKey.sceneRetry,
                      onPressed: _retryScene,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.journalRetryCta),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFullscreenReadyContent(
    BuildContext context, {
    required Astara3dChart chart,
    required Astara3dTimeline timeline,
    required String caption,
    required Astara3dBirthMoment? birthMoment,
    required BoxConstraints constraints,
    required AppLocalizations l10n,
  }) {
    ScreenUtilPlus.of(context);
    final colors = context.appColors;
    final hudColor = colors.bg.scaffold;
    return Stack(
      fit: StackFit.expand,
      children: [
        SizedBox(
          key: Astara3dKey.scene,
          child: KeyedSubtree(
            key: _fullscreenSceneBoundsKey,
            child: _buildScene(context, chart: chart, timeline: timeline),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: math.min(constraints.maxHeight * 0.28, 232.h),
          child: IgnorePointer(
            key: Astara3dKey.bottomHudGradientPointer,
            child: DecoratedBox(
              key: Astara3dKey.bottomHudGradient,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    hudColor.withValues(alpha: 0),
                    hudColor.withValues(alpha: 0.34),
                    hudColor.withValues(alpha: 0.9),
                  ],
                  stops: const [0, 0.48, 1],
                ),
              ),
            ),
          ),
        ),
        if (_mode == _filmTab)
          Astara3dTransitionOverlay(
            timeline: timeline,
            positionMilliseconds: _positionMilliseconds,
            isPlaying: _playing,
          ),
        if (_mode == _filmTab && birthMoment != null)
          Positioned.fill(
            child: Align(
              child: IgnorePointer(
                child: Astara3dBirthClockOverlay(birthMoment: birthMoment),
              ),
            ),
          ),
        Positioned(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: 0,
          child: KeyedSubtree(
            key: _fullscreenBottomHudBoundsKey,
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.min(constraints.maxHeight * 0.34, 240.h),
                ),
                child: SingleChildScrollView(
                  reverse: true,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_mode == _filmTab) ...[
                        Row(
                          children: [
                            Expanded(child: _compactCaption(context, caption)),
                            if (_positionMilliseconds <
                                timeline.openingDurationMilliseconds) ...[
                              SizedBox(width: AppSpacing.xs),
                              IconButton(
                                key: Astara3dKey.skipOpening,
                                tooltip: l10n.threeDSkipOpening,
                                onPressed: () => _onSeek(
                                  timeline.openingDurationMilliseconds
                                      .toDouble(),
                                ),
                                style: _cornerIconStyle(colors),
                                icon: Icon(Icons.fast_forward, size: 22.r),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Astara3dFilmControls(
                          isPlaying: _playing,
                          soundEnabled: _soundEnabled,
                          positionMilliseconds: _positionMilliseconds,
                          durationMilliseconds: timeline.durationMilliseconds,
                          onToggle: () =>
                              _togglePlayback(timeline.durationMilliseconds),
                          onToggleSound: _toggleSound,
                          onSeek: _onSeek,
                          compact: true,
                        ),
                      ] else
                        _compactCaption(
                          context,
                          caption,
                          child: _selectedTargetId == null
                              ? null
                              : Astara3dSelectionDetails(
                                  chart: chart,
                                  targetId: _selectedTargetId,
                                  transitResult: _showTransits
                                      ? _transitResult
                                      : null,
                                  showDasha: _showDasha,
                                  referenceDay: _dashaReferenceDay,
                                  showTitle: false,
                                ),
                        ),
                      if (_sceneFailed)
                        Padding(
                          padding: EdgeInsets.only(top: AppSpacing.xs),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.lifeMapChartFailure,
                                  key: Astara3dKey.sceneError,
                                  style: context.textTheme.body.text4Intrinsic
                                      .copyWith(color: colors.status.error),
                                ),
                              ),
                              TextButton.icon(
                                key: Astara3dKey.sceneRetry,
                                onPressed: _retryScene,
                                icon: const Icon(Icons.refresh),
                                label: Text(l10n.journalRetryCta),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _compactCaption(
    BuildContext context,
    String caption, {
    Widget? child,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: _hudPillBackground.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(
        color: context.appColors.text.base.white.withValues(alpha: 0.2),
      ),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Astara3dCaptionCard(caption: caption, compact: true),
          if (child != null) ...[SizedBox(height: AppSpacing.xs), child],
        ],
      ),
    ),
  );

  void _scheduleFocusSafeRectMeasurement() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      void clearInvalidMeasurement() {
        if (_focusSafeRectNormalized == Rect.zero) return;
        setState(() => _focusSafeRectNormalized = Rect.zero);
      }

      final sceneContext = widget.isFullscreen
          ? _fullscreenSceneBoundsKey.currentContext
          : _inlineSceneBoundsKey.currentContext;
      final scene = sceneContext?.findRenderObject();
      if (scene is! RenderBox ||
          !scene.attached ||
          !scene.hasSize ||
          scene.size.width <= 0 ||
          scene.size.height <= 0 ||
          !scene.size.width.isFinite ||
          !scene.size.height.isFinite) {
        clearInvalidMeasurement();
        return;
      }

      final sceneOrigin = scene.localToGlobal(Offset.zero);
      if (!sceneOrigin.dx.isFinite || !sceneOrigin.dy.isFinite) {
        clearInvalidMeasurement();
        return;
      }

      var topHudBottom = 0.0;
      var bottomHudTop = scene.size.height;
      if (widget.isFullscreen) {
        final top = _fullscreenTopHudBoundsKey.currentContext
            ?.findRenderObject();
        final bottom = _fullscreenBottomHudBoundsKey.currentContext
            ?.findRenderObject();
        if (top is! RenderBox ||
            bottom is! RenderBox ||
            !top.attached ||
            !bottom.attached ||
            !top.hasSize ||
            !bottom.hasSize ||
            !top.size.height.isFinite) {
          clearInvalidMeasurement();
          return;
        }
        final topHudBottomGlobal = top.localToGlobal(
          Offset(0, top.size.height),
        );
        final bottomHudTopGlobal = bottom.localToGlobal(Offset.zero);
        topHudBottom = topHudBottomGlobal.dy - sceneOrigin.dy;
        bottomHudTop = bottomHudTopGlobal.dy - sceneOrigin.dy;
      } else {
        final legend = _inlineTransitLegendBoundsKey.currentContext
            ?.findRenderObject();
        if (legend != null) {
          if (legend is! RenderBox ||
              !legend.attached ||
              !legend.hasSize ||
              !legend.size.height.isFinite) {
            clearInvalidMeasurement();
            return;
          }
          topHudBottom =
              legend.localToGlobal(Offset(0, legend.size.height)).dy -
              sceneOrigin.dy;
        }
      }
      if (!topHudBottom.isFinite || !bottomHudTop.isFinite) {
        clearInvalidMeasurement();
        return;
      }

      final inset = AppSpacing.xs;
      final next = Rect.fromLTRB(
        inset / scene.size.width,
        (topHudBottom + inset) / scene.size.height,
        (scene.size.width - inset) / scene.size.width,
        (bottomHudTop - inset) / scene.size.height,
      );
      if (next.left < 0 ||
          next.top < 0 ||
          next.right > 1 ||
          next.bottom > 1 ||
          next.width <= 0 ||
          next.height <= 0) {
        clearInvalidMeasurement();
        return;
      }

      final current = _focusSafeRectNormalized;
      final changed =
          (current.left - next.left).abs() > 0.002 ||
          (current.top - next.top).abs() > 0.002 ||
          (current.right - next.right).abs() > 0.002 ||
          (current.bottom - next.bottom).abs() > 0.002;
      if (changed) {
        setState(() => _focusSafeRectNormalized = next);
      }
    });
  }

  ButtonStyle _cornerIconStyle(AppColors colors) => IconButton.styleFrom(
    foregroundColor: colors.text.base.white,
    backgroundColor: _hudPillBackground.withValues(alpha: 0.72),
    side: BorderSide(color: colors.text.base.white.withValues(alpha: 0.24)),
    shape: const CircleBorder(),
    // Keep this icon target at 48 logical pixels on compact screens.
    minimumSize: const Size.square(48),
    padding: EdgeInsets.zero,
  );

  Widget _buildScene(
    BuildContext context, {
    required Astara3dChart chart,
    required Astara3dTimeline timeline,
  }) {
    _scheduleFocusSafeRectMeasurement();
    final l10n = AppLocalizations.of(context)!;
    final options = _chartTargetOptions(chart, l10n);
    final chooseChartObject = CustomSemanticsAction(
      label: l10n.threeDChooseChartObject,
    );
    return Semantics(
      key: widget.isFullscreen ? Astara3dKey.chartTargetPickerAction : null,
      container: true,
      explicitChildNodes: true,
      label: l10n.threeDExperience,
      customSemanticsActions: options.isEmpty
          ? const {}
          : {chooseChartObject: () => _openChartTargetPicker(context, options)},
      child: KeyedSubtree(
        key: ValueKey<int>(_sceneRetryRevision),
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.sceneBuilder?.call(
                  context,
                  isActive: _rendererActive,
                  isExploring: _mode == _exploreTab,
                  chart: chart,
                  timeline: timeline,
                  positionMilliseconds: _positionMilliseconds,
                  selectedTargetId: _selectedTargetId,
                  onSelection: _onSceneSelection,
                  onError: _onSceneError,
                ) ??
                Astara3dScene(
                  isActive: _rendererActive,
                  isPlaying: _playing,
                  isExploring: _mode == _exploreTab,
                  showTransits: _showTransits,
                  showDasha: _showDasha,
                  dashaReferenceDay: _dashaReferenceDay,
                  chart: chart,
                  transitResult: _transitResult,
                  focusSafeRectNormalized: _focusSafeRectNormalized,
                  timeline: timeline,
                  positionMilliseconds: _positionMilliseconds,
                  timelineSeekRevision: _timelineSeekRevision,
                  selectedTargetId: _selectedTargetId,
                  onSelection: _onSceneSelection,
                  onError: _onSceneError,
                ),
            if (!widget.isFullscreen && _showTransitLegend)
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: Astara3dTransitLegend(
                  key: _inlineTransitLegendBoundsKey,
                  isLoading: _transitLoading,
                  result: _transitResult,
                  timezone: _transitTimezoneLabel,
                  onRetry: _retryTransits,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFocusBreadcrumb(Astara3dChart? chart, AppLocalizations l10n) =>
      Astara3dFocusBreadcrumb(
        steps: chart == null
            ? [
                (
                  targetId: null,
                  label: '12',
                  semanticLabel: '12 · ${l10n.threeDOverview}',
                ),
              ]
            : _focusBreadcrumbSteps(chart, l10n),
        onSelect: (targetId) {
          if (targetId == _selectedTargetId) return;
          if (targetId == null) {
            _selectOverview();
          } else {
            _selectTarget(targetId, requireActiveRenderer: false);
          }
        },
      );

  List<Astara3dFocusBreadcrumbStep> _focusBreadcrumbSteps(
    Astara3dChart chart,
    AppLocalizations l10n,
  ) {
    final steps = <Astara3dFocusBreadcrumbStep>[
      (
        targetId: null,
        label: '12',
        semanticLabel: '12 · ${l10n.threeDOverview}',
      ),
    ];
    final targetId = _selectedTargetId;
    if (targetId == null) return steps;

    final nakshatraIndex = _focusNakshatraIndexForTarget(chart, targetId, l10n);
    final nakshatraParentSignId = targetId.startsWith('nakshatra-')
        ? _selectedNakshatraParentSignId
        : null;
    final selectedSign =
        nakshatraParentSignId != null &&
            nakshatraIndex != null &&
            _isNakshatraParentSignValid(
              chart,
              nakshatraParentSignId,
              nakshatraIndex,
            )
        ? _focusSignForTarget(chart, nakshatraParentSignId)
        : _focusSignForTarget(chart, targetId);
    if (selectedSign != null) {
      steps.add((
        targetId: 'sign-${selectedSign.name}',
        label: selectedSign.displayName(l10n, mode: chart.mode),
        semanticLabel: selectedSign.displayName(l10n, mode: chart.mode),
      ));
    }

    if (nakshatraIndex != null) {
      if (selectedSign == null) {
        final nakshatraSign = _signForNakshatraIndex(nakshatraIndex);
        steps.add((
          targetId: 'sign-${nakshatraSign.name}',
          label: nakshatraSign.displayName(l10n, mode: chart.mode),
          semanticLabel: nakshatraSign.displayName(l10n, mode: chart.mode),
        ));
      }
      final pattern = Astara3dNakshatraConstellations.patterns[nakshatraIndex];
      final isNakshatraTarget = targetId.startsWith('nakshatra-');
      steps.add((
        targetId: isNakshatraTarget ? targetId : 'nakshatra-$nakshatraIndex',
        label: _shortNakshatraName(pattern.name),
        semanticLabel: pattern.name.nakshatraDisplayName(l10n),
      ));
    }

    final planet = _focusPlanetForTarget(chart, targetId, l10n);
    if (planet != null) {
      steps.add((
        targetId: targetId,
        label: planet.label,
        semanticLabel: planet.semanticLabel,
      ));
    } else if (!targetId.startsWith('sign-') &&
        !targetId.startsWith('nakshatra-')) {
      final label = _captionForTarget(chart, targetId, l10n);
      if (label != null) {
        steps.add((targetId: targetId, label: label, semanticLabel: label));
      }
    }
    return steps;
  }

  ZodiacSign? _focusSignForTarget(Astara3dChart chart, String targetId) {
    for (final sign in ZodiacSign.values.take(12)) {
      if (targetId == 'sign-${sign.name.toLowerCase()}') return sign;
    }
    for (final body in chart.bodies) {
      if (body.id == targetId &&
          body.sign != null &&
          body.sign != ZodiacSign.unknown) {
        return body.sign;
      }
    }
    if (targetId == 'ascendant' &&
        chart.ascendantSign != null &&
        chart.ascendantSign != ZodiacSign.unknown) {
      return chart.ascendantSign;
    }
    for (final house in chart.houses) {
      if (house.id == targetId &&
          house.sign != null &&
          house.sign != ZodiacSign.unknown) {
        return house.sign;
      }
    }
    for (final position
        in _transitResult?.positions ?? const <PlanetTransitPosition>[]) {
      if ('transit-${position.planet.wireValue.toLowerCase()}' == targetId &&
          position.longitudeDegrees.isFinite) {
        final signIndex = (position.longitudeDegrees / 30).floor().clamp(0, 11);
        return ZodiacSign.values[signIndex];
      }
    }
    final nakshatraIndex = _nakshatraIndexFromTarget(targetId);
    return nakshatraIndex == null
        ? null
        : _signForNakshatraIndex(nakshatraIndex);
  }

  String? _signTargetForFocus(Astara3dChart chart, String? targetId) {
    if (targetId == null) return null;
    if (targetId.startsWith('sign-')) {
      return _isChartTargetValid(chart, targetId) ? targetId : null;
    }
    if (targetId.startsWith('nakshatra-')) {
      final parentSignId = _selectedNakshatraParentSignId;
      final nakshatraIndex = _nakshatraIndexFromTarget(targetId);
      if (parentSignId != null &&
          nakshatraIndex != null &&
          _isNakshatraParentSignValid(chart, parentSignId, nakshatraIndex)) {
        return parentSignId;
      }
    }
    final sign = _focusSignForTarget(chart, targetId);
    return sign == null ? null : 'sign-${sign.name.toLowerCase()}';
  }

  String _signTargetForNakshatraSelection(
    Astara3dChart chart,
    String? currentTargetId,
    int nakshatraIndex,
  ) {
    final currentSignId = _signTargetForFocus(chart, currentTargetId);
    if (currentSignId != null &&
        _isNakshatraParentSignValid(chart, currentSignId, nakshatraIndex)) {
      return currentSignId;
    }
    return _signTargetForNakshatraIndex(nakshatraIndex);
  }

  String _signTargetForNakshatraIndex(int nakshatraIndex) {
    final sign = _signForNakshatraIndex(nakshatraIndex);
    return 'sign-${sign.name.toLowerCase()}';
  }

  bool _isNakshatraParentSignValid(
    Astara3dChart chart,
    String parentSignId,
    int nakshatraIndex,
  ) {
    if (nakshatraIndex < 0 ||
        nakshatraIndex >= Astara3dNakshatraConstellations.patterns.length ||
        !_isChartTargetValid(chart, parentSignId)) {
      return false;
    }

    ZodiacSign? parentSign;
    for (final sign in ZodiacSign.values.take(12)) {
      if (parentSignId == 'sign-${sign.name.toLowerCase()}') {
        parentSign = sign;
        break;
      }
    }
    if (parentSign == null) return false;

    final signIndex = ZodiacSign.values.indexOf(parentSign);
    return Astara3dNakshatraGeometry.nakshatraIndicesForSign(
      signIndex,
    ).contains(nakshatraIndex);
  }

  int? _focusNakshatraIndexForTarget(
    Astara3dChart chart,
    String targetId,
    AppLocalizations l10n,
  ) {
    final selectedNakshatra = _nakshatraIndexFromTarget(targetId);
    if (selectedNakshatra != null || chart.mode != AstrologyMode.vedic) {
      return selectedNakshatra;
    }
    for (final body in chart.bodies) {
      if (body.id != targetId || body.lunarMansion == null) continue;
      final displayName = body.lunarMansion!.nakshatraDisplayName(l10n);
      for (final pattern in Astara3dNakshatraConstellations.patterns) {
        if (pattern.name.nakshatraDisplayName(l10n) == displayName) {
          return pattern.index;
        }
      }
    }
    for (final position
        in _transitResult?.positions ?? const <PlanetTransitPosition>[]) {
      if ('transit-${position.planet.wireValue.toLowerCase()}' == targetId &&
          position.longitudeDegrees.isFinite) {
        return (position.longitudeDegrees /
                Astara3dNakshatraConstellations.spanDegrees)
            .floor()
            .clamp(0, 26);
      }
    }
    return null;
  }

  ({String label, String semanticLabel})? _focusPlanetForTarget(
    Astara3dChart chart,
    String targetId,
    AppLocalizations l10n,
  ) {
    for (final body in chart.bodies) {
      if (body.id == targetId && body.planet != AstrologyPlanet.unknown) {
        final name = body.planet.displayName(l10n, mode: chart.mode);
        return (label: name, semanticLabel: name);
      }
    }
    for (final position
        in _transitResult?.positions ?? const <PlanetTransitPosition>[]) {
      if ('transit-${position.planet.wireValue.toLowerCase()}' == targetId) {
        final name = position.planet.displayName(l10n, mode: chart.mode);
        return (label: name, semanticLabel: '$name · ${l10n.threeDTransit}');
      }
    }
    return null;
  }

  static int? _nakshatraIndexFromTarget(String targetId) {
    if (!targetId.startsWith('nakshatra-')) return null;
    final index = int.tryParse(targetId.substring('nakshatra-'.length));
    return index != null &&
            index >= 0 &&
            index < Astara3dNakshatraConstellations.patterns.length
        ? index
        : null;
  }

  static ZodiacSign _signForNakshatraIndex(int index) {
    final centerLongitude =
        (index + 0.5) * Astara3dNakshatraConstellations.spanDegrees;
    final signIndex = (centerLongitude / 30).floor().clamp(0, 11);
    return ZodiacSign.values[signIndex];
  }

  static String _shortNakshatraName(String name) => switch (name) {
    'Purva Phalguni' => 'P. Phalguni',
    'Uttara Phalguni' => 'U. Phalguni',
    'Purva Ashadha' => 'P. Ashadha',
    'Uttara Ashadha' => 'U. Ashadha',
    'Purva Bhadrapada' => 'P. Bhadrapada',
    'Uttara Bhadrapada' => 'U. Bhadrapada',
    _ => name,
  };

  bool _sceneFailed = false;

  Astara3dTimelineCue? _currentCue(Astara3dTimeline timeline) {
    if (timeline.cues.isEmpty) return null;
    for (final cue in timeline.cues) {
      final end = cue.startMilliseconds + cue.durationMilliseconds;
      if (_positionMilliseconds >= cue.startMilliseconds &&
          _positionMilliseconds < end) {
        return cue;
      }
    }
    return timeline.cues.last;
  }

  String? _captionForTarget(
    Astara3dChart chart,
    String targetId,
    AppLocalizations l10n,
  ) {
    final ascendantSign = chart.ascendantSign;
    if (targetId == 'ascendant' && ascendantSign != null) {
      return l10n.rectificationQaResultAscendantLabel(
        ascendantSign.displayName(l10n, mode: chart.mode),
      );
    }
    if (targetId.startsWith('nakshatra-')) {
      final index = int.tryParse(targetId.substring('nakshatra-'.length));
      if (index != null &&
          index >= 0 &&
          index < Astara3dNakshatraConstellations.patterns.length) {
        return Astara3dNakshatraConstellations.patterns[index].name
            .nakshatraDisplayName(l10n);
      }
    }
    for (final position
        in _transitResult?.positions ?? const <PlanetTransitPosition>[]) {
      final id = 'transit-${position.planet.wireValue.toLowerCase()}';
      if (id != targetId) continue;
      final longitude = position.longitudeDegrees;
      final sign = ZodiacSign.values[(longitude / 30).floor()];
      final planetName = position.planet.displayName(l10n, mode: chart.mode);
      final signName = sign.displayName(l10n, mode: chart.mode);
      return '${l10n.threeDTransit} · ${l10n.homeTransitTitle(planetName, signName)}';
    }
    for (final body in chart.bodies) {
      if (body.id == targetId) {
        final planetName = body.planet.displayName(l10n, mode: chart.mode);
        return body.lunarMansion == null
            ? planetName
            : '$planetName · ${body.lunarMansion}';
      }
    }
    for (final house in chart.houses) {
      if (house.id == targetId) return l10n.homeTransitHouseLabel(house.number);
    }
    for (final aspect in chart.aspects) {
      if (aspect.id == targetId) {
        final planetName = aspect.sourcePlanet.displayName(
          l10n,
          mode: chart.mode,
        );
        return l10n.threeDFilmAspect(
          planetName,
          l10n.homeTransitHouseLabel(aspect.targetHouseNumber),
        );
      }
    }
    final reportedSigns = <ZodiacSign>{
      for (final body in chart.bodies)
        if (body.sign != null) body.sign!,
      for (final house in chart.houses)
        if (house.sign != null) house.sign!,
    };
    for (final sign in reportedSigns) {
      if (targetId == 'sign-${sign.name}') {
        return sign.displayName(l10n, mode: chart.mode);
      }
    }
    for (final sign in ZodiacSign.values.take(12)) {
      if (targetId == 'sign-${sign.name.toLowerCase()}') {
        return sign.displayName(l10n, mode: chart.mode);
      }
    }
    return null;
  }
}

typedef Astara3dSceneBuilder =
    Widget Function(
      BuildContext context, {
      required bool isActive,
      required bool isExploring,
      required Astara3dChart chart,
      required Astara3dTimeline timeline,
      required int positionMilliseconds,
      required String? selectedTargetId,
      required ValueChanged<String> onSelection,
      required ValueChanged<Object> onError,
    });

typedef Astara3dTransitLoader =
    Future<PlanetTransitResult> Function({
      required DateTime at,
      required String timezone,
      required AstrologyMode mode,
      required String languageCode,
    });

typedef _ChartIdentity = ({
  String id,
  DateTime? birthDate,
  String? gender,
  String? birthCity,
  String? birthTimezone,
  double? birthLatitude,
  double? birthLongitude,
  int? birthHour,
  int? birthMinute,
  bool birthTimeVerified,
  String? mode,
  String? language,
  String? accessMode,
  String? birthTimeKnowledge,
});

String _transitTimezoneFromUser(UserEntity? user) =>
    [user?.timezone, user?.birthTimezone]
        .whereType<String>()
        .map((value) => value.trim())
        .firstWhere((value) => value.isNotEmpty, orElse: () => '');

bool _isLanguageOnlyIdentityChange(
  _ChartIdentity? previous,
  _ChartIdentity? next,
) {
  if (previous == null || next == null || previous.language == next.language) {
    return false;
  }
  return previous.id == next.id &&
      previous.birthDate == next.birthDate &&
      previous.gender == next.gender &&
      previous.birthCity == next.birthCity &&
      previous.birthTimezone == next.birthTimezone &&
      previous.birthLatitude == next.birthLatitude &&
      previous.birthLongitude == next.birthLongitude &&
      previous.birthHour == next.birthHour &&
      previous.birthMinute == next.birthMinute &&
      previous.birthTimeVerified == next.birthTimeVerified &&
      previous.mode == next.mode &&
      previous.accessMode == next.accessMode &&
      previous.birthTimeKnowledge == next.birthTimeKnowledge;
}

_ChartIdentity? _chartIdentityFromUser(UserEntity? user) => user == null
    ? null
    : (
        id: user.id,
        birthDate: user.birthDate,
        gender: user.gender?.name,
        birthCity: user.birthCity,
        birthTimezone: user.birthTimezone,
        birthLatitude: user.birthLatitude,
        birthLongitude: user.birthLongitude,
        birthHour: user.birthHour,
        birthMinute: user.birthMinute,
        birthTimeVerified: user.hasVerifiedBirthTime,
        mode: user.astrologyMode.wireValue,
        language: user.language,
        accessMode: user.accessMode?.name,
        birthTimeKnowledge: user.birthTimeKnowledge?.name,
      );

String _chartIdentityVersion(_ChartIdentity identity, int sessionRevision) =>
    _sha256([
      'astara3d-identity-v1',
      sessionRevision,
      identity.id,
      identity.birthDate?.toIso8601String(),
      identity.gender,
      identity.birthCity,
      identity.birthTimezone,
      identity.birthLatitude,
      identity.birthLongitude,
      identity.birthHour,
      identity.birthMinute,
      identity.birthTimeVerified,
      identity.mode,
      identity.language,
      identity.accessMode,
      identity.birthTimeKnowledge,
    ]);

String _chartContentVersion(Astara3dChart chart) => _sha256([
  'astara3d-chart-v1',
  chart.mode.wireValue,
  chart.birthTimeVerified,
  chart.birthDate,
  chart.birthTime,
  chart.ascendantSign?.name,
  chart.ascendantDegree,
  [
    for (final body in chart.bodies)
      [
        body.id,
        body.sign?.name,
        body.degree,
        body.houseNumber,
        body.motion?.name,
        body.isCombust,
        body.status,
        body.statusCategory,
        body.lunarMansion,
        body.lunarMansionLord?.name,
        body.lunarMansionQuarter,
      ],
  ],
  [
    for (final house in chart.houses)
      [
        house.id,
        house.sign?.name,
        [for (final planet in house.planets) planet.name],
      ],
  ],
  [
    for (final aspect in chart.aspects)
      [
        aspect.id,
        aspect.sourcePlanet.name,
        aspect.targetHouseNumber,
        aspect.houseCount,
        aspect.strength,
      ],
  ],
  [for (final period in chart.lifePeriods) _lifePeriodVersion(period)],
]);

String _chartGeometryVersion(Astara3dChart chart) => _sha256([
  chart.mode.wireValue,
  chart.ascendantSign?.name,
  chart.ascendantDegree,
  [
    for (final body in chart.bodies)
      [body.id, body.sign?.name, body.degree, body.houseNumber],
  ],
  [
    for (final house in chart.houses)
      [
        house.id,
        house.number,
        house.sign?.name,
        [for (final planet in house.planets) planet.name],
      ],
  ],
  [
    for (final aspect in chart.aspects)
      [aspect.id, aspect.sourcePlanet.name, aspect.targetHouseNumber],
  ],
]);

Object _lifePeriodVersion(ChartLifePeriod period) {
  final meaning =
      period.meaning?.entries.toList() ?? <MapEntry<String, String>>[];
  meaning.sort((a, b) => a.key.compareTo(b.key));
  return [
    period.planet.name,
    period.start.toIso8601String(),
    period.end.toIso8601String(),
    [
      for (final entry in meaning) [entry.key, entry.value],
    ],
    [for (final child in period.children) _lifePeriodVersion(child)],
  ];
}

String _sha256(Object value) =>
    sha256.convert(utf8.encode(jsonEncode(value))).toString();
