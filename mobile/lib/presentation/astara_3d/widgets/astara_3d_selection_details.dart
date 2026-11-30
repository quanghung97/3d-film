import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';
import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/common/display/nakshatra_display.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/partner_chart_options.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_layers.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_constellations.dart';

/// Compact source-fact card for the currently selected chart entity.
class Astara3dSelectionDetails extends StatelessWidget {
  const Astara3dSelectionDetails({
    required this.chart,
    required this.targetId,
    this.transitResult,
    this.showDasha = true,
    this.referenceDay,
    this.showTitle = true,
    super.key,
  });

  final Astara3dChart chart;
  final String? targetId;
  final PlanetTransitResult? transitResult;
  final bool showDasha;
  final DateTime? referenceDay;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;
    final selection = _selectionForTarget(
      chart,
      targetId,
      l10n,
      transitResult: transitResult,
      showDasha: showDasha,
      referenceDay: referenceDay,
    );
    if (selection == null || (!showTitle && selection.facts.isEmpty)) {
      return const SizedBox.shrink();
    }

    final colors = context.appColors;
    final typography = context.textTheme;
    final textShadow = [
      Shadow(
        color: Colors.black.withValues(alpha: 0.9),
        blurRadius: 8.r,
        offset: Offset(0, 1.r),
      ),
    ];
    return Column(
      key: Astara3dKey.selectionDetails,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTitle) ...[
          Text(
            selection.title,
            key: Astara3dKey.selectionTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: typography.body.text4Medium.copyWith(
              color: colors.text.yellow.primary,
              shadows: textShadow,
            ),
          ),
        ],
        if (showTitle && selection.facts.isNotEmpty) ...[
          SizedBox(height: AppSpacing.xs),
        ],
        if (selection.facts.isNotEmpty) ...[
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              for (final fact in selection.facts)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${fact.label} ',
                        style: typography.body.text5Intrinsic.copyWith(
                          color: colors.text.onOverlaySecondary,
                        ),
                      ),
                      TextSpan(
                        text: fact.value,
                        style: typography.body.text4Intrinsic.copyWith(
                          color: colors.text.base.white,
                        ),
                      ),
                    ],
                  ),
                  key: Astara3dKey.selectionFact(fact.id),
                  style: typography.body.text4Intrinsic.copyWith(
                    shadows: textShadow,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

typedef _Selection = ({String title, List<_SelectionFact> facts});
typedef _SelectionFact = ({String id, String label, String value});

_Selection? _selectionForTarget(
  Astara3dChart chart,
  String? targetId,
  AppLocalizations l10n, {
  PlanetTransitResult? transitResult,
  bool showDasha = true,
  DateTime? referenceDay,
}) {
  if (targetId == null) return null;

  if (targetId.startsWith('nakshatra-')) {
    final index = int.tryParse(targetId.substring('nakshatra-'.length));
    if (index == null ||
        index < 0 ||
        index >= Astara3dNakshatraConstellations.patterns.length) {
      return null;
    }
    final pattern = Astara3dNakshatraConstellations.patterns[index];
    final displayName = pattern.name.nakshatraDisplayName(l10n);
    final facts = <_SelectionFact>[];
    if (chart.mode == AstrologyMode.vedic) {
      final natalPlanets = chart.bodies
          .where(
            (body) =>
                body.lunarMansion?.nakshatraDisplayName(l10n) == displayName &&
                body.planet != AstrologyPlanet.unknown,
          )
          .map((body) => body.planet.displayName(l10n, mode: chart.mode))
          .join(', ');
      _addFact(facts, 'natalPlanets', l10n.threeDNatal, natalPlanets);

      if (transitResult?.status == PlanetTransitResultStatus.approximate) {
        final transitPlanets = transitResult!.positions
            .where(
              (position) =>
                  (position.longitudeDegrees /
                          Astara3dNakshatraConstellations.spanDegrees)
                      .floor() ==
                  index,
            )
            .map(
              (position) => position.planet.displayName(l10n, mode: chart.mode),
            )
            .join(', ');
        _addFact(
          facts,
          'transitPlanets',
          l10n.threeDTransit,
          transitPlanets.isEmpty ? null : '≈ $transitPlanets',
        );
      }
    }
    return (title: displayName, facts: facts);
  }

  for (final transit
      in transitResult?.positions ?? const <PlanetTransitPosition>[]) {
    if (transitResult?.status != PlanetTransitResultStatus.approximate) {
      continue;
    }
    if ('transit-${transit.planet.wireValue.toLowerCase()}' != targetId) {
      continue;
    }
    final longitude = transit.longitudeDegrees;
    final sign = ZodiacSign.values[(longitude / 30).floor()];
    final planetName = transit.planet.displayName(l10n, mode: chart.mode);
    final signName = sign.displayName(l10n, mode: chart.mode);
    final facts = <_SelectionFact>[
      (id: 'sign', label: l10n.planetDetailSign, value: signName),
      (
        id: 'degree',
        label: l10n.planetDetailDegree,
        value: '${(longitude % 30).toStringAsFixed(2)}°',
      ),
    ];
    if (transit.retrograde != null) {
      facts.add((
        id: 'motion',
        label: l10n.planetDetailStatus,
        value: transit.retrograde!
            ? l10n.houseDetailRetrograde
            : l10n.houseDetailDirect,
      ));
    }
    if (chart.mode == AstrologyMode.vedic) {
      final nakshatraIndex =
          (longitude / Astara3dNakshatraConstellations.spanDegrees)
              .floor()
              .clamp(0, 26);
      final nakshatra = Astara3dNakshatraConstellations
          .patterns[nakshatraIndex]
          .name
          .nakshatraDisplayName(l10n);
      final pada =
          ((longitude % Astara3dNakshatraConstellations.spanDegrees) /
                  Astara3dNakshatraConstellations.padaSpanDegrees)
              .floor() +
          1;
      facts.add((
        id: 'mansion',
        label: l10n.planetDetailNakshatra,
        value: nakshatra,
      ));
      facts.add((
        id: 'quarter',
        label: l10n.planetDetailPada,
        value: pada.toString(),
      ));
    }
    if (transitResult?.status == PlanetTransitResultStatus.approximate) {
      facts.add((
        id: 'accuracy',
        label: l10n.planetDetailStatus,
        value: l10n.threeDTransitApproximate,
      ));
    }
    _addLayerFacts(
      facts,
      chart,
      targetId,
      l10n,
      transitResult,
      showDasha,
      referenceDay,
    );
    return (title: '$planetName · ${l10n.threeDTransit}', facts: facts);
  }

  for (final body in chart.bodies) {
    if (body.id != targetId || body.planet == AstrologyPlanet.unknown) {
      continue;
    }
    final facts = <_SelectionFact>[];
    final signName = body.sign.displayNameOrNull(l10n, mode: chart.mode);
    if (signName != null) {
      facts.add((id: 'sign', label: l10n.planetDetailSign, value: signName));
    }
    _addFact(facts, 'degree', l10n.planetDetailDegree, body.degree);
    if (chart.birthTimeVerified && body.houseNumber != null) {
      facts.add((
        id: 'house',
        label: l10n.planetDetailHouse,
        value: body.houseNumber.toString(),
      ));
    }
    final motionLabel = switch (body.motion) {
      PartnerChartPlanetMotion.direct => l10n.houseDetailDirect,
      PartnerChartPlanetMotion.retrograde => l10n.houseDetailRetrograde,
      null => null,
    };
    _addFact(facts, 'motion', l10n.planetDetailStatus, motionLabel);
    final mansion = body.lunarMansion;
    _addFact(
      facts,
      'mansion',
      chart.mode == AstrologyMode.vedic
          ? l10n.planetDetailNakshatra
          : l10n.planetDetailLunarMansion,
      mansion == null || chart.mode != AstrologyMode.vedic
          ? mansion
          : mansion.nakshatraDisplayName(l10n),
    );
    if (body.lunarMansionQuarter != null) {
      facts.add((
        id: 'quarter',
        label: chart.mode == AstrologyMode.vedic
            ? l10n.planetDetailPada
            : l10n.planetDetailQuarter,
        value: body.lunarMansionQuarter.toString(),
      ));
    }
    _addLayerFacts(
      facts,
      chart,
      targetId,
      l10n,
      transitResult,
      showDasha,
      referenceDay,
    );
    return (
      title: body.planet.displayName(l10n, mode: chart.mode),
      facts: facts,
    );
  }

  if (chart.birthTimeVerified) {
    for (final house in chart.houses) {
      if (house.id != targetId) continue;
      final facts = <_SelectionFact>[];
      final signName = house.sign.displayNameOrNull(l10n, mode: chart.mode);
      if (signName != null) {
        facts.add((
          id: 'sign',
          label: l10n.houseDetailZodiacLabel,
          value: signName,
        ));
      }
      final planetNames = house.planets
          .where((planet) => planet != AstrologyPlanet.unknown)
          .map((planet) => planet.displayName(l10n, mode: chart.mode))
          .join(', ');
      if (planetNames.isNotEmpty) {
        facts.add((
          id: 'planets',
          label: l10n.houseDetailPlanets,
          value: planetNames,
        ));
      }
      return (title: l10n.lifeMapHouseNumber(house.number), facts: facts);
    }
  }

  if (chart.birthTimeVerified) {
    for (final aspect in chart.aspects) {
      if (aspect.id != targetId ||
          aspect.sourcePlanet == AstrologyPlanet.unknown) {
        continue;
      }
      final planet = aspect.sourcePlanet.displayName(l10n, mode: chart.mode);
      final house = l10n.lifeMapHouseNumber(aspect.targetHouseNumber);
      return (title: l10n.threeDFilmAspect(planet, house), facts: const []);
    }
  }

  for (final sign in ZodiacSign.values.take(12)) {
    if (targetId != 'sign-${sign.name}' &&
        targetId != 'sign-${sign.name.toLowerCase()}') {
      continue;
    }
    final bodies = chart.bodies
        .where(
          (body) => body.sign == sign && body.planet != AstrologyPlanet.unknown,
        )
        .map((body) => body.planet.displayName(l10n, mode: chart.mode))
        .join(', ');
    final houses = chart.houses
        .where((house) => chart.birthTimeVerified && house.sign == sign)
        .map((house) => house.number.toString())
        .join(', ');
    final facts = <_SelectionFact>[];
    _addFact(facts, 'planets', l10n.houseDetailPlanets, bodies);
    _addFact(facts, 'houses', l10n.planetDetailHouse, houses);
    return (title: sign.displayName(l10n, mode: chart.mode), facts: facts);
  }

  final ascendantSign = chart.ascendantSign;
  if (chart.birthTimeVerified &&
      targetId == 'ascendant' &&
      ascendantSign != null &&
      ascendantSign != ZodiacSign.unknown) {
    final sign = ascendantSign.displayName(l10n, mode: chart.mode);
    return (
      title: l10n.rectificationQaResultAscendantLabel(sign),
      facts: [(id: 'sign', label: l10n.planetDetailSign, value: sign)],
    );
  }

  return null;
}

void _addLayerFacts(
  List<_SelectionFact> facts,
  Astara3dChart chart,
  String targetId,
  AppLocalizations l10n,
  PlanetTransitResult? transits,
  bool showDasha,
  DateTime? referenceDay,
) {
  final layers = Astara3dLayers.resolve(
    chart: chart,
    at: referenceDay ?? transits?.evaluatedAtUtc ?? DateTime.now().toUtc(),
    transits: transits,
    selectedTargetId: targetId,
  );
  if (showDasha && targetId.startsWith('planet-')) {
    final periods = layers.dasha
        .where(
          (entry) =>
              'planet-${entry.planet.wireValue.toLowerCase()}' == targetId,
        )
        .map(
          (entry) =>
              l10n.homeTransitChartTier(chart.mode.name, entry.tier.name),
        )
        .join(' · ');
    _addFact(facts, 'dasha', l10n.homeTransitOrbitDetailPeriod, periods);
  }
  final isNatal = targetId.startsWith('planet-');
  final numberFormat = NumberFormat('0.00', l10n.localeName);
  final conjunctions = layers.visibleConjunctions
      .map((event) {
        final counterpart = isNatal ? event.transitPlanet : event.natalPlanet;
        final layer = isNatal ? l10n.threeDTransit : l10n.threeDNatal;
        return '${counterpart.displayName(l10n, mode: chart.mode)} ($layer) · '
            '≈ ${numberFormat.format(event.separationDegrees)}°';
      })
      .join(', ');
  _addFact(
    facts,
    'conjunctions',
    l10n.synastryFeaturePlanetaryConjunctions,
    conjunctions,
  );
}

void _addFact(
  List<_SelectionFact> facts,
  String id,
  String label,
  String? value,
) {
  final trimmedValue = value?.trim();
  if (trimmedValue == null || trimmedValue.isEmpty) return;
  facts.add((id: id, label: label, value: trimmedValue));
}
