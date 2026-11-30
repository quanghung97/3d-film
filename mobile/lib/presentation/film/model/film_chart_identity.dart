import 'package:astara/domain/auth/entities/user_entity.dart';

/// Inputs that determine which authenticated chart Film may display.
typedef FilmChartIdentity = ({
  String? userId,
  String? mode,
  DateTime? birthDate,
  String? birthCity,
  String? birthTimezone,
  double? birthLatitude,
  double? birthLongitude,
  int? birthHour,
  int? birthMinute,
  bool birthTimeVerified,
});

/// Builds the chart identity used to recreate Film when its source changes.
FilmChartIdentity filmChartIdentity(UserEntity? user) => (
  userId: user?.id,
  mode: user?.astrologyMode.wireValue,
  birthDate: user?.birthDate,
  birthCity: user?.birthCity,
  birthTimezone: user?.birthTimezone,
  birthLatitude: user?.birthLatitude,
  birthLongitude: user?.birthLongitude,
  birthHour: user?.birthHour,
  birthMinute: user?.birthMinute,
  birthTimeVerified: user?.hasVerifiedBirthTime ?? false,
);
