import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';

bool _contentEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is Map && b is Map) {
    return a.length == b.length &&
        a.keys.every(
          (key) => b.containsKey(key) && _contentEquals(a[key], b[key]),
        );
  }
  if (a is Iterable && b is Iterable) {
    final left = a.iterator;
    final right = b.iterator;
    while (left.moveNext()) {
      if (!right.moveNext() || !_contentEquals(left.current, right.current)) {
        return false;
      }
    }
    return !right.moveNext();
  }
  return a == b;
}

/// Compares domain content, not object identity or serialized map order.
bool chartContentEquals(PartnerChartResult? a, PartnerChartResult? b) =>
    identical(a, b) || _contentEquals(_chart(a), _chart(b));

/// Period order is meaningful; localized map insertion order is not.
bool lifePeriodsContentEquals(
  List<ChartLifePeriod> a,
  List<ChartLifePeriod> b,
) => identical(a, b) || _contentEquals(a.map(_period), b.map(_period));

Object _period(ChartLifePeriod value) => [
  value.planet,
  value.start,
  value.end,
  value.meaning,
  value.children.map(_period).toList(),
];

Object? _chart(PartnerChartResult? value) {
  if (value == null) return null;
  return [
    value.mode,
    value.isEnrichment,
    _birth(value.birthInfo),
    value.moonLongitude,
    value.lifePeriods.map(_period).toList(),
    switch (value) {
      VedicPartnerChartResult() => [
        _vedicAscendant(value.ascendant),
        value.houses?.map(_vedicHouse).toList(),
        value.dasha == null
            ? null
            : [
                value.dasha!.vimshottariDasha == null
                    ? null
                    : [
                        value.dasha!.vimshottariDasha!.currentDasha,
                        value.dasha!.vimshottariDasha!.mahadashas,
                      ],
              ],
        value.varga?.map(
          (key, positions) => MapEntry(
            key,
            positions.map(
              (planet, position) => MapEntry(planet, [
                position.sign,
                position.signIndex,
                position.houseFromLagna,
              ]),
            ),
          ),
        ),
      ],
      WesternPartnerChartResult() => [
        _westernAscendant(value.ascendant),
        value.houses?.map(_westernHouse).toList(),
        value.period == null
            ? null
            : [
                value.period!.planetaryPeriods == null
                    ? null
                    : [
                        value.period!.planetaryPeriods!.currentPeriod,
                        value.period!.planetaryPeriods!.majorPeriods,
                      ],
              ],
        value.harmonicCharts,
      ],
    },
  ];
}

Object? _birth(PartnerChartBirthInfo? value) => value == null
    ? null
    : [
        value.date,
        value.time,
        value.place,
        value.latitude,
        value.longitude,
        value.timezone,
        value.gender,
      ];

Object? _vedicAscendant(VedicPartnerChartAscendant? value) => value == null
    ? null
    : [
        value.degree,
        value.sign,
        value.nakshatra,
        value.nakshatraLord,
        value.pada,
      ];

Object? _westernAscendant(WesternPartnerChartAscendant? value) => value == null
    ? null
    : [
        value.degree,
        value.sign,
        value.lunarMansion,
        value.mansionLord,
        value.mansionQuarter,
      ];

Object _planet(PartnerChartPlanet value) => [
  value.planet,
  value.sign,
  value.degree,
  value.motion,
  value.speed,
  value.status,
  value.statusCategory,
  value.isCombust,
  value.combustType,
  value.sunDistance,
  switch (value) {
    VedicPartnerChartPlanet() => [
      value.sanskrit,
      value.nakshatra,
      value.nakshatraLord,
      value.pada,
      value.avastha,
      value.isVargottama,
    ],
    WesternPartnerChartPlanet() => [
      value.lunarMansion,
      value.mansionLord,
      value.mansionQuarter,
      value.maturityStage,
      value.isChartConsistent,
    ],
    _ => null,
  },
];

Object _aspect(PartnerChartAspect value) => [
  value.planet,
  value.houseCount,
  value.strength,
];

Object _vedicHouse(VedicPartnerChartHouse value) => [
  value.house,
  value.sanskrit,
  value.meaning,
  value.sign,
  value.houseLord,
  value.planets?.map(_planet).toList(),
  value.aspectedBy?.map(_aspect).toList(),
  value.ascendant,
  value.ascendantSign,
  value.ascendantNakshatra,
  value.ascendantNakshatraLord,
  value.ascendantPada,
];

Object _westernHouse(WesternPartnerChartHouse value) => [
  value.house,
  value.meaning,
  value.sign,
  value.houseLord,
  value.planets?.map(_planet).toList(),
  value.aspectedBy?.map(_aspect).toList(),
  value.ascendant,
  value.ascendantSign,
  value.ascendantMansion,
  value.ascendantMansionLord,
  value.ascendantQuarter,
];
