import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/l10n/app_localizations_en.dart';
import 'package:lifelight/l10n/app_localizations_vi.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';

void main() {
  final l10n = AppLocalizationsEn();
  final l10nVi = AppLocalizationsVi();

  test('provides localized display names for gender values', () {
    expect(Gender.female.displayName(l10n), 'Female');
    expect(Gender.male.displayName(l10n), 'Male');
    expect(Gender.other.displayName(l10n), 'Other');
    expect(Gender.preferNotToSay.displayName(l10n), 'Preferred not to say');
  });

  test('provides localized display names for orientation values', () {
    expect(
      SexualOrientation.heterosexual.displayName(l10n),
      'Heterosexuality',
    );
    expect(SexualOrientation.homosexual.displayName(l10n), 'Homosexuality');
    expect(SexualOrientation.bisexual.displayName(l10n), 'Bisexuality');
    expect(SexualOrientation.queer.displayName(l10n), 'Queer');
    expect(SexualOrientation.other.displayName(l10n), 'Other');
    expect(
      SexualOrientation.preferNotToSay.displayName(l10n),
      'Prefer not to say',
    );
  });

  test('provides Vietnamese display names for profile values', () {
    expect(Gender.female.displayName(l10nVi), 'Nữ');
    expect(Gender.male.displayName(l10nVi), 'Nam');
    expect(Gender.other.displayName(l10nVi), 'Khác');
    expect(Gender.preferNotToSay.displayName(l10nVi), 'Không muốn nêu');
    expect(SexualOrientation.heterosexual.displayName(l10nVi), 'Dị tính');
    expect(SexualOrientation.homosexual.displayName(l10nVi), 'Đồng tính');
    expect(SexualOrientation.bisexual.displayName(l10nVi), 'Song tính');
    expect(SexualOrientation.queer.displayName(l10nVi), 'Queer');
    expect(SexualOrientation.other.displayName(l10nVi), 'Khác');
    expect(
      SexualOrientation.preferNotToSay.displayName(l10nVi),
      'Không muốn nêu',
    );
  });

  test('provides stable option keys for profile enums', () {
    expect(Gender.male.optionKey, 'male');
    expect(Gender.female.optionKey, 'female');
    expect(Gender.other.optionKey, 'other');
    expect(Gender.preferNotToSay.optionKey, 'prefer_not_to_say');
    expect(SexualOrientation.heterosexual.optionKey, 'heterosexual');
    expect(SexualOrientation.homosexual.optionKey, 'homosexual');
    expect(SexualOrientation.bisexual.optionKey, 'bisexual');
    expect(SexualOrientation.queer.optionKey, 'queer');
    expect(SexualOrientation.other.optionKey, 'other');
    expect(SexualOrientation.preferNotToSay.optionKey, 'prefer_not_to_say');
  });

  test('keeps profile choices optional when a name is present', () {
    const state = OnboardingState(name: 'Linh');

    expect(state.gender, isNull);
    expect(state.sexualOrientation, isNull);
    expect(state.canContinue, isTrue);
  });
}
