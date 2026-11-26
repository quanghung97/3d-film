import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/display/transit_event_display.dart';
import 'package:astara/common/widgets/app_selection_toolbar.dart';
import 'package:astara/common/widgets/markdown/app_reading_markdown_style.dart';
import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme_assets.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';

import 'transit_detail_ask_section.dart';
import 'transit_detail_chart_connection.dart';
import 'transit_detail_house_themes.dart';
import 'transit_detail_selection_menu.dart';

/// The headline over the full reading. The reading is selectable like text
/// on a phone: a selection is highlighted in `bg-input-disable` and brings
/// up the [AppSelectionToolbar] in place of the platform menu.
class TransitDetailReading extends StatefulWidget {
  const TransitDetailReading({
    required this.event,
    required this.onAsk,
    required this.onAskAboutSelection,
    this.topic,
    this.tabs,
    this.contentPadding,
    super.key,
  });

  final TransitEvent event;
  final ValueChanged<String>? onAsk;
  final ValueChanged<String>? onAskAboutSelection;
  final TransitEventTopic? topic;
  final Widget? tabs;
  final EdgeInsetsGeometry? contentPadding;

  @override
  State<TransitDetailReading> createState() => _TransitDetailReadingState();
}

class _TransitDetailReadingState extends State<TransitDetailReading> {
  /// Ties the toolbar to the reading, so it scrolls along with the selection.
  final _readingLink = LayerLink();
  final _readingKey = GlobalKey();
  String _selection = '';

  void _askAboutSelection(SelectableRegionState region) {
    final selection = _selection.trim();
    region
      ..hideToolbar()
      ..clearSelection();
    if (selection.isNotEmpty) widget.onAskAboutSelection?.call(selection);
  }

  Widget _buildMenu(BuildContext context, SelectableRegionState region) {
    final reading = _readingKey.currentContext?.findRenderObject();
    if (reading is! RenderBox || !reading.attached) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final copy = region.contextMenuButtonItems
        .where((item) => item.type == ContextMenuButtonType.copy)
        .firstOrNull;
    return TransitDetailSelectionMenu(
      link: _readingLink,
      readingOrigin: reading.localToGlobal(Offset.zero),
      anchors: region.contextMenuAnchors,
      actions: [
        AppSelectionToolbarAction(
          label: l10n.homeTransitOrbitDetailAskPriest,
          actionKey: HomeKey.transitOrbitDetailSelectionAsk,
          onPressed: () => _askAboutSelection(region),
        ),
        if (copy?.onPressed case final onCopy?)
          AppSelectionToolbarAction(
            label: l10n.copy,
            actionKey: HomeKey.transitOrbitDetailSelectionCopy,
            onPressed: onCopy,
          ),
      ],
    );
  }

  static ThemeData _selectionTheme(ThemeData theme, Color handles) =>
      theme.copyWith(
        textSelectionTheme: theme.textSelectionTheme.copyWith(
          cursorColor: handles,
          selectionHandleColor: handles,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;
    final readingStyle = AppReadingMarkdownStyle.body(context);
    final markdownStyle = AppReadingMarkdownStyle.styleSheet(context);
    final event = widget.event;
    final topic = widget.topic;
    final description = topic?.narrative ?? event.description;
    final questions = topic == null
        ? event.chatQuestions
        : [topic.chatQuestion];
    final astroNote = event.astroNote?.trim();
    final hasAstroNote = astroNote != null && astroNote.isNotEmpty;
    final masterTitle = topic == null ? null : event.masterTitle?.trim();
    final headline = masterTitle != null && masterTitle.isNotEmpty
        ? masterTitle
        : event.headline(l10n, context.appThemeAssets.mode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: widget.contentPadding ?? EdgeInsets.zero,
          child: Hero(
            tag: TransitOrbitHero.title(event.id),
            transitionOnUserGestures: true,
            flightShuttleBuilder: TransitOrbitHero.morphShuttle,
            child: Text(
              headline,
              key: HomeKey.transitOrbitDetailTitle,
              textAlign: TextAlign.center,
              style: body.text2Intrinsic.copyWith(
                color: colors.text.base.white,
              ),
            ),
          ),
        ),
        if (widget.tabs case final tabs?) ...[SizedBox(height: 24.r), tabs],
        if (topic case final selectedTopic?) ...[
          SizedBox(height: 16.r),
          Padding(
            padding: widget.contentPadding ?? EdgeInsets.zero,
            child: Text(
              selectedTopic.title,
              key: HomeKey.transitOrbitDetailTopicTitle,
              style: body.text3Intrinsic.semibold.copyWith(
                color: colors.text.base.white,
              ),
            ),
          ),
          SizedBox(height: 12.r),
        ] else
          SizedBox(height: 24.r),
        Padding(
          padding: widget.contentPadding ?? EdgeInsets.zero,
          child: Theme(
            // The selection handles and cursor take the app's yellow
            // (the selected bottom-nav label's colour) rather than
            // the seeded scheme's primary. A nested Theme reuses the
            // ancestor CupertinoTheme, so iOS handles are set on
            // their own CupertinoTheme.
            data: _selectionTheme(Theme.of(context), colors.action.primary),
            child: CupertinoTheme(
              data: CupertinoTheme.of(
                context,
              ).copyWith(selectionHandleColor: colors.action.primary),
              child: DefaultSelectionStyle(
                selectionColor: colors.input.disabledBackground,
                cursorColor: colors.action.primary,
                child: SelectionArea(
                  onSelectionChanged: (content) =>
                      _selection = content?.plainText ?? '',
                  contextMenuBuilder: _buildMenu,
                  child: CompositedTransformTarget(
                    key: _readingKey,
                    link: _readingLink,
                    child: Hero(
                      tag: TransitOrbitHero.description(event.id),
                      transitionOnUserGestures: true,
                      flightShuttleBuilder: TransitOrbitHero.morphShuttle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (description != null)
                            AppMarkdown(
                              description,
                              rendererKey: topic == null
                                  ? HomeKey.transitOrbitDetailDescription
                                  : HomeKey.transitOrbitDetailTopicNarrative,
                              surface: AppMarkdownSurface.dark,
                              style: readingStyle,
                              styleSheet: markdownStyle,
                            ),
                          if (description != null) SizedBox(height: 24.r),
                          SelectionContainer.disabled(
                            child: TransitDetailAskSection(
                              questions: questions,
                              onAsk: widget.onAsk,
                            ),
                          ),
                          if (hasAstroNote) ...[
                            SizedBox(height: 24.r),
                            //* Astro Note Section: the personal reading's meaning.
                            Text(
                              l10n.homeTransitOrbitDetailAstroNoteTitle,
                              key: HomeKey.transitOrbitDetailAstroNoteTitle,
                              style: body.text4Intrinsic.semibold.copyWith(
                                color: colors.text.base.white,
                              ),
                            ),
                            SizedBox(height: 4.r),
                            AppMarkdown(
                              astroNote,
                              rendererKey: HomeKey.transitOrbitDetailAstroNote,
                              surface: AppMarkdownSurface.dark,
                              style: readingStyle,
                              styleSheet: markdownStyle,
                            ),
                          ],
                          if (event.why case final why?) ...[
                            SizedBox(height: 24.r),
                            //* Chart Connection Section: structured links from why.
                            TransitDetailChartConnection(why: why),
                            if (why.houseThemes.isNotEmpty) ...[
                              SizedBox(height: 24.r),
                              TransitDetailHouseThemes(
                                key: HomeKey.transitOrbitDetailChartHouseThemes,
                                themes: why.houseThemes,
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
