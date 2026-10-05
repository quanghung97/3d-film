import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/display/transit_event_display.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/common/widgets/app_selection_toolbar.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_chart_connection.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_date_label.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// One transit's full reading (Figma `2174:28058`), opened from the orbit's
/// "View detail" link.
///
/// Opens over Home with a cross-fade while its planet, date and headline fly
/// from the orbit into place (see [TransitOrbitHero]). The reading can be
/// selected, offering to ask The Priest about the passage or to copy it.
class TransitOrbitDetailScreen extends StatelessWidget {
  const TransitOrbitDetailScreen({
    required this.event,
    this.onAsk,
    this.onAskAboutSelection,
    this.clock,
    super.key,
  });

  final TransitEvent event;

  /// Runs on "Ask about this transit"; null disables the button.
  final VoidCallback? onAsk;

  /// Runs with the selected passage on the selection toolbar's "Ask the
  /// Priest".
  final ValueChanged<String>? onAskAboutSelection;

  /// Reads the current time for the countdown; defaults to [DateTime.now].
  final DateTime Function()? clock;

  /// A route that fades the detail in over the orbit, timed so the shared
  /// elements land as it finishes.
  static Route<void> route(
    TransitEvent event, {
    VoidCallback? onAsk,
    ValueChanged<String>? onAskAboutSelection,
  }) => PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 500),
    reverseTransitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (_, _, _) => TransitOrbitDetailScreen(
      event: event,
      onAsk: onAsk,
      onAskAboutSelection: onAskAboutSelection,
    ),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Light status bar over the night sky, as Figma draws it.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        key: HomeKey.transitOrbitDetail,
        // The frame's own fill (unbound in Figma), seen only past the sky.
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            const Positioned.fill(child: _DetailSky()),
            _DetailPlanet(event: event),
            SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //* Top Bar Section: back to the orbit, and the reading's
                  //* "Period" tag.
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.r,
                      vertical: 16.r,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const AppBackButton(
                          key: HomeKey.transitOrbitDetailBack,
                        ),
                        _PeriodTag(label: l10n.homeTransitOrbitDetailPeriod),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24.r, 48.r, 24.r, 32.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //* Date Section: when the transit happens, and a
                          //* countdown to it.
                          _DateChip(event: event),
                          SizedBox(height: 12.r),
                          _Countdown(
                            occursAt: event.occursAt,
                            clock: clock ?? DateTime.now,
                          ),
                          SizedBox(height: 12.r),
                          //* Reading Section: the headline over the full
                          //* reading, selectable and scrolling when long.
                          Expanded(
                            child: _SelectableReading(
                              event: event,
                              onAskAboutSelection: onAskAboutSelection,
                            ),
                          ),
                          SizedBox(height: 12.r),
                          //* Ask Section: start a conversation about this
                          //* transit.
                          AppButton(
                            buttonKey: HomeKey.transitOrbitDetailAsk,
                            label: l10n.homeTransitOrbitAsk,
                            variant: AppButtonVariant.secondary,
                            onPressed: onAsk,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The night sky behind the reading (`2174:28059`), positioned below the
/// planet and scaled to cover the detail frame's proportions.
class _DetailSky extends StatelessWidget {
  const _DetailSky();

  static const _frame = Size(390, 1251);
  static const _sky = Rect.fromLTWH(-124, 163, 638, 1104);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.max(
          constraints.maxWidth / _frame.width,
          constraints.maxHeight / _frame.height,
        );
        final width = _sky.width * scale;
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: (constraints.maxWidth - width) / 2,
              top: _sky.top * scale,
              width: width,
              height: _sky.height * scale,
              child: Assets.images.transitOrbit.backgroundMoon.image(
                fit: BoxFit.fill,
              ),
            ),
            // `star` (unbound in Figma): a faint 4px point of light.
            Positioned(
              left: 320 * scale,
              top: 220 * scale,
              width: 4 * scale,
              height: 4 * scale,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The transit's planet, cut off by the top-right corner (`Mars`).
///
/// Drawn from the orbit artwork at its orbit size so it flies in from the
/// orbit unchanged: Figma's Mars disc matches the orbit art one to one, with
/// the orbit's center [_center] from the frame's top-left, and the frame's
/// 44px status bar swapped for the device's. Every planet keeps its own art
/// bounds around that center.
class _DetailPlanet extends StatelessWidget {
  const _DetailPlanet({required this.event});

  final TransitEvent event;

  static const _center = Offset(297.5, 43.8);
  static const _designStatusBar = 44.0;

  @override
  Widget build(BuildContext context) {
    final art = event.planet.orbitArt;
    if (art == null) return const SizedBox.shrink();
    final scale = 1.r;
    final bounds = art.bounds;
    final top =
        MediaQuery.paddingOf(context).top +
        (_center.dy - _designStatusBar + bounds.top) * scale;

    return Positioned(
      left: (_center.dx + bounds.left) * scale,
      top: top,
      width: bounds.width * scale,
      height: bounds.height * scale,
      child: IgnorePointer(
        child: Hero(
          tag: TransitOrbitHero.planet(event.id),
          child: art.image.image(
            key: HomeKey.transitOrbitDetailPlanet(event.planet.name),
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}

/// The "Period" tag (`Day label`): Lora 400/14 at 128% on a 40% black
/// fill, both unbound in Figma.
class _PeriodTag extends StatelessWidget {
  const _PeriodTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 4.r),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        label,
        key: HomeKey.transitOrbitDetailPeriod,
        style: context.textTheme.body.text4Intrinsic.copyWith(
          color: Colors.white,
        ),
      ),
    );
  }
}

/// The date in its chip (`Frame 1000004545`): `bg-unactive` fill and
/// `stroke-color-4` border around the label the orbit draws, which flies
/// in on its own.
class _DateChip extends StatelessWidget {
  const _DateChip({required this.event});

  final TransitEvent event;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      key: HomeKey.transitOrbitDetailDate,
      padding: EdgeInsets.all(6.r),
      decoration: BoxDecoration(
        color: colors.bg.unactive,
        border: Border.all(color: colors.border.faint),
        borderRadius: BorderRadius.circular(AppRadius.xxs),
      ),
      child: Hero(
        tag: TransitOrbitHero.date(event.id),
        child: TransitOrbitDateLabel(
          event: event,
          monthKey: HomeKey.transitOrbitDetailMonth,
          daysKey: HomeKey.transitOrbitDetailDays,
          showWindow: true,
        ),
      ),
    );
  }
}

/// Counts down to the transit (`Active next 5 days`: Manjari 400/14 at 140%
/// in `tx-base-white secondary`, right-aligned): days while its date is
/// ahead, then the time it happens once the day has come — with the date,
/// once that day has passed. Re-reads the clock every minute, so it turns
/// over at midnight while open.
class _Countdown extends StatefulWidget {
  const _Countdown({required this.occursAt, required this.clock});

  final DateTime occursAt;
  final DateTime Function() clock;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final occursAt = widget.occursAt;
    final days = occursAt.calendarDaysFrom(widget.clock());
    final label = switch (days) {
      > 0 => l10n.homeTransitOrbitActiveIn(days),
      0 => l10n.homeTransitOrbitActiveAt(
        occursAt.toLocalizedTime(locale: locale),
      ),
      _ => l10n.homeTransitOrbitActiveAt(
        occursAt.toLocalizedDateTime(locale: locale),
      ),
    };

    return Text(
      label,
      key: HomeKey.transitOrbitDetailCountdown,
      textAlign: TextAlign.right,
      style: context.textTheme.body.text4Normal140.fontNormal.copyWith(
        color: context.appColors.text.base.whiteSecondary,
      ),
    );
  }
}

/// The headline over the full reading. The reading is selectable like text
/// on a phone: a selection is highlighted in `bg-input-disable` and brings
/// up the [AppSelectionToolbar] in place of the platform menu.
class _SelectableReading extends StatefulWidget {
  const _SelectableReading({
    required this.event,
    required this.onAskAboutSelection,
  });

  final TransitEvent event;
  final ValueChanged<String>? onAskAboutSelection;

  @override
  State<_SelectableReading> createState() => _SelectableReadingState();
}

class _SelectableReadingState extends State<_SelectableReading> {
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
    return _SelectionMenu(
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
    final event = widget.event;
    final description = event.description;
    final astroNote = event.astroNote?.trim();
    final hasAstroNote = astroNote != null && astroNote.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Hero(
          tag: TransitOrbitHero.title(event.id),
          flightShuttleBuilder: TransitOrbitHero.morphShuttle,
          child: Text(
            event.headline(l10n, context.appThemeAssets.mode),
            key: HomeKey.transitOrbitDetailTitle,
            textAlign: TextAlign.center,
            style: body.text2Intrinsic.copyWith(color: colors.text.base.white),
          ),
        ),
        SizedBox(height: 12.r),
        Expanded(
          child: SingleChildScrollView(
            key: HomeKey.transitOrbitDetailScrollable,
            child: description == null && !hasAstroNote && event.why == null
                ? const SizedBox.shrink()
                : Theme(
                    // The selection handles and cursor take the app's yellow
                    // (the selected bottom-nav label's colour) rather than
                    // the seeded scheme's primary. A nested Theme reuses the
                    // ancestor CupertinoTheme, so iOS handles are set on
                    // their own CupertinoTheme.
                    data: _selectionTheme(
                      Theme.of(context),
                      colors.action.primary,
                    ),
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
                              flightShuttleBuilder:
                                  TransitOrbitHero.morphShuttle,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (description != null)
                                    LifelightMarkdown(
                                      description,
                                      key:
                                          HomeKey.transitOrbitDetailDescription,
                                      style: body.text4Normal140.copyWith(
                                        color: colors.text.base.white,
                                      ),
                                    ),
                                  if (hasAstroNote) ...[
                                    if (description != null)
                                      SizedBox(height: 12.r),
                                    //* Astro Note Section: the personal reading's meaning.
                                    Text(
                                      l10n.homeTransitOrbitDetailAstroNoteTitle,
                                      key: HomeKey
                                          .transitOrbitDetailAstroNoteTitle,
                                      style: body.text4Intrinsic.semibold
                                          .copyWith(
                                            color: colors.text.base.white,
                                          ),
                                    ),
                                    SizedBox(height: 4.r),
                                    LifelightMarkdown(
                                      astroNote,
                                      key: HomeKey.transitOrbitDetailAstroNote,
                                      style: body.text4Normal140.italic
                                          .copyWith(
                                            color: colors.text.base.white,
                                          ),
                                    ),
                                  ],
                                  if (event.why case final why?) ...[
                                    SizedBox(height: 12.r),
                                    //* Chart Connection Section: structured links from why.
                                    TransitOrbitChartConnection(why: why),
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
        ),
      ],
    );
  }
}

/// Holds the selection toolbar 12px under the selection, as Figma does, or
/// above it when the screen has no room below; centred on the selection and
/// clear of the screen edges. It follows [link], so the toolbar scrolls with
/// the selected words.
class _SelectionMenu extends StatelessWidget {
  const _SelectionMenu({
    required this.link,
    required this.readingOrigin,
    required this.anchors,
    required this.actions,
  });

  final LayerLink link;

  /// The followed reading's top-left on screen, which the anchors are
  /// measured against.
  final Offset readingOrigin;
  final TextSelectionToolbarAnchors anchors;
  final List<AppSelectionToolbarAction> actions;

  static const _gap = 12.0;
  static const _screenPadding = 16.0;
  static const _toolbarHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final screen = MediaQuery.sizeOf(context);
    final gap = _gap.r;
    final selectionTop = anchors.primaryAnchor.dy;
    final selectionBottom =
        (anchors.secondaryAnchor ?? anchors.primaryAnchor).dy;
    final fitsBelow =
        selectionBottom + gap + _toolbarHeight.r <=
        screen.height - padding.bottom - _screenPadding;
    final halfWidth = math.min(
      AppSelectionToolbar.widthOf(context, actions) / 2,
      screen.width / 2 - _screenPadding,
    );
    final centre = anchors.primaryAnchor.dx.clamp(
      _screenPadding + halfWidth,
      screen.width - _screenPadding - halfWidth,
    );
    final anchor = fitsBelow
        ? Offset(centre, selectionBottom + gap)
        : Offset(centre, selectionTop - gap);

    return Stack(
      children: [
        CompositedTransformFollower(
          link: link,
          showWhenUnlinked: false,
          offset: anchor - readingOrigin,
          followerAnchor: fitsBelow
              ? Alignment.topCenter
              : Alignment.bottomCenter,
          child: AppSelectionToolbar(
            key: HomeKey.transitOrbitDetailSelectionToolbar,
            actions: actions,
          ),
        ),
      ],
    );
  }
}
