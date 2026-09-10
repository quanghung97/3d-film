import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/l10n/app_localizations_en.dart';
import 'package:lifelight/l10n/app_localizations_vi.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';

void main() {
  final l10n = AppLocalizationsEn();
  final l10nVi = AppLocalizationsVi();

  test('provides localized display names for gender values', () {
    expect(Gender.female.displayName(l10n), 'Female');
    expect(Gender.male.displayName(l10n), 'Male');
    expect(Gender.preferNotToSay.displayName(l10n), 'Preferred not to say');
  });

  test('provides localized display names for orientation values', () {
    expect(
      SexualOrientation.heterosexuality.displayName(l10n),
      'Heterosexuality',
    );
    expect(SexualOrientation.homosexuality.displayName(l10n), 'Homosexuality');
    expect(SexualOrientation.bisexuality.displayName(l10n), 'Bisexuality');
    expect(SexualOrientation.asexuality.displayName(l10n), 'Asexuality');
    expect(
      SexualOrientation.preferNotToSay.displayName(l10n),
      'Prefer not to say',
    );
  });

  test('provides Vietnamese display names for profile values', () {
    expect(Gender.female.displayName(l10nVi), 'Nữ');
    expect(Gender.male.displayName(l10nVi), 'Nam');
    expect(Gender.preferNotToSay.displayName(l10nVi), 'Không muốn nêu');
    expect(SexualOrientation.heterosexuality.displayName(l10nVi), 'Dị tính');
    expect(SexualOrientation.homosexuality.displayName(l10nVi), 'Đồng tính');
    expect(SexualOrientation.bisexuality.displayName(l10nVi), 'Song tính');
    expect(SexualOrientation.asexuality.displayName(l10nVi), 'Vô tính');
    expect(
      SexualOrientation.preferNotToSay.displayName(l10nVi),
      'Không muốn nêu',
    );
  });

  test('maps canonical enum members to API wire values', () {
    expect(Gender.male.toWireValue, 'male');
    expect(Gender.female.toWireValue, 'female');
    expect(Gender.preferNotToSay.toWireValue, 'prefer_not_to_say');
    expect(SexualOrientation.heterosexuality.toWireValue, 'heterosexuality');
    expect(SexualOrientation.homosexuality.toWireValue, 'homosexuality');
    expect(SexualOrientation.bisexuality.toWireValue, 'bisexuality');
    expect(SexualOrientation.asexuality.toWireValue, 'asexuality');
    expect(SexualOrientation.preferNotToSay.toWireValue, 'prefer_not_to_say');
  });
}
