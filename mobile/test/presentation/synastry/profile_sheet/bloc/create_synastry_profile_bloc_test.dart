import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/bloc/create_synastry_profile_bloc.dart';

void main() {
  test('the form no longer asks for a goal and defaults it to love', () async {
    final bloc = CreateSynastryProfileBloc();
    addTearDown(bloc.close);

    bloc
      ..add(const CreateSynastryProfileEvent.nameChanged('Anjali'))
      ..add(
        const CreateSynastryProfileEvent.genderChanged(
          SynastryProfileGender.female,
        ),
      )
      ..add(CreateSynastryProfileEvent.birthDateChanged(DateTime(1994, 3, 2)))
      ..add(
        const CreateSynastryProfileEvent.birthTimeChanged(
          TimeOfDay(hour: 12, minute: 0),
        ),
      )
      ..add(const CreateSynastryProfileEvent.placeSelected(_place));

    final ready = await bloc.stream.firstWhere((state) => state.canSave);

    // The backend still requires a goal; the form supplies it rather than
    // holding the save back for one the sheet no longer offers.
    expect(ready.intent, SynastryRelationshipIntent.love);
  });

  test('builds a complete profile input from form events', () async {
    final bloc = CreateSynastryProfileBloc();
    addTearDown(bloc.close);
    const place = BirthPlaceEntity(
      placeId: 7,
      displayName: 'Paris, France',
      latitude: 48.8566,
      longitude: 2.3522,
      city: 'Paris',
      country: 'France',
      timezone: 'Europe/Paris',
    );

    bloc
      ..add(const CreateSynastryProfileEvent.nameChanged('Anjali'))
      ..add(
        const CreateSynastryProfileEvent.genderChanged(
          SynastryProfileGender.female,
        ),
      )
      ..add(CreateSynastryProfileEvent.birthDateChanged(DateTime(1994, 3, 2)))
      ..add(
        const CreateSynastryProfileEvent.birthTimeChanged(
          TimeOfDay(hour: 12, minute: 0),
        ),
      )
      ..add(const CreateSynastryProfileEvent.placeSelected(place))
      ..add(
        const CreateSynastryProfileEvent.windowChanged(
          SynastryWindowPreset.sevenYears,
        ),
      );

    final state = await bloc.stream.firstWhere(
      (state) =>
          state.canSave && state.window == SynastryWindowPreset.sevenYears,
    );
    final input = state.toInput();

    expect(input, isNotNull);
    expect(input!.name, 'Anjali');
    expect(input.birthDate, '1994-03-02');
    expect(input.birthTime, '12:00:00');
    expect(input.birthCity, 'Paris');
    expect(input.timezone, 'Europe/Paris');
    // The form has no mode of its own; the caller supplies the app's current
    // astrology mode, and omitting it keeps the server's western default.
    expect(input.astrologyMode, AstrologyMode.western);
    expect(
      state.toInput(mode: AstrologyMode.vedic)!.astrologyMode,
      AstrologyMode.vedic,
    );
    expect(input.gender, SynastryProfileGender.female);
    expect(state.window, SynastryWindowPreset.sevenYears);
  });

  test(
    'other gender saves with complete birth data and no additional choice',
    () async {
      final bloc = CreateSynastryProfileBloc();
      addTearDown(bloc.close);
      bloc
        ..add(const CreateSynastryProfileEvent.nameChanged('Anjali'))
        ..add(CreateSynastryProfileEvent.birthDateChanged(DateTime(1994, 3, 2)))
        ..add(
          const CreateSynastryProfileEvent.birthTimeChanged(
            TimeOfDay(hour: 7, minute: 30),
          ),
        )
        ..add(const CreateSynastryProfileEvent.placeSelected(_place));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.canSave, isFalse);
      expect(bloc.state.toInput(), isNull);
      bloc.add(
        const CreateSynastryProfileEvent.genderChanged(
          SynastryProfileGender.other,
        ),
      );
      final state = await bloc.stream.firstWhere((state) => state.canSave);
      expect(state.toInput()?.gender, SynastryProfileGender.other);
      expect(state.copyWith(name: ' ').canSave, isFalse);
      expect(state.copyWith(gender: null).canSave, isFalse);
    },
  );
}

const _place = BirthPlaceEntity(
  placeId: 7,
  displayName: 'Paris, France',
  latitude: 48.8566,
  longitude: 2.3522,
  city: 'Paris',
  country: 'France',
  timezone: 'Europe/Paris',
);
