import 'dart:async';
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/display/transit_event_display.dart';
import 'package:astara/common/display/upcoming_transit_timing_display.dart';
import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_theme_assets.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_date_label.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_layout.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_link.dart';
import 'package:astara_markdown/astara_markdown.dart';
import 'transit_orbit_measured_word_window.dart';

/// One section's text on the orbit, drawn for its offset [offset] from the
/// focus (see [TransitOrbitLayout]).
///
/// Each slot has its own Figma layout — a compact date-and-title row above
/// (`Frame 1000004541`), the full reading with its links in focus
/// (`Frame 1000004540`), and a faded preview below (`Frame 1000004542`).
/// While turning, the date stays a single label that only fades, and the
/// focused content glides and shrinks onto the neighbouring layout's place
/// as the two cross-fade, so the text reads as one block changing slot.
class TransitOrbitSectionView extends StatefulWidget {
  const TransitOrbitSectionView({
    required this.section,
    required this.offset,
    required this.onFocus,
    this.isVisible = true,
    this.onViewDetail,
    this.onViewDetailTopic,
    this.onAsk,
    this.onAskTopic,
    super.key,
  });

  final TransitEvent section;

  /// This section's offset from the focus.
  final double offset;

  /// Whether Home is the selected tab in its retained PageView.
  final bool isVisible;

  /// Turns the orbit to this section when no detail action is supplied.
  final VoidCallback onFocus;
  final ValueChanged<TransitEvent>? onViewDetail;
  final void Function(TransitEvent, String?)? onViewDetailTopic;
  final ValueChanged<TransitEvent>? onAsk;
  final void Function(TransitEvent, String?)? onAskTopic;

  /// Where each layout puts its content relative to the date's top-left, in
  /// design pixels: under it when focused (`Frame 1000004535`) or next
  /// (`Frame 1000004536`), beside it when previous (`Title row`).
  static const _focusedContent = Offset(0, 56);
  static const _nextContent = Offset(0, 54);
  static const _previousContent = Offset(69, 0);

  /// The neighbour slots' 14px headline against the focused slot's 16px.
  static const _neighbourScale = 14 / 16;

  @override
  State<TransitOrbitSectionView> createState() =>
      _TransitOrbitSectionViewState();
}

enum _TopicCyclePhase {
  intro,
  hold,
  extraHold,
  dissolve,
  reducedHold,
  reducedExtraHold,
  static,
}

class _TransitOrbitSectionViewState extends State<TransitOrbitSectionView>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  static const _focusTolerance = 0.001;
  static const _topicIntroDuration = Duration(milliseconds: 2200);
  static const _titleIntroDuration = Duration(milliseconds: 600);
  static const _storyIntroDelay = Duration(milliseconds: 400);
  static const _storyIntroDuration = Duration(milliseconds: 1800);
  static const _titleSlideDuration = Duration(milliseconds: 800);
  static const _topicExitDuration = Duration(milliseconds: 450);
  static const _topicHoldDuration = Duration(milliseconds: 3850);
  static const _longStoryExtraHold = Duration(seconds: 1);
  static const _topicCycleDuration = Duration(milliseconds: 6500);
  static const _cycleTimerInterval = Duration(milliseconds: 50);

  late final AnimationController _introController =
      AnimationController(vsync: this, duration: _topicIntroDuration)
        ..addListener(_onCycleTick)
        ..addStatusListener(_onIntroStatusChanged);
  late final AnimationController _exitController =
      AnimationController(vsync: this, duration: _topicExitDuration)
        ..addListener(_onCycleTick)
        ..addStatusListener(_onExitStatusChanged);
  String? _selectedTopicId;
  _TopicCyclePhase _phase = _TopicCyclePhase.intro;
  Timer? _cycleTimer;
  Timer? _cycleAccountingTimer;
  Duration _cycleTimerRemaining = _topicHoldDuration;
  bool _appIsResumed = true;
  bool _routeIsCurrent = true;
  bool _reduceMotion = false;
  bool _didReadMotionPreference = false;
  bool _topicStoryOverflows = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    _appIsResumed =
        lifecycleState == null || lifecycleState == AppLifecycleState.resumed;
    _selectFirstTopic();
    _updateRotation();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeIsCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_didReadMotionPreference && _reduceMotion != reduceMotion) {
      _reduceMotion = reduceMotion;
      _resetTopicCycle();
    } else {
      _reduceMotion = reduceMotion;
      if (!_didReadMotionPreference && reduceMotion) _resetTopicCycle();
    }
    _didReadMotionPreference = true;
    _updateRotation();
  }

  @override
  void didUpdateWidget(covariant TransitOrbitSectionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.section.topics.any(
      (topic) => topic.topicId == _selectedTopicId,
    )) {
      _selectFirstTopic();
    } else if (oldWidget.section.topics != widget.section.topics) {
      _resetTopicCycle();
    }
    _updateRotation();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appIsResumed = state == AppLifecycleState.resumed;
    _updateRotation();
  }

  void _selectFirstTopic() {
    final topics = widget.section.topics;
    _selectedTopicId = topics.isEmpty ? null : topics.first.topicId;
    _resetTopicCycle();
  }

  void _resetTopicCycle() {
    _cycleTimer?.cancel();
    _cycleTimer = null;
    _cycleAccountingTimer?.cancel();
    _cycleAccountingTimer = null;
    _introController
      ..stop()
      ..value = 0;
    _exitController
      ..stop()
      ..value = 0;
    _phase = switch (widget.section.topics.length) {
      0 => _TopicCyclePhase.static,
      1 when _reduceMotion => _TopicCyclePhase.static,
      1 => _TopicCyclePhase.intro,
      _ when _reduceMotion => _TopicCyclePhase.reducedHold,
      _ => _TopicCyclePhase.intro,
    };
    _cycleTimerRemaining = _phase == _TopicCyclePhase.reducedHold
        ? _topicCycleDuration
        : _topicHoldDuration;
  }

  TransitEventTopic? get _selectedTopic {
    final topics = widget.section.topics;
    if (topics.isEmpty) return null;
    final index = topics.indexWhere(
      (topic) => topic.topicId == _selectedTopicId,
    );
    return topics[index < 0 ? 0 : index];
  }

  void _updateRotation() {
    final shouldRun =
        widget.section.topics.isNotEmpty &&
        widget.offset.abs() < _focusTolerance &&
        widget.isVisible &&
        _appIsResumed &&
        _routeIsCurrent;
    if (!shouldRun) {
      _pauseCycle();
      return;
    }
    _resumeCycle();
  }

  void _pauseCycle() {
    switch (_phase) {
      case _TopicCyclePhase.intro:
        _introController.stop();
        break;
      case _TopicCyclePhase.hold:
      case _TopicCyclePhase.extraHold:
      case _TopicCyclePhase.reducedHold:
      case _TopicCyclePhase.reducedExtraHold:
        _cycleTimer?.cancel();
        _cycleTimer = null;
        _cycleAccountingTimer?.cancel();
        _cycleAccountingTimer = null;
        break;
      case _TopicCyclePhase.dissolve:
        _exitController.stop();
        break;
      case _TopicCyclePhase.static:
        break;
    }
  }

  void _resumeCycle() {
    switch (_phase) {
      case _TopicCyclePhase.intro:
        if (!_introController.isAnimating) _introController.forward();
        break;
      case _TopicCyclePhase.hold:
      case _TopicCyclePhase.extraHold:
      case _TopicCyclePhase.reducedHold:
      case _TopicCyclePhase.reducedExtraHold:
        if (_cycleTimer == null) _startCycleTimer(_cycleTimerRemaining);
        break;
      case _TopicCyclePhase.dissolve:
        if (!_exitController.isAnimating) _exitController.forward();
        break;
      case _TopicCyclePhase.static:
        break;
    }
  }

  void _startCycleTimer(Duration duration) {
    _cycleTimerRemaining = duration;
    if (duration <= Duration.zero) {
      _cycleTimer = Timer(Duration.zero, _onCycleTimer);
      return;
    }
    _cycleAccountingTimer = Timer.periodic(
      _cycleTimerInterval,
      _onCycleTimerTick,
    );
    _cycleTimer = Timer(duration, _onCycleTimer);
  }

  void _onCycleTimerTick(Timer timer) {
    _cycleTimerRemaining -= _cycleTimerInterval;
    if (_cycleTimerRemaining.isNegative) {
      _cycleTimerRemaining = Duration.zero;
      timer.cancel();
      _cycleAccountingTimer = null;
    }
  }

  void _onCycleTimer() {
    _cycleTimer = null;
    _cycleAccountingTimer?.cancel();
    _cycleAccountingTimer = null;
    _cycleTimerRemaining = Duration.zero;
    if (!_canRunCycle) return;
    if (_phase == _TopicCyclePhase.reducedHold) {
      if (_topicStoryOverflows) {
        setState(() => _phase = _TopicCyclePhase.reducedExtraHold);
        _startCycleTimer(_longStoryExtraHold);
      } else {
        _advanceTopic();
      }
    } else if (_phase == _TopicCyclePhase.reducedExtraHold) {
      _advanceTopic();
    } else if (_phase == _TopicCyclePhase.hold) {
      if (_topicStoryOverflows) {
        setState(() => _phase = _TopicCyclePhase.extraHold);
        _startCycleTimer(_longStoryExtraHold);
      } else {
        _beginDissolve();
      }
    } else if (_phase == _TopicCyclePhase.extraHold) {
      _beginDissolve();
    }
  }

  void _beginDissolve() {
    setState(() => _phase = _TopicCyclePhase.dissolve);
    if (_canRunCycle) _exitController.forward(from: 0);
  }

  void _onIntroStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_canRunCycle) return;
    if (widget.section.topics.length == 1) {
      setState(() => _phase = _TopicCyclePhase.static);
      return;
    }
    setState(() => _phase = _TopicCyclePhase.hold);
    _startCycleTimer(_topicHoldDuration);
  }

  void _onExitStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && _canRunCycle) {
      _advanceTopic();
    }
  }

  bool get _canRunCycle =>
      widget.section.topics.isNotEmpty &&
      widget.offset.abs() < _focusTolerance &&
      widget.isVisible &&
      _appIsResumed &&
      _routeIsCurrent;

  void _advanceTopic() {
    final topics = widget.section.topics;
    if (topics.length < 2) return;
    final currentIndex = topics.indexWhere(
      (topic) => topic.topicId == _selectedTopicId,
    );
    final nextIndex =
        ((currentIndex < 0 ? 0 : currentIndex) + 1) % topics.length;
    setState(() {
      _selectedTopicId = topics[nextIndex].topicId;
      _resetTopicCycle();
    });
    _updateRotation();
  }

  double get _titleIntroProgress {
    if (_reduceMotion) return 1;
    final elapsed = _introController.value * _topicIntroDuration.inMicroseconds;
    return (elapsed / _titleIntroDuration.inMicroseconds).clamp(0.0, 1.0);
  }

  double get _storyIntroProgress {
    if (_reduceMotion) return 1;
    final elapsed = _introController.value * _topicIntroDuration.inMicroseconds;
    return ((elapsed - _storyIntroDelay.inMicroseconds) /
            _storyIntroDuration.inMicroseconds)
        .clamp(0.0, 1.0);
  }

  double get _titleWindowProgress {
    if (_reduceMotion) return 1;
    final elapsed = _introController.value * _topicIntroDuration.inMicroseconds;
    return ((elapsed - _titleIntroDuration.inMicroseconds) /
            _titleSlideDuration.inMicroseconds)
        .clamp(0.0, 1.0);
  }

  void _onTopicStoryWindowOverflowChanged(bool overflows) {
    if (!mounted || _topicStoryOverflows == overflows) return;
    setState(() => _topicStoryOverflows = overflows);
    if (!overflows &&
        (_phase == _TopicCyclePhase.extraHold ||
            _phase == _TopicCyclePhase.reducedExtraHold)) {
      _cycleTimer?.cancel();
      _cycleTimer = null;
      _cycleAccountingTimer?.cancel();
      _cycleAccountingTimer = null;
      _cycleTimerRemaining = Duration.zero;
      if (_canRunCycle) _onCycleTimer();
    }
  }

  double get _dissolveProgress =>
      _reduceMotion || _phase != _TopicCyclePhase.dissolve
      ? 0
      : _exitController.value;

  void _onCycleTick() {
    if (mounted) setState(() {});
  }

  void _openDetail() {
    final callback = widget.onViewDetailTopic;
    if (callback != null) {
      callback(widget.section, _selectedTopic?.topicId);
    } else {
      widget.onViewDetail?.call(widget.section);
    }
  }

  void _ask() {
    final callback = widget.onAskTopic;
    if (callback != null) {
      callback(widget.section, _selectedTopic?.topicId);
    } else {
      widget.onAsk?.call(widget.section);
    }
  }

  @override
  void dispose() {
    _cycleTimer?.cancel();
    _cycleAccountingTimer?.cancel();
    _introController.dispose();
    _exitController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Register for ScreenUtil metric changes; the app disables autoRebuild.
    ScreenUtilPlus.of(context);
    final section = widget.section;
    final offset = widget.offset;
    final selectedTopic = _selectedTopic;
    final travel = offset.abs().clamp(0.0, 1.0);
    final isPrevious = offset < 0;
    final neighbourContent = isPrevious
        ? TransitOrbitSectionView._previousContent
        : TransitOrbitSectionView._nextContent;
    // Mid-turn both layouts draw their content at one shared point, width
    // and type size (16px × focusScale equals 14px × neighbourScale), so
    // their text wraps alike and the cross-fade reads as a single block.
    // Across first, then up: on its way beside the date the content curves
    // round it instead of cutting across it.
    final contentAt = Offset(
      lerpDouble(
        TransitOrbitSectionView._focusedContent.dx,
        neighbourContent.dx,
        Curves.easeOutCubic.transform(travel),
      )!,
      lerpDouble(
        TransitOrbitSectionView._focusedContent.dy,
        neighbourContent.dy,
        Curves.easeInCubic.transform(travel),
      )!,
    );
    final contentWidth = lerpDouble(
      TransitOrbitLayout.focusContentWidth,
      isPrevious
          ? TransitOrbitLayout.previousTitleWidth
          : TransitOrbitLayout.nextContentWidth,
      travel,
    )!;
    final focusScale = lerpDouble(
      1,
      TransitOrbitSectionView._neighbourScale,
      travel,
    )!;
    final neighbourScale = lerpDouble(
      1 / TransitOrbitSectionView._neighbourScale,
      1,
      travel,
    )!;
    final focusWeight = TransitOrbitLayout.focusWeight(offset);
    final neighbourWeight = TransitOrbitLayout.neighbourWeight(offset);
    // Keys go on the dominant layout only, so each stays unique mid-turn.
    final focusDominant = focusWeight >= neighbourWeight;
    final isFocused = offset.round() == 0;
    final titleIntroProgress = isFocused ? _titleIntroProgress : 1.0;
    final storyIntroProgress = isFocused ? _storyIntroProgress : 1.0;
    final dissolveProgress = isFocused ? _dissolveProgress : 0.0;
    final scale = 1.r;
    final hasDetailAction =
        widget.onViewDetail != null || widget.onViewDetailTopic != null;

    return GestureDetector(
      key: HomeKey.transitOrbitSection(section.id),
      behavior: HitTestBehavior.opaque,
      onTap: hasDetailAction
          ? _openDetail
          : (isFocused ? null : widget.onFocus),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Opacity(
            opacity: TransitOrbitLayout.markerOpacity(offset),
            child: SizedBox(
              width: double.infinity,
              child: Row(
                crossAxisAlignment:
                    section.timing == UpcomingTransitTiming.ongoing
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Hero(
                        key: HomeKey.transitOrbitSectionDateHero(section.id),
                        tag: TransitOrbitHero.date(section.id),
                        transitionOnUserGestures: true,
                        flightShuttleBuilder: TransitOrbitHero.morphShuttle,
                        child: TransitOrbitDateLabel(
                          event: section,
                          monthKey: HomeKey.transitOrbitSectionMonth(
                            section.id,
                          ),
                          daysKey: HomeKey.transitOrbitSectionDays(section.id),
                          showTodayForOngoing: true,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      heightFactor: 1,
                      child: Opacity(
                        opacity: isPrevious && !focusDominant ? 0.5 : 1,
                        child: _TimingBadge(
                          section: section,
                          keyed: true,
                          heroCountdown: !isPrevious || focusDominant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (focusWeight > 0)
            Opacity(
              opacity: focusWeight,
              child: _FocusedLayout(
                section: section,
                topicTitle: selectedTopic?.title,
                titleIntroProgress: titleIntroProgress,
                titleWindowProgress: isFocused ? _titleWindowProgress : 1,
                storyIntroProgress: storyIntroProgress,
                dissolveProgress: dissolveProgress,
                reduceMotion: _reduceMotion,
                onStoryWindowOverflowChanged: focusDominant
                    ? _onTopicStoryWindowOverflowChanged
                    : null,
                keyed: focusDominant,
                morph: _Morph(
                  shift:
                      (contentAt - TransitOrbitSectionView._focusedContent) *
                      scale,
                  scale: focusScale,
                  width: contentWidth / focusScale * scale,
                ),
                // The links belong to the focus alone; they leave first and
                // arrive last.
                linksOpacity: (1 - travel / 0.35).clamp(0.0, 1.0),
                onViewDetail: hasDetailAction ? _openDetail : null,
                onAsk: widget.onAskTopic != null || widget.onAsk != null
                    ? _ask
                    : null,
              ),
            ),
          if (neighbourWeight > 0)
            Opacity(
              opacity: neighbourWeight,
              child: _NeighbourLayout(
                section: section,
                topicTitle: selectedTopic?.title,
                keyed: !focusDominant,
                isPrevious: isPrevious,
                morph: _Morph(
                  shift: (contentAt - neighbourContent) * scale,
                  scale: neighbourScale,
                  width: contentWidth / neighbourScale * scale,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// How a layout's content is moved, scaled and sized while the orbit turns;
/// at rest it is the layout's own Figma placement and width.
@immutable
final class _Morph {
  const _Morph({required this.shift, required this.scale, required this.width});

  final Offset shift;
  final double scale;

  /// Layout width of the content before [scale].
  final double width;

  Widget apply(Widget child) => Transform.translate(
    offset: shift,
    child: Transform.scale(
      scale: scale,
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: child),
    ),
  );
}

/// Holds the date's place in a layout without drawing it: the visible date
/// is the single label every layout shares.
class _DateSpace extends StatelessWidget {
  const _DateSpace({required this.section});

  final TransitEvent section;

  @override
  Widget build(BuildContext context) => Visibility(
    visible: false,
    maintainState: true,
    maintainAnimation: true,
    maintainSize: true,
    child: TransitOrbitDateLabel(event: section, showTodayForOngoing: true),
  );
}

/// The focused section: headline, reading and its two links, under the date.
class _FocusedLayout extends StatelessWidget {
  const _FocusedLayout({
    required this.section,
    required this.topicTitle,
    required this.titleIntroProgress,
    required this.titleWindowProgress,
    required this.storyIntroProgress,
    required this.dissolveProgress,
    required this.reduceMotion,
    required this.onStoryWindowOverflowChanged,
    required this.keyed,
    required this.morph,
    required this.linksOpacity,
    required this.onViewDetail,
    required this.onAsk,
  });

  final TransitEvent section;
  final String? topicTitle;
  final double titleIntroProgress;
  final double titleWindowProgress;
  final double storyIntroProgress;
  final double dissolveProgress;
  final bool reduceMotion;
  final ValueChanged<bool>? onStoryWindowOverflowChanged;
  final bool keyed;
  final _Morph morph;
  final double linksOpacity;
  final VoidCallback? onViewDetail;
  final VoidCallback? onAsk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final textColors = context.appColors.text.base;
    final description = topicTitle ?? section.description;
    final descriptionStyle = body.text4Normal140.copyWith(
      color: textColors.whiteSecondary,
    );
    final titleStyle = body.text3Normal140.semibold.copyWith(
      color: textColors.white,
    );
    final onViewDetail = this.onViewDetail;
    final onAsk = this.onAsk;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _DateSpace(section: section),
        SizedBox(height: 8.r),
        morph.apply(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopicTitleStoryExit(
                progress: topicTitle == null ? 0 : dissolveProgress,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _OrbitTitle(
                      section: section,
                      keyed: keyed,
                      style: titleStyle,
                      introProgress: topicTitle == null
                          ? 1
                          : titleIntroProgress,
                      windowProgress: titleWindowProgress,
                      reduceMotion: reduceMotion,
                    ),
                    SizedBox(
                      key: keyed
                          ? HomeKey.transitOrbitSectionTitleStoryGap(section.id)
                          : null,
                      height: 8.r,
                    ),
                    if (description != null) ...[
                      _OrbitHero(
                        tag: TransitOrbitHero.description(section.id),
                        enabled: keyed,
                        child: topicTitle == null
                            ? AppMarkdown(
                                description,
                                rendererKey: keyed
                                    ? HomeKey.transitOrbitSectionDescription(
                                        section.id,
                                      )
                                    : null,
                                surface: AppMarkdownSurface.dark,
                                style: descriptionStyle,
                                styleSheet: _orbitDescriptionStyleSheet(
                                  context,
                                  descriptionStyle,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              )
                            : _TopicStoryPreview(
                                sectionId: section.id,
                                fullText: topicTitle!,
                                progress: storyIntroProgress,
                                keyed: keyed,
                                surface: AppMarkdownSurface.dark,
                                style: descriptionStyle,
                                styleSheet: _orbitDescriptionStyleSheet(
                                  context,
                                  descriptionStyle,
                                ),
                                reduceMotion: reduceMotion,
                                onWindowOverflowChanged:
                                    onStoryWindowOverflowChanged,
                              ),
                      ),
                      SizedBox(height: 8.r),
                    ],
                  ],
                ),
              ),
              // Spans the column (auto-layout FILL) so the links right-align
              // against it rather than against each other.
              Opacity(
                opacity: linksOpacity,
                child: Container(
                  width: double.infinity,
                  // Let accessible text use the full existing column before
                  // wrapping; the next orbit slot must remain unobscured.
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.textScalerOf(context).scale(14) > 14
                        ? 0
                        : 24.r,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TransitOrbitLink(
                        label: l10n.homeTransitOrbitViewDetail,
                        labelKey: keyed
                            ? HomeKey.transitOrbitViewDetail(section.id)
                            : null,
                        onTap: onViewDetail,
                      ),
                      SizedBox(height: 4.r),
                      TransitOrbitLink(
                        label: l10n.homeTransitOrbitAsk,
                        labelKey: keyed
                            ? HomeKey.transitOrbitAsk(section.id)
                            : null,
                        onTap: onAsk,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A section waiting beside the focus: above it as a compact half-opacity
/// row of date and two-line headline, or below it as the date over a faded
/// headline and reading.
class _NeighbourLayout extends StatelessWidget {
  const _NeighbourLayout({
    required this.section,
    required this.topicTitle,
    required this.keyed,
    required this.isPrevious,
    required this.morph,
  });

  final TransitEvent section;
  final String? topicTitle;
  final bool keyed;
  final bool isPrevious;
  final _Morph morph;

  /// The previous slot's title starts 69px after the date (`Mar 01-10` is
  /// 51px wide, then an 18px gap) and moves right only if a longer
  /// localized date needs the room.
  static const _previousDateWidth = 51.0;
  static const _previousGap = 18.0;

  @override
  Widget build(BuildContext context) {
    final body = context.textTheme.body;
    final textColors = context.appColors.text.base;
    final description = topicTitle ?? section.description;
    final descriptionStyle = body.text5Normal140.copyWith(
      color: textColors.whiteSecondary,
    );
    final title = _OrbitTitle(
      section: section,
      keyed: keyed,
      style: body.text4Normal140.semibold.copyWith(color: textColors.white),
    );

    if (isPrevious) {
      return LayoutBuilder(
        builder: (context, constraints) => SizedBox(
          width: section.timing == UpcomingTransitTiming.unknown
              ? constraints.maxWidth
              : constraints.maxWidth / 2,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: _previousDateWidth.r),
                child: _DateSpace(section: section),
              ),
              SizedBox(width: _previousGap.r),
              Flexible(child: morph.apply(Opacity(opacity: 0.5, child: title))),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _DateSpace(section: section),
        SizedBox(height: 6.r),
        morph.apply(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Opacity(opacity: 0.3, child: title),
              if (description != null) ...[
                SizedBox(height: 8.r),
                Opacity(
                  opacity: 0.3,
                  child: _OrbitHero(
                    tag: TransitOrbitHero.description(section.id),
                    enabled: keyed,
                    child: topicTitle == null
                        ? AppMarkdown(
                            description,
                            rendererKey: keyed
                                ? HomeKey.transitOrbitSectionDescription(
                                    section.id,
                                  )
                                : null,
                            surface: AppMarkdownSurface.dark,
                            style: descriptionStyle,
                            styleSheet: _orbitDescriptionStyleSheet(
                              context,
                              descriptionStyle,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          )
                        : _TopicStoryPreview(
                            sectionId: section.id,
                            fullText: topicTitle!,
                            progress: 1,
                            keyed: keyed,
                            surface: AppMarkdownSurface.dark,
                            style: descriptionStyle,
                            styleSheet: _orbitDescriptionStyleSheet(
                              context,
                              descriptionStyle,
                            ),
                          ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

AstaraMarkdownStyleSheet _orbitDescriptionStyleSheet(
  BuildContext context,
  TextStyle body,
) {
  final colors = context.appColors;
  return AstaraMarkdownStyleSheet(
    blockSpacing: 0,
    strongStyle: body.bold,
    emphasisStyle: body.italic,
    heading: HeadingStyle(textStyle: body.semibold, showDivider: false),
    blockQuote: BlockQuoteStyle(
      barWidth: 0,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.zero,
      textStyle: body,
    ),
    list: ListStyle(
      bulletColor: body.color,
      markerTextStyle: body,
      indent: AppSpacing.lg,
      gapAfterMarker: AppSpacing.sm,
    ),
    table: TableStyle(
      borderColor: colors.border.secondary,
      headerBackground: colors.surface.assistantBubble,
      headerTextStyle: body.semibold,
    ),
    inlineCode: InlineCodeStyle(
      color: body.color,
      backgroundColor: colors.surface.assistantBubble,
      borderColor: colors.border.secondary,
    ),
    link: LinkStyle(
      color: colors.text.base.white,
      decoration: TextDecoration.underline,
    ),
  );
}

class _OrbitTitle extends StatelessWidget {
  const _OrbitTitle({
    required this.section,
    required this.keyed,
    required this.style,
    this.introProgress = 1,
    this.windowProgress = 0,
    this.reduceMotion = false,
  });

  final TransitEvent section;
  final bool keyed;
  final TextStyle style;
  final double introProgress;
  final double windowProgress;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final masterTitle = section.masterTitle?.trim();
    final text = masterTitle != null && masterTitle.isNotEmpty
        ? masterTitle
        : section.headline(l10n, context.appThemeAssets.mode);
    final progress = Curves.easeOutCubic.transform(
      introProgress.clamp(0.0, 1.0),
    );
    final startLetterSpacing = 0.8.sp;
    final targetLetterSpacing = style.letterSpacing ?? 0;
    final displayStyle = style.copyWith(
      letterSpacing: lerpDouble(
        startLetterSpacing,
        targetLetterSpacing,
        progress,
      ),
    );
    final hasMarkdown = _containsMarkdownSyntax(text);
    final previewStyleSheet = _orbitDescriptionStyleSheet(context, style);
    final titlePreview = TransitOrbitMeasuredWordWindow(
      key: ValueKey<String>('${section.id}.masterTitle'),
      text: text,
      style: displayStyle,
      measureStyle: style.copyWith(letterSpacing: targetLetterSpacing),
      maxLines: 2,
      progress: windowProgress,
      mode: TransitOrbitWordWindowMode.title,
      reduceMotion: reduceMotion,
      markdown: hasMarkdown,
      styleSheet: previewStyleSheet,
      viewportKey: keyed
          ? HomeKey.transitOrbitSectionTitleViewport(section.id)
          : null,
      textKey: keyed ? HomeKey.transitOrbitSectionTitle(section.id) : null,
    );
    return _OrbitHero(
      tag: TransitOrbitHero.title(section.id),
      enabled: keyed,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: 4.r * (1 - progress),
          sigmaY: 4.r * (1 - progress),
        ),
        child: Opacity(
          opacity: progress,
          alwaysIncludeSemantics: true,
          child: titlePreview,
        ),
      ),
    );
  }
}

class _TopicTitleStoryExit extends StatelessWidget {
  const _TopicTitleStoryExit({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dissolveProgress = progress.clamp(0.0, 1.0);
    final blur = 4.r * dissolveProgress;
    return Transform.translate(
      offset: Offset(0, -6.h * dissolveProgress),
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Opacity(opacity: 1 - dissolveProgress, child: child),
      ),
    );
  }
}

/// Streams a topic title by word while reserving its full Markdown height.
class _TopicStoryPreview extends StatelessWidget {
  const _TopicStoryPreview({
    required this.sectionId,
    required this.fullText,
    required this.progress,
    required this.keyed,
    required this.surface,
    required this.style,
    required this.styleSheet,
    this.reduceMotion = false,
    this.onWindowOverflowChanged,
  });

  final String sectionId;
  final String fullText;
  final double progress;
  final bool keyed;
  final AppMarkdownSurface surface;
  final TextStyle style;
  final AstaraMarkdownStyleSheet styleSheet;
  final bool reduceMotion;
  final ValueChanged<bool>? onWindowOverflowChanged;

  Widget _markdown(String text, {Key? rendererKey}) => AppMarkdown(
    text,
    rendererKey: rendererKey,
    surface: surface,
    style: style,
    styleSheet: styleSheet,
    maxLines: 3,
    overflow: TextOverflow.ellipsis,
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topLeft,
      children: [
        IgnorePointer(
          child: ExcludeSemantics(
            child: Opacity(
              opacity: 0,
              child: _markdown(
                fullText,
                rendererKey: keyed
                    ? HomeKey.transitOrbitSectionDescription(sectionId)
                    : null,
              ),
            ),
          ),
        ),
        TransitOrbitMeasuredWordWindow(
          key: ValueKey<String>('$sectionId.topicTitle'),
          text: fullText,
          style: style,
          maxLines: 3,
          progress: progress,
          mode: TransitOrbitWordWindowMode.stream,
          reduceMotion: reduceMotion,
          markdown: true,
          styleSheet: styleSheet,
          viewportKey: keyed
              ? HomeKey.transitOrbitSectionTopicStoryViewport(sectionId)
              : null,
          textKey: keyed
              ? HomeKey.transitOrbitSectionTopicStoryText(sectionId)
              : null,
          semanticsKey: keyed
              ? HomeKey.transitOrbitSectionTopicStory(sectionId)
              : null,
          onOverflowChanged: onWindowOverflowChanged,
        ),
      ],
    );
  }
}

bool _containsMarkdownSyntax(String text) =>
    RegExp(r'[*_`#\[\]|$>]|(^|\n)\s*[-+]\s|(^|\n)\s*\d+\.\s').hasMatch(text);

class _TimingBadge extends StatelessWidget {
  const _TimingBadge({
    required this.section,
    required this.keyed,
    this.heroCountdown = false,
  });

  final TransitEvent section;
  final bool keyed;
  final bool heroCountdown;

  @override
  Widget build(BuildContext context) {
    final label = section.timing.displayName(AppLocalizations.of(context)!);
    if (label == null) return const SizedBox.shrink();
    final colors = context.appColors;
    final weight = switch (section.timing) {
      UpcomingTransitTiming.justHappened => 0.5,
      UpcomingTransitTiming.ongoing => 1.0,
      UpcomingTransitTiming.future => 0.75,
      UpcomingTransitTiming.unknown => 0.5,
    };

    final badge = Container(
      key: keyed
          ? HomeKey.transitOrbitSectionTimingBackground(section.id)
          : null,
      height: 28.r,
      padding: EdgeInsets.symmetric(horizontal: 10.r),
      decoration: BoxDecoration(
        color: colors.text.base.white.withValues(alpha: 0.1 * weight),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          label,
          key: keyed ? HomeKey.transitOrbitSectionTiming(section.id) : null,
          maxLines: 1,
          softWrap: false,
          style: context.textTheme.body.text5Intrinsic128.copyWith(
            color: colors.text.base.whiteSecondary,
          ),
        ),
      ),
    );

    return heroCountdown
        ? Hero(
            key: keyed
                ? HomeKey.transitOrbitSectionCountdownHero(section.id)
                : null,
            tag: TransitOrbitHero.countdown(section.id),
            transitionOnUserGestures: true,
            flightShuttleBuilder: TransitOrbitHero.morphShuttle,
            child: badge,
          )
        : badge;
  }
}

/// A headline or reading as a shared element with the transit detail. Only
/// the dominant of the two cross-fading layouts carries it, so each tag
/// stays unique mid-turn.
class _OrbitHero extends StatelessWidget {
  const _OrbitHero({
    required this.tag,
    required this.enabled,
    required this.child,
  });

  final Object tag;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) => enabled
      ? Hero(
          tag: tag,
          transitionOnUserGestures: true,
          flightShuttleBuilder: TransitOrbitHero.morphShuttle,
          child: child,
        )
      : child;
}
