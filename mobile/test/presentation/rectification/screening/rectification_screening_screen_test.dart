import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/keys/app_time_picker_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_start_args.dart';
import 'package:lifelight/presentation/rectification/screening/rectification_screening_screen.dart';
import '../../../visual/ui_evidence_capture.dart';

const _captureBoundary = ValueKey<String>('rectificationScreening.evidence');

void main() {
  setUpAll(loadUiEvidenceFonts);

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  for (final locale in const [Locale('en'), Locale('vi')]) {
    testWidgets('range fields keep AM/PM in $locale', (tester) async {
      final bloc = RectificationScreeningBloc();
      await tester.pumpWidget(_harness(bloc: bloc, locale: locale));
      await tester.pumpAndSettle();
      const times = [
        TimeOfDay(hour: 0, minute: 0),
        TimeOfDay(hour: 12, minute: 0),
        TimeOfDay(hour: 13, minute: 5),
        TimeOfDay(hour: 23, minute: 59),
      ];
      const dayPeriods = ['12:00 AM', '12:00 PM', '01:05 PM', '11:59 PM'];
      for (final (index, time) in times.indexed) {
        final label = dayPeriods[index];
        bloc.add(RectificationScreeningEvent.rangeStartChanged(time));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextField>(
                find.byKey(RectificationKey.screeningRangeStartField),
              )
              .controller!
              .text,
          label,
        );
        expect(bloc.state.rangeStart, time);
      }
      expect(tester.takeException(), isNull);
      if (locale.languageCode == 'vi') {
        await captureUiEvidence(
          tester,
          _captureBoundary,
          screen: 'rectification-screening',
          state: 'range-times-am-pm',
          locale: 'vi',
          theme: 'western',
        );
      }
    });
  }

  testWidgets('renders the range title, empty From/To fields and a disabled '
      'Continue', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.screeningScreen), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningStepLabel), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningTitle), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningSubtitle), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(RectificationKey.screeningRangeTitle))
          .data,
      'Only know a time range',
    );

    for (final key in [
      RectificationKey.screeningRangeStartField,
      RectificationKey.screeningRangeEndField,
    ]) {
      final field = tester.widget<TextField>(find.byKey(key));
      expect(field.readOnly, isTrue, reason: 'the sheet, not the keyboard');
      expect(field.controller?.text, isEmpty);
    }
    expect(find.byKey(RectificationKey.screeningRangeError), findsNothing);
    expect(find.byKey(RectificationKey.screeningNoteToggle), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningNoteInput), findsNothing);

    final continueButton = tester.widget<InkWell>(
      find.byKey(RectificationKey.screeningContinueButton),
    );
    expect(continueButton.onTap, isNull);
  });

  testWidgets('tapping a field opens a 24-hour sheet and the saved time shows '
      'as AM/PM in the field', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RectificationKey.screeningRangeStartField));
    await tester.pumpAndSettle();

    expect(find.byKey(AppTimePickerKey.hourWheel), findsOneWidget);
    expect(find.byKey(AppTimePickerKey.amOption), findsNothing);
    expect(find.byKey(AppTimePickerKey.pmOption), findsNothing);

    await tester.tap(find.byKey(RectificationKey.screeningTimeSheetSaveButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppTimePickerKey.hourWheel), findsNothing);
    expect(
      tester
          .widget<TextField>(
            find.byKey(RectificationKey.screeningRangeStartField),
          )
          .controller
          ?.text,
      '06:00 AM',
    );
  });

  testWidgets('a 3 hour range enables Continue and is sent as the estimated '
      'window with its recap', (tester) async {
    final bloc = RectificationScreeningBloc();
    await tester.pumpWidget(_routerHarness(bloc: bloc));
    await tester.pumpAndSettle();

    for (final field in [
      RectificationKey.screeningRangeStartField,
      RectificationKey.screeningRangeEndField,
    ]) {
      await tester.tap(find.byKey(field));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(RectificationKey.screeningTimeSheetSaveButton),
      );
      await tester.pumpAndSettle();
    }

    expect(find.byKey(RectificationKey.screeningRangeError), findsNothing);
    final continueButton = tester.widget<InkWell>(
      find.byKey(RectificationKey.screeningContinueButton),
    );
    expect(continueButton.onTap, isNotNull);

    await tester.tap(find.byKey(RectificationKey.screeningContinueButton));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'qa-start:Only know a time range · 06:00 – 09:00 | 06:00-09:00',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a range over 4 hours shows the error and blocks Continue', (
    tester,
  ) async {
    final bloc = RectificationScreeningBloc()
      ..add(
        const RectificationScreeningEvent.rangeStartChanged(
          TimeOfDay(hour: 6, minute: 0),
        ),
      )
      ..add(
        const RectificationScreeningEvent.rangeEndChanged(
          TimeOfDay(hour: 12, minute: 0),
        ),
      );
    await tester.pumpWidget(_harness(bloc: bloc));
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.screeningRangeError), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(RectificationKey.screeningRangeError))
          .data,
      'The range must be longer than 0 and at most 4 hours.',
    );
    final continueButton = tester.widget<InkWell>(
      find.byKey(RectificationKey.screeningContinueButton),
    );
    expect(continueButton.onTap, isNull);
  });

  testWidgets('the subheader meets WCAG AA (4.5:1) on the lighter edge of the '
      'night-sky background', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final subtitle = find.byKey(RectificationKey.screeningSubtitle);
    expect(
      find.ancestor(of: subtitle, matching: find.byType(Opacity)),
      findsNothing,
      reason: 'a layer opacity stacked on the 80% token drops it to ~48%',
    );

    const background = Color(0xFF303030);
    final ink = tester.widget<Text>(subtitle).style!.color!;
    final flattened = Color.alphaBlend(ink, background);
    final ratio =
        (flattened.computeLuminance() + 0.05) /
        (background.computeLuminance() + 0.05);
    expect(ratio, greaterThanOrEqualTo(4.5));
  });

  testWidgets('the note trigger renders the exported edit-3 pencil asset', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RectificationKey.screeningNoteToggle));
    await tester.pumpAndSettle();

    final svg = tester.widget<SvgPicture>(
      find.byKey(RectificationKey.screeningNoteIcon),
    );
    expect(
      (svg.bytesLoader as SvgAssetLoader).assetName,
      Assets.icons.iconEditNote.path,
    );
  });

  testWidgets('the single note opens and closes from its trigger', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RectificationKey.screeningNoteToggle));
    await tester.pumpAndSettle();
    expect(find.byKey(RectificationKey.screeningNoteInput), findsOneWidget);

    await tester.tap(find.byKey(RectificationKey.screeningNoteToggle));
    await tester.pumpAndSettle();
    expect(find.byKey(RectificationKey.screeningNoteInput), findsNothing);
  });

  testWidgets('the note counter reflects typed length and blocks past 250', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RectificationKey.screeningNoteToggle));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(RectificationKey.screeningNoteInput),
      'Sinh vao buoi trua',
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(RectificationKey.screeningNoteCounter))
          .data,
      '18/250 characters',
    );

    await tester.enterText(
      find.byKey(RectificationKey.screeningNoteInput),
      'a' * 260,
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(RectificationKey.screeningNoteCounter))
          .data,
      '250/250 characters',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(RectificationKey.screeningNoteInput))
          .controller
          ?.text
          .length,
      250,
    );
  });
}

Widget _harness({
  RectificationScreeningBloc? bloc,
  Locale locale = const Locale('en'),
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: RepaintBoundary(
      key: _captureBoundary,
      child: BlocProvider<RectificationScreeningBloc>(
        create: (_) => bloc ?? RectificationScreeningBloc(),
        child: const RectificationScreeningScreen(),
      ),
    ),
  ),
);

/// A minimal `GoRouter` proving the Continue-success real navigation to
/// Screen E3, without depending on the full app router's DI/auth wiring —
/// mirrors `rectification_intro_screen_test.dart`'s `_routerHarness`.
Widget _routerHarness({required RectificationScreeningBloc bloc}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: Routes.rectificationScreening,
          routes: [
            GoRoute(
              path: Routes.rectificationScreening,
              builder: (context, state) => BlocProvider.value(
                value: bloc,
                child: const RectificationScreeningScreen(),
              ),
            ),
            GoRoute(
              path: Routes.rectificationQaStart,
              builder: (context, state) {
                final args = state.extra! as RectificationQaStartArgs;
                return Text(
                  'qa-start:${args.summary} | '
                  '${args.estimatedWindow?.start}-${args.estimatedWindow?.end}',
                );
              },
            ),
          ],
        ),
      ),
    );
