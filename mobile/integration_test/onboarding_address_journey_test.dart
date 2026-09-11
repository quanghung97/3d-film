import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submission.dart';
import 'package:lifelight/domain/onboarding/i_onboarding_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice_options.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/onboarding_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('selects a reading voice after interests within step six', (
    tester,
  ) async {
    const place = BirthPlaceEntity(
      placeId: 7,
      displayName: 'Varanasi, Uttar Pradesh, India',
      latitude: 25.3176,
      longitude: 82.9739,
      city: 'Varanasi',
      country: 'India',
    );
    const hanoiPlace = BirthPlaceEntity(
      placeId: 13,
      displayName: 'Hanoi, Vietnam',
      latitude: 21.0278,
      longitude: 105.8342,
      city: 'Hanoi',
      country: 'Vietnam',
    );
    final varSuggestions = [
      place,
      ...List.generate(
        24,
        (index) => BirthPlaceEntity(
          placeId: index + 8,
          displayName: 'Var City $index',
          latitude: 25.3176,
          longitude: 82.9739,
          city: 'Var City $index',
          country: 'India',
        ),
      ),
    ];

    await tester.pumpWidget(
      _harness(
        _FakeBirthPlaceRepository(
          varSuggestions: varSuggestions,
          hanoiSuggestions: [hanoiPlace],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.pump();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
      'onboarding-birthdate',
    );
    for (var index = 0; index < 2; index++) {
      await tester.drag(
        find.byKey(OnboardingKey.birthDateMonthWheel),
        const Offset(0, -60),
      );
      await tester.pumpAndSettle();
    }
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.birthDateMonthValue)).data,
      'September',
    );
    await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
      'onboarding-birthdate-september',
    );
    await tester.fling(
      find.byKey(OnboardingKey.birthDateDayWheel),
      const Offset(0, -60),
      1000,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(OnboardingKey.screen)),
    )!;
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      l10n.onboardingStepOneOfEight(
        AppConstants.onboardingAddressStep,
        AppConstants.onboardingTotalSteps,
      ),
    );
    expect(find.byKey(OnboardingKey.addressSearchField), findsOneWidget);

    await tester.enterText(
      find.byKey(OnboardingKey.addressSearchField),
      'Nope',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    final emptySearchMessage = find.byKey(OnboardingKey.addressSearchEmpty);
    expect(emptySearchMessage, findsOneWidget);
    expect(
      tester.widget<Text>(emptySearchMessage).data,
      l10n.onboardingAddressSearchEmpty,
    );

    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), '');
    await tester.pump();
    await tester.pump();
    expect(find.byKey(OnboardingKey.addressSearchEmpty), findsNothing);

    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Var');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byKey(OnboardingKey.addressResults), findsOneWidget);
    expect(
      find.byKey(OnboardingKey.addressResult(place.placeId)),
      findsOneWidget,
    );
    final resultsList = find.byKey(OnboardingKey.addressResultsList);
    final lastSuggestion = find.byKey(
      OnboardingKey.addressResult(varSuggestions.last.placeId),
    );
    expect(lastSuggestion, findsNothing);
    await tester.scrollUntilVisible(
      lastSuggestion,
      100,
      scrollable: resultsList,
    );
    expect(lastSuggestion, findsOneWidget);
    final listRect = tester.getRect(resultsList);
    final lastSuggestionRect = tester.getRect(lastSuggestion);
    expect(lastSuggestionRect.top, greaterThanOrEqualTo(listRect.top));
    expect(lastSuggestionRect.top, lessThan(listRect.bottom));

    await tester.tap(find.byKey(OnboardingKey.addressSearchField));
    await tester.enterText(
      find.byKey(OnboardingKey.addressSearchField),
      'Hanoi',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(
      find.byKey(OnboardingKey.addressResult(hanoiPlace.placeId)),
      findsOneWidget,
    );
    expect(
      find.byKey(OnboardingKey.addressResult(place.placeId)),
      findsNothing,
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
      'onboarding-address-dropdown',
    );
    await tester.tap(
      find.byKey(OnboardingKey.addressResult(hanoiPlace.placeId)),
    );
    await tester.pump();

    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .birthPlace,
      hanoiPlace,
    );

    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      l10n.onboardingStepOneOfEight(
        AppConstants.onboardingBirthTimeStep,
        AppConstants.onboardingTotalSteps,
      ),
    );
    expect(find.byKey(OnboardingKey.birthTimeCard), findsOneWidget);
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .birthTimeKnowledge,
      BirthTimeKnowledge.known,
    );
    await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
      'onboarding-birth-time',
    );
    await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
    await tester.pump();
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .birthTimeKnowledge,
      BirthTimeKnowledge.unknown,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(OnboardingKey.birthTimeYesOption));
    await tester.pump();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      l10n.onboardingStepOneOfEight(
        AppConstants.onboardingBirthTimePickerStep,
        AppConstants.onboardingTotalSteps,
      ),
    );
    expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(OnboardingKey.birthTimePickerHourValue))
          .data,
      '04',
    );
    expect(
      tester
          .widget<Text>(find.byKey(OnboardingKey.birthTimePickerMinuteValue))
          .data,
      '00',
    );
    final onboardingState = tester
        .element(find.byKey(OnboardingKey.screen))
        .read<OnboardingBloc>()
        .state;
    expect(onboardingState.birthTime, AppConstants.onboardingDefaultBirthTime);
    expect(onboardingState.birthTimePeriod, AppTimePickerPeriod.pm);
    await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
      'onboarding-birth-time-picker',
    );

    await tester.fling(
      find.byKey(OnboardingKey.birthTimePickerHourWheel),
      const Offset(0, -60),
      1000,
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .birthTime,
      isNot(AppConstants.onboardingDefaultBirthTime),
    );
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'What draws you most?',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      l10n.onboardingStepOneOfEight(6, AppConstants.onboardingTotalSteps),
    );
    expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
    expect(
      tester
          .getSemantics(
            find.byKey(OnboardingKey.interestOption('spirituality')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
      'onboarding-interests',
    );
    await tester.tap(find.byKey(OnboardingKey.interestOption('health')));
    await tester.pump();
    final interestsState = tester
        .element(find.byKey(OnboardingKey.screen))
        .read<OnboardingBloc>()
        .state;
    expect(interestsState.interests, contains(OnboardingInterest.health));
    expect(
      interestsState.currentPage,
      AppConstants.onboardingInterestsStep - 1,
    );

    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Choose your reading voice',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      l10n.onboardingStepOneOfEight(
        AppConstants.onboardingReadingVoiceStep,
        AppConstants.onboardingTotalSteps,
      ),
    );
    expect(find.byKey(OnboardingKey.readingVoiceScrollView), findsOneWidget);
    await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
      'onboarding-reading-voice',
    );
    await tester.tap(
      find.byKey(OnboardingKey.readingVoiceOption('practicalCoach')),
    );
    await tester.pump();
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .readingVoice,
      OnboardingReadingVoice.practicalCoach,
    );
    await tester.drag(find.byKey(OnboardingKey.title), const Offset(350, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'What draws you most?',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      l10n.onboardingStepOneOfEight(
        AppConstants.onboardingInterestsStep,
        AppConstants.onboardingTotalSteps,
      ),
    );
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Choose your reading voice',
    );
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .readingVoice,
      OnboardingReadingVoice.practicalCoach,
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(IBirthPlaceRepository repository) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => OnboardingBloc(_FakeOnboardingRepository()),
        ),
        BlocProvider<AddressSearchBloc>(
          create: (_) => AddressSearchBloc(repository),
        ),
      ],
      child: const OnboardingScreen(),
    ),
  ),
);

final class _FakeBirthPlaceRepository implements IBirthPlaceRepository {
  _FakeBirthPlaceRepository({
    required this.varSuggestions,
    required this.hanoiSuggestions,
  });

  final List<BirthPlaceEntity> varSuggestions;
  final List<BirthPlaceEntity> hanoiSuggestions;

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async =>
      switch (query) {
        'Nope' => const [],
        'Hanoi' => hanoiSuggestions,
        _ => varSuggestions,
      };
}

final class _FakeOnboardingRepository implements IOnboardingRepository {
  @override
  Future<void> complete(OnboardingSubmission submission) async {}
}
