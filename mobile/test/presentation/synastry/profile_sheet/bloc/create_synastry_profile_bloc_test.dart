import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/bloc/create_synastry_profile_bloc.dart';

void main() {
  test(
    'a profile cannot be saved until a relationship intent is chosen',
    () async {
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

      // Everything else is filled in, so only the missing intent can hold it.
      final withoutIntent = await bloc.stream.firstWhere(
        (state) => state.birthPlace != null,
      );
      expect(withoutIntent.intent, isNull);
      expect(
        withoutIntent.canSave,
        isFalse,
        reason:
            'the reading is sent on save, and the backend requires an intent',
      );

      bloc.add(
        const CreateSynastryProfileEvent.intentChanged(
          SynastryRelationshipIntent.friendship,
        ),
      );
      final ready = await bloc.stream.firstWhere((state) => state.canSave);

      expect(ready.intent, SynastryRelationshipIntent.friendship);
    },
  );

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
        const CreateSynastryProfileEvent.intentChanged(
          SynastryRelationshipIntent.love,
        ),
      )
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
    expect(input.gender, SynastryProfileGender.female);
    expect(input.sexualOrientation, isNull);
    expect(state.window, SynastryWindowPreset.sevenYears);
  });

  test('clears orientation when gender is no longer other', () async {
    final bloc = CreateSynastryProfileBloc();
    addTearDown(bloc.close);

    bloc
      ..add(
        const CreateSynastryProfileEvent.orientationChanged(
          SynastryProfileOrientation.bisexual,
        ),
      )
      ..add(
        const CreateSynastryProfileEvent.genderChanged(
          SynastryProfileGender.other,
        ),
      )
      ..add(
        const CreateSynastryProfileEvent.genderChanged(
          SynastryProfileGender.male,
        ),
      );

    final state = await bloc.stream.firstWhere(
      (state) => state.gender == SynastryProfileGender.male,
    );

    expect(state.orientation, isNull);
  });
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
