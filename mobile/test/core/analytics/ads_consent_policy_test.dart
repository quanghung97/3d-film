import 'package:astara/core/analytics/ads_consent_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unresolved and consent regions do not allow collection by default', () {
    for (final country in [null, '', 'DE', 'GBR', 'CHE', 'NOR']) {
      expect(
        AdsConsentPolicy.allows(country, null),
        isFalse,
        reason: '$country',
      );
      expect(
        AdsConsentPolicy.allows(country, true),
        isTrue,
        reason: '$country',
      );
    }
  });

  test('only known EEA, UK and Switzerland storefronts require a prompt', () {
    for (final country in ['DE', ' deU ', 'GBR', 'CHE', 'NOR']) {
      expect(AdsConsentPolicy.requiresChoice(country), isTrue, reason: country);
    }
    for (final country in [null, '', 'ZZ', 'ZZZ', 'XXX', 'VN', 'USA', 'JP']) {
      expect(
        AdsConsentPolicy.requiresChoice(country),
        isFalse,
        reason: '$country',
      );
    }
  });

  test('an explicit refusal overrides an automatic storefront grant', () {
    expect(AdsConsentPolicy.allows('VN', null), isTrue);
    expect(AdsConsentPolicy.allows('USA', false), isFalse);
    expect(AdsConsentPolicy.allows('ZZ', null), isFalse);
  });
}
