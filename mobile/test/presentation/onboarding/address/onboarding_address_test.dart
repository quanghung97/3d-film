import 'dart:async';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/address/onboarding_address.dart';
import 'package:astara/presentation/onboarding/address/widgets/onboarding_address_card.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import '../../../visual/ui_evidence_capture.dart';

const _captureBoundary = ValueKey<String>('onboardingAddress.evidence');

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

  testWidgets('styles suggestions inside the onboarding card', (tester) async {
    final controller = TextEditingController(text: 'Var');
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    BirthPlaceEntity? selected;
    final places = [
      _place(42, 'Varanasi, Uttar Pradesh, India'),
      _place(43, 'Vargarda, Sweden'),
      _place(44, 'Varadero, Cuba'),
    ];
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: _captureBoundary,
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 358,
                  child: OnboardingAddressCard(
                    controller: controller,
                    focusNode: focus,
                    searchState: AddressSearchState(
                      status: AddressSearchStatus.success,
                      query: 'Var',
                      results: places,
                    ),
                    onQueryChanged: (_) {},
                    onBirthPlaceSelected: (place) => selected = place,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final label = tester.widget<Text>(
      find.byKey(OnboardingKey.addressResultLabel(42)),
    );
    expect(label.style!.height, closeTo(17.92 / 14, 0.001));
    expect(
      tester
          .widget<Text>(find.byKey(OnboardingKey.addressResultSelect(42)))
          .data,
      'Select',
    );
    expect(find.byKey(OnboardingKey.addressResultSelect(43)), findsNothing);
    final card = tester.getRect(find.byKey(OnboardingKey.addressCard));
    final results = tester.getRect(find.byKey(OnboardingKey.addressResults));
    expect(card.height, closeTo(247, 1));
    expect(results.top, greaterThan(card.top));
    expect(results.bottom, lessThanOrEqualTo(card.bottom));
    await captureUiEvidence(
      tester,
      _captureBoundary,
      screen: 'onboarding-address',
      state: 'inline-results',
      locale: 'en',
      theme: 'western',
    );
    await tester.tap(find.byKey(OnboardingKey.addressResult(43)));
    expect(selected, places[1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows loading while the city search is in flight', (
    tester,
  ) async {
    final repository = _CompletingRepository();
    final bloc = AddressSearchBloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Var');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.byKey(OnboardingKey.addressSearchLoading), findsOneWidget);
    repository.complete('Var');
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders results and saves the selected birth place', (
    tester,
  ) async {
    final place = _place(42, 'Varanasi, Uttar Pradesh, India');
    final repository = _CompletingRepository()..responses['Var'] = [place];
    final bloc = AddressSearchBloc(repository);
    late BirthPlaceEntity selected;
    addTearDown(bloc.close);

    await tester.pumpWidget(
      _harness(bloc, onBirthPlaceSelected: (value) => selected = value),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Var');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    repository.complete('Var');
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.addressResults), findsOneWidget);
    expect(
      tester.getSize(find.byKey(OnboardingKey.addressResults)).width,
      closeTo(358, 0.1),
    );
    expect(
      find.byKey(OnboardingKey.addressResult(place.placeId)),
      findsOneWidget,
    );
    final select = find.byKey(OnboardingKey.addressResultSelect(place.placeId));
    expect(select, findsOneWidget);
    expect(tester.widget<Text>(select).data, 'Select');
    final label = tester.widget<Text>(
      find.byKey(OnboardingKey.addressResultLabel(place.placeId)),
    );
    expect(label.data, place.displayName);
    expect(label.style!.height, closeTo(17.92 / 14, 0.001));
    expect(label.overflow, TextOverflow.ellipsis);
    final resultsList = find.byKey(OnboardingKey.addressResultsList);
    expect(tester.getSize(resultsList).height, closeTo(46.h, 0.1));
    expect(
      tester.getSize(find.byKey(OnboardingKey.addressResults)).height,
      closeTo(48.h, 0.1),
    );

    await tester.tap(find.byKey(OnboardingKey.addressResult(place.placeId)));
    await tester.pump();

    expect(selected, place);
    expect(
      tester
          .widget<TextField>(find.byKey(OnboardingKey.addressSearchField))
          .controller!
          .text,
      place.displayName,
    );
    expect(find.byKey(OnboardingKey.addressResults), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clears successful results before a new query returns results', (
    tester,
  ) async {
    final initialPlace = _place(42, 'Varanasi, Uttar Pradesh, India');
    final replacementPlace = _place(43, 'Mumbai, Maharashtra, India');
    final repository = _CompletingRepository()
      ..responses['Var'] = [initialPlace]
      ..responses['Mum'] = [replacementPlace];
    final bloc = AddressSearchBloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Var');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    repository.complete('Var');
    await tester.pumpAndSettle();
    expect(
      find.byKey(OnboardingKey.addressResult(initialPlace.placeId)),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), '');
    await tester.pump();
    await tester.pump();
    expect(find.byKey(OnboardingKey.addressResults), findsNothing);

    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Mum');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    repository.complete('Mum');
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.addressResults), findsOneWidget);
    expect(
      find.byKey(OnboardingKey.addressResult(replacementPlace.placeId)),
      findsOneWidget,
    );
    expect(
      find.byKey(OnboardingKey.addressResult(initialPlace.placeId)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders the localized empty message when no cities match', (
    tester,
  ) async {
    final repository = _CompletingRepository()..responses['Nope'] = const [];
    final bloc = AddressSearchBloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(OnboardingKey.addressSearchField),
      'Nope',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    repository.complete('Nope');
    await tester.pumpAndSettle();

    final emptyMessage = find.byKey(OnboardingKey.addressSearchEmpty);
    expect(emptyMessage, findsOneWidget);
    expect(
      tester.widget<Text>(emptyMessage).data,
      AppLocalizations.of(
        tester.element(emptyMessage),
      )!.onboardingAddressSearchEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('caps and scrolls a long result list', (tester) async {
    final places = List.generate(
      25,
      (index) => _place(index + 1, 'City $index, Country'),
    );
    final repository = _CompletingRepository()..responses['Ci'] = places;
    final bloc = AddressSearchBloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Ci');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    repository.complete('Ci');
    await tester.pumpAndSettle();

    final resultsList = find.byKey(OnboardingKey.addressResultsList);
    final lastResult = find.byKey(
      OnboardingKey.addressResult(places.last.placeId),
    );
    expect(resultsList, findsOneWidget);
    expect(tester.getSize(resultsList).height, closeTo(187.h, 0.1));
    expect(lastResult, findsNothing);
    expect(find.byKey(OnboardingKey.addressResultSelect(2)), findsNothing);
    final cardRect = tester.getRect(find.byKey(OnboardingKey.addressCard));
    final resultsRect = tester.getRect(resultsList);
    expect(resultsRect.top, greaterThan(cardRect.top));
    expect(resultsRect.bottom, lessThanOrEqualTo(cardRect.bottom));
    await captureUiEvidence(
      tester,
      _captureBoundary,
      screen: 'onboarding-address',
      state: 'inline-results',
      locale: 'en',
      theme: 'western',
    );

    for (var i = 0; i < 20 && lastResult.evaluate().isEmpty; i++) {
      await tester.drag(resultsList, const Offset(0, -100));
      await tester.pumpAndSettle();
    }
    expect(lastResult, findsOneWidget);

    final listRect = tester.getRect(resultsList);
    final lastResultRect = tester.getRect(lastResult);
    expect(lastResultRect.top, greaterThanOrEqualTo(listRect.top));
    expect(lastResultRect.top, lessThan(listRect.bottom));
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(
  AddressSearchBloc bloc, {
  ValueChanged<BirthPlaceEntity>? onBirthPlaceSelected,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    builder: (_, child) => RepaintBoundary(key: _captureBoundary, child: child),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: MultiBlocProvider(
        providers: [
          BlocProvider<AddressSearchBloc>.value(value: bloc),
          BlocProvider<OnboardingBloc>(
            create: (_) => OnboardingBloc(
              _UnusedOnboardingRepository(),
              const NoopAnalyticsService(),
            ),
          ),
        ],
        child: OnboardingAddress(
          step: 3,
          totalSteps: 8,
          onBirthPlaceSelected: onBirthPlaceSelected ?? (_) {},
        ),
      ),
    ),
  ),
);

final class _UnusedOnboardingRepository implements IOnboardingRepository {
  @override
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion) =>
      throw UnimplementedError();

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) => throw UnimplementedError();
}

final class _CompletingRepository implements IBirthPlaceRepository {
  final responses = <String, List<BirthPlaceEntity>>{};
  final _completers = <String, Completer<List<BirthPlaceEntity>>>{};

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) {
    return (_completers[query] ??= Completer<List<BirthPlaceEntity>>()).future;
  }

  void complete(String query) {
    (_completers[query] ??= Completer<List<BirthPlaceEntity>>()).complete(
      responses[query] ?? const [],
    );
  }
}

BirthPlaceEntity _place(int id, String displayName) => BirthPlaceEntity(
  placeId: id,
  displayName: displayName,
  latitude: 25.3176,
  longitude: 82.9739,
  city: 'Varanasi',
  country: 'India',
);
