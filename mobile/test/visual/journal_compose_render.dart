// Visual-capture harness for the Flow G compose/detail/modal handoff
// (G-14..G-17, G-20..G-22).
//
//   flutter test test/visual/journal_compose_render.dart --dart-define=composeScreen=write
//
// Writes .ui-workspace/journal-flow-g/app_screenshots/<node>.png at the same
// size as each Figma reference, so compare_screenshots.py can diff them
// without rescaling either side.
//
// The screens are driven through the REAL JournalComposeBloc with a stub
// repository, so a capture cannot show a state the bloc would never produce.
//
// Not an acceptance test: behaviour lives in test/presentation/nav_journal/.
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart' show svg;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/app_ornate_modal.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_compose/journal_compose_screen.dart';
import 'package:lifelight/presentation/nav_journal/journal_detail/journal_detail_screen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import '../core/analytics/fake_analytics_service.dart';

const _boundary = ValueKey<String>('journalCompose.captureBoundary');

/// Figma node id per screen (audit §1.2). Every PR6 frame is 390x844.
const _nodeFor = <String, String>{
  'write': '352_11140',
  'edit': '355_11729',
  'detail': '355_11501',
  'deleteConfirm': '355_11549',
  'saveConfirm': '355_11736',
  'cancel': '860_8022',
};

/// A fixed date so captures are byte-stable across runs. Figma stamps the
/// write/detail frames "Oct 24, 2026 • 09:41 AM".
final _fixedNow = DateTime(2026, 10, 24, 9, 41);

/// The copy the write/edit/detail references are exported with.
const _referenceTitle = 'Solitary Shadows';
const _referenceBody =
    'The stars look ancient through the high vaulted windows of the '
    'scriptorium today. I feel a slow, quiet pull toward stillness. '
    'Rohini continues to weave its subtle influence over my waking '
    'thoughts. Perhaps I will consult the priest regarding this '
    'heavy sense of destiny...';

final _entry = JournalEntry(
  id: 'entry-1',
  calendarDayId: 'day-1',
  title: _referenceTitle,
  body: _referenceBody,
  entryTimestamp: _fixedNow,
  createdAt: _fixedNow,
  updatedAt: _fixedNow,
);

void main() {
  setUpAll(() async {
    for (final family in const <String, String>{
      'Lora': 'assets/fonts/Lora-Variable.ttf',
      'Manjari': 'assets/fonts/Manjari-Regular.ttf',
    }.entries) {
      final loader = FontLoader(family.key)
        ..addFont(
          File(
            family.value,
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });

  testWidgets('renders the selected compose screen to a PNG', (tester) async {
    const screen = String.fromEnvironment(
      'composeScreen',
      defaultValue: 'write',
    );

    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 2;
    view.physicalSize = const Size(390 * 2, 844 * 2);
    // SafeArea must subtract the same chrome the Figma frames budget for.
    view.viewPadding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    view.padding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    // `352:11140` draws the iOS keyboard from y=551, but its paper sheet
    // (`Frame 40`, y=168 h=502) still runs to y=670 — the keyboard is drawn
    // OVER the sheet, not above it. So the sheet's own bottom bound is
    // y=670, leaving a 174dp inset rather than the keyboard's 293dp.
    // `355:11729` (edit) draws no keyboard at all: it ends in a `bottom-cta`
    // at y=786, and its sheet is correspondingly taller (h=564).
    if (screen == 'write') {
      view.viewInsets = const FakeViewPadding(bottom: (844 - 670) * 2);
      addTearDown(view.resetViewInsets);
    }
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
      view.resetViewPadding();
      view.resetPadding();
    });

    final bloc = JournalComposeBloc(_StubJournalRepository(), FakeAnalyticsService());
    addTearDown(bloc.close);

    // The three modal frames draw the ornate dialog over the detail screen.
    const isModal =
        screen == 'deleteConfirm' ||
        screen == 'saveConfirm' ||
        screen == 'cancel';

    final Widget body = switch (screen) {
      'write' => JournalComposeScreen(now: _fixedNow),
      'edit' => JournalComposeScreen(entry: _entry),
      _ => JournalDetailScreen(entry: _entry),
    };

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        // The boundary wraps the whole MaterialApp, not its `home`: a modal
        // opens as a route ABOVE `home`, so a boundary inside `home` would
        // capture the screen underneath and miss the dialog entirely.
        builder: (context, _) => RepaintBoundary(
          key: _boundary,
          child: MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            debugShowCheckedModeBanner: false,
            // The screens read copy through the context-free `l10n` getter,
            // which resolves AppLocalizations from the root navigator.
            navigatorKey: rootNavigatorKey,
            home: BlocProvider<JournalComposeBloc>.value(
              value: bloc,
              child: body,
            ),
          ),
        ),
      ),
    );

    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    if (screen == 'write') {
      // Figma `352:11140` shows a part-written entry, not empty placeholder
      // text. Type through the real fields so the capture and the reference
      // differ in layout only.
      await tester.enterText(
        find.byKey(NavJournalKey.composeTitleField),
        _referenceTitle,
      );
      await tester.enterText(
        find.byKey(NavJournalKey.composeBodyField),
        _referenceBody,
      );
      for (var frame = 0; frame < 8; frame++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
    }

    if (isModal) {
      final context = tester.element(find.byKey(NavJournalKey.detailScreen));
      final l10n = AppLocalizations.of(context)!;
      // The modals are captured directly rather than by driving the button
      // that opens each one: the capture only needs the ornate frame's
      // layout, and the button paths are covered by the widget tests.
      final content = switch (screen) {
        'deleteConfirm' => AppOrnateModal(
          title: l10n.journalDeleteConfirmTitle,
          description: l10n.journalDeleteConfirmDescription,
          axis: Axis.horizontal,
          actions: [
            AppOrnateModalAction(
              label: l10n.journalDeleteConfirmCancelCta,
              onPressed: () {},
              variant: AppButtonVariant.secondary,
              actionKey: NavJournalKey.deleteConfirmCancelCta,
            ),
            AppOrnateModalAction(
              label: l10n.journalDeleteConfirmCta,
              onPressed: () {},
              actionKey: NavJournalKey.deleteConfirmCta,
            ),
          ],
        ),
        'saveConfirm' => AppOrnateModal(
          title: l10n.journalSaveConfirmTitle,
          description: l10n.journalSaveConfirmDescription,
          actions: [
            AppOrnateModalAction(
              label: l10n.journalSaveConfirmSaveCta,
              onPressed: () {},
              actionKey: NavJournalKey.saveConfirmSaveCta,
            ),
            AppOrnateModalAction(
              label: l10n.journalSaveConfirmDiscardCta,
              onPressed: () {},
              actionKey: NavJournalKey.saveConfirmDiscardCta,
            ),
          ],
        ),
        _ => AppOrnateModal(
          title: l10n.journalCancelTitle,
          description: l10n.journalCancelDescription,
          actions: [
            AppOrnateModalAction(
              label: l10n.journalCancelKeepWritingCta,
              onPressed: () {},
              actionKey: NavJournalKey.cancelKeepWritingCta,
            ),
            AppOrnateModalAction(
              label: l10n.journalCancelDiscardCta,
              onPressed: () {},
              actionKey: NavJournalKey.cancelDiscardCta,
            ),
          ],
        ),
      };

      unawaitedShowDialog(tester, content);
      for (var frame = 0; frame < 8; frame++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
    }

    // Image and SVG decoding resolve off the fake async zone; runAsync lets
    // those real futures complete so artwork actually appears.
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_boundary),
    );
    final image = boundary.toImageSync(pixelRatio: 2);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    image.dispose();

    final file = File(
      '../.ui-workspace/journal-flow-g/app_screenshots/${_nodeFor[screen]}.png',
    )..parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());

    expect(file.existsSync(), isTrue);
    svg.cache.clear();
    // The PNG is written by the line above; what follows is teardown, and
    // the screens' pending animations/timers keep this test alive until the
    // runner's default 10-minute deadline. Cap it so a six-screen capture
    // run costs seconds of dead time per screen rather than ten minutes.
  }, timeout: const Timeout(Duration(seconds: 90)));
}

/// Opens [content] in the app's real ornate dialog frame without awaiting
/// the route's result — the capture only needs the modal painted on screen.
/// Uses `AppDialogWrapper` rather than a hand-rolled `showDialog` so the
/// capture shows the same 353x450 frame and ornate background the app does.
void unawaitedShowDialog(WidgetTester tester, Widget content) {
  // Resolved from the detail screen, not the capture boundary: the boundary
  // now sits ABOVE MaterialApp and so has no Navigator above it.
  final context = tester.element(find.byKey(NavJournalKey.detailScreen));
  AppDialogWrapper.showOrnamentalDialog<void>(
    context: context,
    content: (dialogCtx) => content,
  );
}

final class _StubJournalRepository implements IJournalRepository {
  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async => JournalEntryPage(
    entries: <JournalEntry>[_entry],
    page: page,
    limit: limit,
    total: 1,
    totalPages: 1,
    hasNextPage: false,
    hasPrevPage: false,
  );

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async =>
      const <JournalCalendarDay>[];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not used by capture');
}
