import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'transit_detail_reading.dart';

/// Shows one centered topic with directional controls and swipe navigation.
class TransitDetailTopics extends StatefulWidget {
  const TransitDetailTopics({
    required this.event,
    required this.onAsk,
    required this.onAskAboutSelection,
    this.initialTopicId,
    super.key,
  });

  final TransitEvent event;
  final String? initialTopicId;
  final ValueChanged<String>? onAsk;
  final ValueChanged<String>? onAskAboutSelection;

  @override
  State<TransitDetailTopics> createState() => _TransitDetailTopicsState();
}

class _TransitDetailTopicsState extends State<TransitDetailTopics> {
  static const _topicPageViewportFraction = 0.9;
  static const _neighborOpacity = 0.32;
  // Keep the target at a usable logical-pixel minimum on narrow screens.
  static const _minimumTopicHitTarget = 48.0;

  late String _selectedTopicId;
  late final PageController _topicPageController;

  @override
  void initState() {
    super.initState();
    _selectedTopicId = _topicFor(
      widget.event.topics,
      widget.initialTopicId,
    ).topicId;
    _topicPageController = PageController(
      initialPage: _selectedTopicIndex,
      viewportFraction: _topicPageViewportFraction,
    );
  }

  @override
  void didUpdateWidget(covariant TransitDetailTopics oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.event.topics.any(
      (topic) => topic.topicId == _selectedTopicId,
    )) {
      _selectedTopicId = _topicFor(
        widget.event.topics,
        widget.initialTopicId,
      ).topicId;
    }
    if (oldWidget.event.topics != widget.event.topics) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_topicPageController.hasClients) return;
        _topicPageController.jumpToPage(_selectedTopicIndex);
      });
    }
  }

  TransitEventTopic _topicFor(List<TransitEventTopic> topics, String? topicId) {
    for (final topic in topics) {
      if (topic.topicId == topicId) return topic;
    }
    return topics.first;
  }

  int get _selectedTopicIndex => widget.event.topics.indexWhere(
    (topic) => topic.topicId == _selectedTopicId,
  );

  void _onPageChanged(int index) {
    final topic = widget.event.topics[index];
    if (_selectedTopicId == topic.topicId) return;
    setState(() => _selectedTopicId = topic.topicId);
  }

  void _showTopic(int index) {
    if (!_topicPageController.hasClients) {
      _onPageChanged(index);
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _topicPageController.jumpToPage(index);
    } else {
      _topicPageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  double _measureCarouselHeight(
    BuildContext context,
    double labelWidth,
    TextStyle labelStyle,
  ) {
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    var tallestLabel = 0.0;

    for (final topic in widget.event.topics) {
      final painter = TextPainter(
        text: TextSpan(text: topic.label, style: labelStyle),
        textDirection: textDirection,
        textScaler: textScaler,
        locale: locale,
      )..layout(maxWidth: labelWidth);
      if (painter.height > tallestLabel) tallestLabel = painter.height;
      painter.dispose();
    }

    return tallestLabel + 12.h;
  }

  @override
  void dispose() {
    _topicPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final topics = widget.event.topics;
    final selectedIndex = _selectedTopicIndex;
    final selectedTopic = topics[selectedIndex];
    final colors = context.appColors;
    final materialLocalizations = MaterialLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final previousIcon = isRtl
        ? Assets.images.lifeCycles.chevronRight
        : Assets.images.lifeCycles.chevronLeft;
    final nextIcon = isRtl
        ? Assets.images.lifeCycles.chevronLeft
        : Assets.images.lifeCycles.chevronRight;
    final labelStyle = context.textTheme.body.text4Intrinsic.semibold.copyWith(
      color: colors.text.base.white,
    );
    return TransitDetailReading(
      event: widget.event,
      topic: selectedTopic,
      contentPadding: EdgeInsets.symmetric(horizontal: 24.r),
      tabs: LayoutBuilder(
        builder: (context, constraints) {
          final carouselWidth = constraints.maxWidth;
          final pageViewportWidth = carouselWidth - 2 * _minimumTopicHitTarget;
          final cardWidth = pageViewportWidth * _topicPageViewportFraction;
          final labelHorizontalInset = 8.w;
          final cardHeight = _measureCarouselHeight(
            context,
            cardWidth - labelHorizontalInset * 2,
            labelStyle,
          );
          final hitTargetHeight = cardHeight < _minimumTopicHitTarget
              ? _minimumTopicHitTarget
              : cardHeight;
          Widget arrowSlot({
            required Key slotKey,
            required Key buttonKey,
            required String tooltip,
            required SvgGenImage icon,
            VoidCallback? onPressed,
          }) => SizedBox(
            key: slotKey,
            width: kMinInteractiveDimension,
            height: kMinInteractiveDimension,
            child: onPressed == null
                ? null
                : IconButton(
                    key: buttonKey,
                    tooltip: tooltip,
                    onPressed: onPressed,
                    icon: icon.svg(
                      width: 24.r,
                      height: 24.r,
                      colorFilter: ColorFilter.mode(
                        colors.icon.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
          );

          final previousButton = arrowSlot(
            slotKey: HomeKey.transitOrbitDetailTopicPreviousSlot,
            buttonKey: HomeKey.transitOrbitDetailTopicPreviousButton,
            tooltip: materialLocalizations.previousPageTooltip,
            icon: previousIcon,
            onPressed: selectedIndex > 0
                ? () => _showTopic(selectedIndex - 1)
                : null,
          );
          final nextButton = arrowSlot(
            slotKey: HomeKey.transitOrbitDetailTopicNextSlot,
            buttonKey: HomeKey.transitOrbitDetailTopicNextButton,
            tooltip: materialLocalizations.nextPageTooltip,
            icon: nextIcon,
            onPressed: selectedIndex < topics.length - 1
                ? () => _showTopic(selectedIndex + 1)
                : null,
          );
          return SizedBox(
            width: carouselWidth,
            height: hitTargetHeight,
            child: Row(
              children: [
                previousButton,
                Expanded(
                  child: PageView.builder(
                    key: HomeKey.transitOrbitDetailTopicTabs,
                    controller: _topicPageController,
                    itemCount: topics.length,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) {
                      final topic = topics[index];
                      return AnimatedBuilder(
                        animation: _topicPageController,
                        builder: (context, _) {
                          final page = _topicPageController.hasClients
                              ? _topicPageController.page ??
                                    selectedIndex.toDouble()
                              : selectedIndex.toDouble();
                          final proximity = (1 - (page - index).abs()).clamp(
                            0.0,
                            1.0,
                          );
                          final opacity =
                              _neighborOpacity +
                              (1 - _neighborOpacity) * proximity;
                          final isSelected = index == selectedIndex;
                          return Opacity(
                            opacity: opacity,
                            child: Center(
                              child: SizedBox(
                                width: cardWidth,
                                height: cardHeight,
                                child: Semantics(
                                  key: HomeKey.transitOrbitDetailTopicTab(
                                    topic.topicId,
                                  ),
                                  label: topic.label,
                                  selected: isSelected,
                                  container: true,
                                  child: ExcludeSemantics(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.xxs,
                                      ),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Positioned.fill(
                                            child: Assets
                                                .images
                                                .imageJournalButtonOrnateBg
                                                .image(
                                                  fit: BoxFit.fill,
                                                  color: Colors.black
                                                      .withValues(alpha: 0.35),
                                                  colorBlendMode:
                                                      BlendMode.srcATop,
                                                ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: labelHorizontalInset,
                                              vertical: 6.h,
                                            ),
                                            child: Center(
                                              child: Text(
                                                topic.label,
                                                key:
                                                    HomeKey.transitOrbitDetailTopicTabLabel(
                                                      topic.topicId,
                                                    ),
                                                style: labelStyle,
                                                textAlign: TextAlign.center,
                                                overflow: TextOverflow.clip,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                nextButton,
              ],
            ),
          );
        },
      ),
      onAsk: widget.onAsk,
      onAskAboutSelection: widget.onAskAboutSelection,
    );
  }
}
