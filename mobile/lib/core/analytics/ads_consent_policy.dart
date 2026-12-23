abstract final class AdsConsentPolicy {
  static const _regulated = {
    'AT',
    'AUT',
    'BE',
    'BEL',
    'BG',
    'BGR',
    'HR',
    'HRV',
    'CY',
    'CYP',
    'CZ',
    'CZE',
    'DK',
    'DNK',
    'EE',
    'EST',
    'FI',
    'FIN',
    'FR',
    'FRA',
    'DE',
    'DEU',
    'GR',
    'GRC',
    'HU',
    'HUN',
    'IE',
    'IRL',
    'IT',
    'ITA',
    'LV',
    'LVA',
    'LT',
    'LTU',
    'LU',
    'LUX',
    'MT',
    'MLT',
    'NL',
    'NLD',
    'PL',
    'POL',
    'PT',
    'PRT',
    'RO',
    'ROU',
    'SK',
    'SVK',
    'SI',
    'SVN',
    'ES',
    'ESP',
    'SE',
    'SWE',
    'IS',
    'ISL',
    'LI',
    'LIE',
    'NO',
    'NOR',
    'GB',
    'GBR',
    'CH',
    'CHE',
    'UK',
  };

  static bool hasKnownCountry(String? country) {
    final code = country?.trim().toUpperCase() ?? '';
    return RegExp(r'^[A-Z]{2,3}$').hasMatch(code) &&
        !const {'ZZ', 'ZZZ', 'XX', 'XXX'}.contains(code);
  }

  /// Unknown storefronts remain closed by [allows] without prompting.
  static bool requiresChoice(String? country) =>
      _regulated.contains(country?.trim().toUpperCase());

  static bool allows(String? country, bool? decision) =>
      decision ?? (hasKnownCountry(country) && !requiresChoice(country));
}
