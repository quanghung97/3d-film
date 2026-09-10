import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/l10n/app_localizations_en.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('provides localized display names for gender values', () {
    expect(Gender.female.displayName(l10n), 'Female');
    expect(Gender.male.displayName(l10n), 'Male');
    expect(Gender.preferNotToSay.displayName(l10n), 'Preferred not to say');
  });

  test('provides localized display names for orientation values', () {
    expect(SexualOrientation.straight.displayName(l10n), 'Straight');
    expect(SexualOrientation.gayLesbian.displayName(l10n), 'Gay/Lesbian');
    expect(SexualOrientation.bisexual.displayName(l10n), 'Bisexual');
    expect(
      SexualOrientation.preferNotToSay.displayName(l10n),
      'Prefer not to say',
    );
  });
}
