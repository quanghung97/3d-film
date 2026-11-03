import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/profile_sheet/bloc/create_synastry_profile_bloc.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/presentation/synastry/profile_sheet/synastry_profile_sheet.dart';
import '../../../visual/ui_evidence_capture.dart';

const _captureBoundary = ValueKey<String>('synastryProfileSheet.evidence');

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('profile sheet clears Android navigation buttons', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    final search = AddressSearchBloc(_DelayedBirthPlaces());
    addTearDown(search.close);
    await tester.pumpWidget(_harness(search, (_, _, _) {}));
    await tester.pump();
    expect(
      tester.getRect(find.byKey(SynastryKey.profileSheet)).bottom,
      lessThanOrEqualTo(844 - 48),
    );
  });

  for (final (size, keyboard, locale, textScale) in const [
    (Size(390, 844), 300.0, Locale('en'), 1.0),
    (Size(320, 720), 280.0, Locale('vi'), 1.3),
    (Size(390, 640), 160.0, Locale('en'), 1.0),
    (Size(768, 1024), 350.0, Locale('vi'), 1.3),
  ]) {
    testWidgets('reveals city search results above the keyboard at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final places = _DelayedBirthPlaces();
      final search = AddressSearchBloc(places);
      addTearDown(search.close);
      await tester.pumpWidget(
        _harness(search, (_, _, _) {}, locale: locale, textScale: textScale),
      );
      final field = find.byKey(SynastryKey.profileBirthCity);
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Paris');
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      final fieldTopBeforeResults = tester.getTopLeft(field).dy;

      places.response.complete(_cityResults);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      final panel = tester.getRect(find.byKey(SynastryKey.addressResults));
      expect(
        panel.bottom,
        lessThanOrEqualTo(size.height - keyboard),
        reason: 'Search data must be visible without manually scrolling',
      );
      expect(tester.getTopLeft(field).dy, lessThan(fieldTopBeforeResults));
      expect(panel.top, greaterThanOrEqualTo(tester.getBottomLeft(field).dy));
      expect(
        find.byKey(SynastryKey.addressResult(7)).hitTestable(),
        findsOneWidget,
        reason: 'Panel $panel, field ${tester.getRect(field)}',
      );
      expect(
        tester.widget<TextField>(field).focusNode!.hasFocus,
        isTrue,
        reason: 'Revealing results must not dismiss the keyboard',
      );
      final select = find.byKey(SynastryKey.addressResultSelect(7));
      expect(select, findsOneWidget);
      expect(
        tester.widget<Text>(select).data,
        AppLocalizations.of(tester.element(field))!.onboardingAddressSelect,
      );
      final label = tester.widget<Text>(
        find.byKey(SynastryKey.addressResultLabel(7)),
      );
      expect(label.data, 'Paris 7, France');
      expect(label.maxLines, 1);
      expect(label.overflow, TextOverflow.ellipsis);
      expect(find.byKey(SynastryKey.addressResultSelect(8)), findsNothing);
      await captureUiEvidence(
        tester,
        _captureBoundary,
        screen: 'synastry-address-dropdown',
        state: 'results-keyboard-open',
        locale: locale.languageCode,
        theme: 'western',
      );
      await tester.drag(
        find.byKey(SynastryKey.addressResultList),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SynastryKey.addressResult(13)));
      await tester.pump();
      expect(
        tester.widget<TextField>(field).controller!.text,
        'Paris 13, France',
      );
      expect(find.byKey(SynastryKey.addressResults), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final locale in const [Locale('en'), Locale('vi')]) {
    testWidgets('birth-time fields keep AM/PM in $locale', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final search = AddressSearchBloc(_BirthPlaces());
      addTearDown(search.close);
      await tester.pumpWidget(_harness(search, (_, _, _) {}, locale: locale));
      final form = tester
          .element(find.byKey(SynastryKey.profileSheet))
          .read<CreateSynastryProfileBloc>();
      final field = find.byKey(SynastryKey.profileBirthTime);
      expect(tester.widget<TextField>(field).controller!.text, isEmpty);

      const dayPeriods = ['12:00 AM', '12:00 PM', '01:05 PM', '11:59 PM'];
      const times = [
        TimeOfDay(hour: 0, minute: 0),
        TimeOfDay(hour: 12, minute: 0),
        TimeOfDay(hour: 13, minute: 5),
        TimeOfDay(hour: 23, minute: 59),
      ];
      for (final (index, time) in times.indexed) {
        final label = dayPeriods[index];
        form.add(CreateSynastryProfileEvent.birthTimeChanged(time));
        await tester.pump();
        expect(tester.widget<TextField>(field).controller!.text, label);
        expect(form.state.birthTime, time);
      }
      expect(tester.takeException(), isNull);
      if (locale.languageCode == 'vi') {
        await captureUiEvidence(
          tester,
          _captureBoundary,
          screen: 'synastry-profile-sheet',
          state: 'birth-time-am-pm',
          locale: 'vi',
          theme: 'western',
        );
      }
    });
  }

  testWidgets('gender other adds no section and saves without orientation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    CreateSynastryProfile? saved;
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(search.close);
    await tester.pumpWidget(_harness(search, (value, _, _) => saved = value));
    final form = tester
        .element(find.byKey(SynastryKey.profileSheet))
        .read<CreateSynastryProfileBloc>();
    form
      ..add(const CreateSynastryProfileEvent.nameChanged('Anjali'))
      ..add(
        const CreateSynastryProfileEvent.genderChanged(
          SynastryProfileGender.male,
        ),
      )
      ..add(CreateSynastryProfileEvent.birthDateChanged(DateTime(1994, 3, 2)))
      ..add(
        const CreateSynastryProfileEvent.birthTimeChanged(
          TimeOfDay(hour: 7, minute: 30),
        ),
      )
      ..add(
        const CreateSynastryProfileEvent.placeSelected(
          BirthPlaceEntity(
            placeId: 7,
            displayName: 'Paris, France',
            latitude: 48.8566,
            longitude: 2.3522,
            city: 'Paris',
            country: 'France',
            timezone: 'Europe/Paris',
          ),
        ),
      );
    await tester.pump();
    final dateTop = tester
        .getTopLeft(find.byKey(SynastryKey.profileBirthDate))
        .dy;
    await tester.tap(find.byKey(SynastryKey.intent('other')));
    await tester.pump();
    expect(
      tester.getTopLeft(find.byKey(SynastryKey.profileBirthDate)).dy,
      dateTop,
      reason: 'Selecting other must not reveal an orientation section',
    );
    await tester.ensureVisible(find.byKey(SynastryKey.saveProfile));
    await tester.tap(find.byKey(SynastryKey.saveProfile));
    expect(saved?.gender, SynastryProfileGender.other);
    expect(saved?.name, 'Anjali');
    expect(tester.takeException(), isNull);
  });

  testWidgets('requires complete birthplace and time before saving a profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    CreateSynastryProfile? saved;
    SynastryRelationshipIntent? savedIntent;
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(search.close);
    await tester.pumpWidget(
      _harness(search, (value, intent, _) {
        saved = value;
        savedIntent = intent;
      }),
    );

    expect(
      tester.widget<InkWell>(find.byKey(SynastryKey.saveProfile)).onTap,
      isNull,
    );
    await tester.enterText(find.byKey(SynastryKey.profileName), 'Anjali');
    await tester.enterText(find.byKey(SynastryKey.profileBirthCity), 'Paris');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.tap(find.byKey(SynastryKey.addressResult(7)));
    await tester.pump();
    tester.testTextInput.hide();
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(SynastryKey.intent(SynastryProfileGender.female.name)),
    );
    expect(
      tester.widget<InkWell>(find.byKey(SynastryKey.saveProfile)).onTap,
      isNull,
    );

    await tester.tap(
      find.byKey(SynastryKey.intent(SynastryProfileGender.female.name)),
    );
    // The date/time pickers open sheets that read the global `l10n` helper,
    // which resolves through the app router this harness does not mount, so
    // the values are set on the form's own BLoC instead of through them.
    tester
        .element(find.byKey(SynastryKey.profileSheet))
        .read<CreateSynastryProfileBloc>()
      ..add(CreateSynastryProfileEvent.birthDateChanged(DateTime(1994, 3, 2)))
      ..add(
        const CreateSynastryProfileEvent.birthTimeChanged(
          TimeOfDay(hour: 7, minute: 30),
        ),
      );
    await tester.pump();

    await tester.ensureVisible(find.byKey(SynastryKey.saveProfile));
    await tester.tap(find.byKey(SynastryKey.saveProfile));

    // Saving still sends the reading, and the sheet no longer asks for its
    // goal, so it supplies the default rather than blocking the save.
    expect(
      find.byKey(
        SynastryKey.profileIntent(SynastryRelationshipIntent.love.name),
      ),
      findsNothing,
    );
    expect(savedIntent, SynastryRelationshipIntent.love);
    expect(saved?.timezone, 'Europe/Paris');
    expect(saved?.latitude, 48.8566);
    expect(saved?.longitude, 2.3522);
    // No mode was selected on the workflow bloc, so the sheet falls back to
    // its default (western), same as the rest of the flow.
    expect(saved?.astrologyMode, AstrologyMode.western);
  });

  testWidgets(
    'supplies the workflow tab\'s selected astrology mode when saving',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      CreateSynastryProfile? saved;
      final search = AddressSearchBloc(_BirthPlaces());
      addTearDown(search.close);
      await tester.pumpWidget(
        _harness(search, (value, _, _) {
          saved = value;
        }),
      );

      tester
          .element(find.byKey(SynastryKey.profileSheet))
          .read<SynastryWorkflowBloc>()
          .add(const SynastryWorkflowEvent.modeSelected(AstrologyMode.vedic));
      await tester.pump();

      await tester.enterText(find.byKey(SynastryKey.profileName), 'Anjali');
      await tester.enterText(find.byKey(SynastryKey.profileBirthCity), 'Paris');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      await tester.tap(find.byKey(SynastryKey.addressResult(7)));
      await tester.pump();
      tester.testTextInput.hide();
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(SynastryKey.intent(SynastryProfileGender.female.name)),
      );
      await tester.tap(
        find.byKey(SynastryKey.intent(SynastryProfileGender.female.name)),
      );
      tester
          .element(find.byKey(SynastryKey.profileSheet))
          .read<CreateSynastryProfileBloc>()
        ..add(CreateSynastryProfileEvent.birthDateChanged(DateTime(1994, 3, 2)))
        ..add(
          const CreateSynastryProfileEvent.birthTimeChanged(
            TimeOfDay(hour: 7, minute: 30),
          ),
        );
      await tester.pump();

      await tester.ensureVisible(find.byKey(SynastryKey.saveProfile));
      await tester.tap(find.byKey(SynastryKey.saveProfile));

      expect(saved?.astrologyMode, AstrologyMode.vedic);
    },
  );

  testWidgets('labels every field with its own compact copy', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(search.close);
    await tester.pumpWidget(_harness(search, (_, _, _) {}));

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(SynastryKey.profileSheet)),
    )!;

    // F-02a heads the sheet with its own title and explains why the birth
    // details must be exact.
    expect(find.text(l10n.synastrySheetTitle), findsOneWidget);
    expect(find.text(l10n.synastrySheetSubtitle), findsOneWidget);

    // The date and time rows are compact field labels, not the decorative
    // onboarding card titles they used to borrow.
    expect(find.text(l10n.synastryBirthDateLabel), findsOneWidget);
    expect(find.text(l10n.synastryBirthTimeLabel), findsOneWidget);
    expect(find.text(l10n.onboardingBirthDateCardTitle), findsNothing);
    expect(find.text(l10n.onboardingBirthTimePickerTitle), findsNothing);

    // "Synastry" names the Chart tab's card; it labels neither the sheet
    // nor its reading-window dropdown.
    expect(find.text(l10n.chartSynastryTitle), findsNothing);
    // Saving also sends the reading, so the CTA says what it does next
    // rather than "save".
    expect(find.text(l10n.synastryViewLabel), findsOneWidget);
    // The goal is no longer asked for, so its label is gone with its chips.
    expect(find.text(l10n.synastryIntentLabel), findsNothing);
  });

  testWidgets('the date and time rows are input fields, as in F-02a', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(search.close);
    await tester.pumpWidget(_harness(search, (_, _, _) {}));

    for (final key in [
      SynastryKey.profileBirthDate,
      SynastryKey.profileBirthTime,
    ]) {
      final field = tester.widget<TextField>(find.byKey(key));
      expect(
        field.readOnly,
        isTrue,
        reason: 'the value comes from a picker, not the keyboard',
      );
      expect(field.decoration?.suffixIcon, isNotNull);
    }
  });

  testWidgets('spaces fields the way F-02a does', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(search.close);
    await tester.pumpWidget(_harness(search, (_, _, _) {}));

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(SynastryKey.profileSheet)),
    )!;

    // Figma's sheet leaves 6pt between a label and its control, and 20pt
    // between one field group and the next.
    final dateLabel = tester.getRect(find.text(l10n.synastryBirthDateLabel));
    final dateField = tester.getRect(find.byKey(SynastryKey.profileBirthDate));
    expect((dateField.top - dateLabel.bottom).round(), 6);

    final timeLabel = tester.getRect(find.text(l10n.synastryBirthTimeLabel));
    expect((timeLabel.top - dateField.bottom).round(), 20);
  });

  testWidgets('selects the window in the same sheet below the birthplace', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SynastryWindowPreset? selected;
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(search.close);
    await tester.pumpWidget(
      _harness(search, (_, _, preset) => selected = preset),
    );
    expect(find.byKey(SynastryKey.profileRange), findsOneWidget);
    await tester.tap(find.byKey(SynastryKey.profileRange));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SynastryKey.rangeDropdown));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(SynastryKey.profileName), 'Anjali');
    await tester.enterText(find.byKey(SynastryKey.profileBirthCity), 'Paris');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.tap(find.byKey(SynastryKey.addressResult(7)));
    tester.testTextInput.hide();
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(SynastryKey.intent(SynastryProfileGender.female.name)),
    );
    await tester.tap(
      find.byKey(SynastryKey.intent(SynastryProfileGender.female.name)),
    );
    // Birth date/time and the goal are set on the form's own BLoC: their
    // pickers read the global `l10n` helper, which resolves through the app
    // router this harness does not mount.
    tester
        .element(find.byKey(SynastryKey.profileSheet))
        .read<CreateSynastryProfileBloc>()
      ..add(CreateSynastryProfileEvent.birthDateChanged(DateTime(1994, 3, 2)))
      ..add(
        const CreateSynastryProfileEvent.birthTimeChanged(
          TimeOfDay(hour: 7, minute: 30),
        ),
      )
      ..add(
        const CreateSynastryProfileEvent.intentChanged(
          SynastryRelationshipIntent.love,
        ),
      );
    await tester.pump();
    await tester.ensureVisible(find.byKey(SynastryKey.saveProfile));
    await tester.tap(find.byKey(SynastryKey.saveProfile));
    expect(selected, SynastryWindowPreset.sevenYears);
  });
}

Widget _harness(
  AddressSearchBloc search,
  void Function(
    CreateSynastryProfile,
    SynastryRelationshipIntent,
    SynastryWindowPreset,
  )
  onSave, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (_, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        alwaysUse24HourFormat: true,
        textScaler: TextScaler.linear(textScale),
      ),
      child: RepaintBoundary(key: _captureBoundary, child: child),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    // The sheet listens to `SynastryWorkflowBloc` for the save outcome, so it
    // needs one in scope even though these tests drive the form alone.
    home: MultiBlocProvider(
      providers: [
        BlocProvider<AddressSearchBloc>.value(value: search),
        BlocProvider<SynastryWorkflowBloc>(
          create: (_) => SynastryWorkflowBloc(_InertSynastryRepository()),
        ),
      ],
      child: Scaffold(
        // These tests drive every field themselves, so the debug autofill
        // would make the form valid before they touch it.
        body: SynastryProfileSheet(onSave: onSave, autofillInDebug: false),
      ),
    ),
  ),
);

final _cityResults = [
  for (var id = 7; id <= 13; id++)
    BirthPlaceEntity(
      placeId: id,
      displayName: 'Paris $id, France',
      latitude: 48.8566,
      longitude: 2.3522,
      city: 'Paris $id',
      country: 'France',
      timezone: 'Europe/Paris',
    ),
];

final class _DelayedBirthPlaces implements IBirthPlaceRepository {
  final response = Completer<List<BirthPlaceEntity>>();

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) => response.future;
}

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => [
    const BirthPlaceEntity(
      placeId: 7,
      displayName: 'Paris, France',
      latitude: 48.8566,
      longitude: 2.3522,
      city: 'Paris',
      country: 'France',
      timezone: 'Europe/Paris',
    ),
  ];
}

/// The sheet never reaches the repository in these tests — it reports its
/// result through `onSave`, and the workflow bloc is only present so the
/// sheet's listener can resolve.
final class _InertSynastryRepository implements ISynastryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
