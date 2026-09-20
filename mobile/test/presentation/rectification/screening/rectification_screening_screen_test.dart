import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_card_select_option.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/common/widgets/keys/app_time_picker_key.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/rectification/repositories/fake_rectification_repository.dart';
import 'package:lifelight/domain/rectification/entities/birth_period.dart';
import 'package:lifelight/domain/rectification/entities/birth_time_knowledge_case.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/screening/rectification_screening_screen.dart';

void main() {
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

  testWidgets('renders every default section with nothing resolved yet', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.screeningScreen), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningStepLabel), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningTitle), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningSubtitle), findsOneWidget);

    const expectedCaseLabels = {
      BirthTimeKnowledgeCase.knownTime: 'I know exactly',
      BirthTimeKnowledgeCase.estimatedWindow: 'Only know approximate time',
      BirthTimeKnowledgeCase.unknown: "Don't know",
    };
    for (final knowledgeCase in BirthTimeKnowledgeCase.values) {
      final option = tester.widget<AppCardSelectOption>(
        find.byKey(RectificationKey.screeningCaseOption(knowledgeCase.name)),
      );
      expect(option.label, expectedCaseLabels[knowledgeCase]);
      expect(option.selected, isFalse);
      expect(
        option.showTrailingIcon,
        knowledgeCase != BirthTimeKnowledgeCase.unknown,
        reason: "V-05: 'Don't know' has no time-of-day clock affordance",
      );
    }
    expect(find.byKey(RectificationKey.screeningTimePicker), findsNothing);

    expect(find.byKey(RectificationKey.screeningNoteToggle), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningNoteInput), findsNothing);

    expect(
      find.byKey(RectificationKey.screeningPeriodChipsGrid),
      findsOneWidget,
    );
    const expectedPeriodLabels = {
      BirthPeriod.dawn: 'Dawn',
      BirthPeriod.morning: 'Morning',
      BirthPeriod.noon: 'Noon',
      BirthPeriod.afternoon: 'Afternoon',
      BirthPeriod.evening: 'Evening',
      BirthPeriod.lateNight: 'Late night',
    };
    for (final period in BirthPeriod.values) {
      final chip = tester.widget<AppChip>(
        find.byKey(RectificationKey.screeningPeriodChip(period.name)),
      );
      expect(chip.label, expectedPeriodLabels[period]);
      expect(chip.selected, isFalse);
    }
    expect(
      find.byKey(RectificationKey.screeningPeriodNoteToggle),
      findsOneWidget,
    );
    expect(find.byKey(RectificationKey.screeningPeriodNoteInput), findsNothing);

    expect(
      find.byKey(RectificationKey.screeningContinueButton),
      findsOneWidget,
    );
    final continueButton = tester.widget<InkWell>(
      find.byKey(RectificationKey.screeningContinueButton),
    );
    expect(
      continueButton.onTap,
      isNull,
      reason: 'V-05: no case resolved yet, Continue must stay disabled',
    );
  });

  testWidgets('selecting case 1 (knownTime) expands the picker and hides '
      'the period chips (V-03)', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(
        RectificationKey.screeningCaseOption(
          BirthTimeKnowledgeCase.knownTime.name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.screeningTimePicker), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningPeriodChipsGrid), findsNothing);
  });

  testWidgets('selecting case 2/3 hides the picker and shows the period '
      'chips', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    for (final knowledgeCase in [
      BirthTimeKnowledgeCase.estimatedWindow,
      BirthTimeKnowledgeCase.unknown,
    ]) {
      await tester.tap(
        find.byKey(RectificationKey.screeningCaseOption(knowledgeCase.name)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(RectificationKey.screeningTimePicker), findsNothing);
      expect(
        find.byKey(RectificationKey.screeningPeriodChipsGrid),
        findsOneWidget,
      );
    }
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

  testWidgets('each expandable note toggles independently', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RectificationKey.screeningNoteToggle));
    await tester.pumpAndSettle();
    expect(find.byKey(RectificationKey.screeningNoteInput), findsOneWidget);
    expect(find.byKey(RectificationKey.screeningPeriodNoteInput), findsNothing);

    await tester.ensureVisible(
      find.byKey(RectificationKey.screeningPeriodNoteToggle),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RectificationKey.screeningPeriodNoteToggle));
    await tester.pumpAndSettle();
    expect(
      find.byKey(RectificationKey.screeningPeriodNoteInput),
      findsOneWidget,
      reason: 'opening the period note must not close the case note',
    );
    expect(find.byKey(RectificationKey.screeningNoteInput), findsOneWidget);

    await tester.tap(find.byKey(RectificationKey.screeningNoteToggle));
    await tester.pumpAndSettle();
    expect(find.byKey(RectificationKey.screeningNoteInput), findsNothing);
    expect(
      find.byKey(RectificationKey.screeningPeriodNoteInput),
      findsOneWidget,
      reason: 'closing the case note must not close the period note',
    );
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

  testWidgets('Continue enables once case 1 has a picked time, starts the '
      'session, and pushes the Q&A route', (tester) async {
    // BlocProvider owns and closes this bloc when the widget tree tears
    // down; closing it manually here (before/after the test body) deadlocks
    // while its BlocConsumer is still mounted and subscribed.
    final bloc = RectificationScreeningBloc(FakeRectificationRepository());
    await tester.pumpWidget(_routerHarness(bloc: bloc));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(
        RectificationKey.screeningCaseOption(
          BirthTimeKnowledgeCase.knownTime.name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    var continueButton = tester.widget<InkWell>(
      find.byKey(RectificationKey.screeningContinueButton),
    );
    expect(continueButton.onTap, isNull);

    await tester.drag(
      find.byKey(AppTimePickerKey.hourWheel),
      const Offset(0, -36),
    );
    await tester.pumpAndSettle();

    continueButton = tester.widget<InkWell>(
      find.byKey(RectificationKey.screeningContinueButton),
    );
    expect(continueButton.onTap, isNotNull);

    await tester.tap(find.byKey(RectificationKey.screeningContinueButton));
    await tester.pumpAndSettle();

    expect(bloc.state.status, AppBlocStatus.success);
    expect(bloc.state.sessionId, isNotNull);
    expect(
      find.text('qa:${bloc.state.sessionId}'),
      findsOneWidget,
      reason: 'success must push Screen E3 with the started session id',
    );
  });

  testWidgets('Continue enables once case 2 has a picked period, starts the '
      'session, and pushes the Q&A route', (tester) async {
    final bloc = RectificationScreeningBloc(FakeRectificationRepository());
    await tester.pumpWidget(_routerHarness(bloc: bloc));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(
        RectificationKey.screeningCaseOption(
          BirthTimeKnowledgeCase.estimatedWindow.name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(
        RectificationKey.screeningPeriodChip(BirthPeriod.morning.name),
      ),
    );
    await tester.pumpAndSettle();

    final continueButton = tester.widget<InkWell>(
      find.byKey(RectificationKey.screeningContinueButton),
    );
    expect(continueButton.onTap, isNotNull);

    await tester.tap(find.byKey(RectificationKey.screeningContinueButton));
    await tester.pumpAndSettle();

    expect(bloc.state.status, AppBlocStatus.success);
    expect(bloc.state.sessionId, isNotNull);
    expect(find.text('qa:${bloc.state.sessionId}'), findsOneWidget);
  });
}

Widget _harness({RectificationScreeningBloc? bloc}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<RectificationScreeningBloc>(
      create: (_) =>
          bloc ?? RectificationScreeningBloc(FakeRectificationRepository()),
      child: const RectificationScreeningScreen(),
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
              path: Routes.rectificationQa,
              builder: (context, state) =>
                  Text('qa:${state.pathParameters['sessionId']}'),
            ),
          ],
        ),
      ),
    );
