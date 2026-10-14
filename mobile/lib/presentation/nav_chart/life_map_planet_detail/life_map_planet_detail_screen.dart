import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_options.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/life_map_planet_detail/widgets/life_map_planet_detail_cards.dart';
import 'package:lifelight/presentation/nav_chart/life_map_planet_detail/widgets/life_map_planet_detail_header.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/life_map_basic_info_context.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_basic_info_description.dart';

/// One Life Map body: its general keywords and API description, then its
/// placement facts as charted. It never interprets the sign or house.
class LifeMapPlanetDetailScreen extends StatefulWidget {
  const LifeMapPlanetDetailScreen({required this.detail, super.key});

  final LifeMapPlanetDetail detail;

  @override
  State<LifeMapPlanetDetailScreen> createState() =>
      _LifeMapPlanetDetailScreenState();
}

class _LifeMapPlanetDetailScreenState extends State<LifeMapPlanetDetailScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDescription();
  }

  @override
  void didUpdateWidget(covariant LifeMapPlanetDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detail.mode != widget.detail.mode) _loadDescription();
  }

  void _loadDescription() => context.read<LifeMapBasicInfoCubit>().loadPlanets(
    mode: widget.detail.mode,
    language: lifeMapBasicInfoLanguage(context),
  );

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final l10n = AppLocalizations.of(context)!;
    final planet = detail.planet.planet ?? AstrologyPlanet.unknown;
    final name = planet.displayName(l10n, mode: detail.mode);

    return AppScaffold(
      key: ChartKey.planetDetail,
      title: name,
      // ignore: avoid_redundant_argument_values
      hasAppBar: true,
      trailing: const SizedBox(width: 32, height: 48),
      onBack: () =>
          context.canPop() ? context.pop() : context.go(Routes.lifeMap),
      body: SingleChildScrollView(
        key: ChartKey.planetDetailScroll,
        padding: EdgeInsets.only(bottom: AppSpacing.xxl),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LifeMapPlanetDetailHeader(planet: planet),
                SizedBox(height: AppSpacing.xl),
                LifeMapPlanetDetailCard(
                  title: l10n.planetDetailAbout(name),
                  titleKey: ChartKey.planetAbout,
                  surfaceKey: ChartKey.planetAboutSurface,
                  child:
                      BlocBuilder<LifeMapBasicInfoCubit, LifeMapBasicInfoState>(
                        builder: (context, state) =>
                            LifeMapBasicInfoDescription(
                              kind: LifeMapBasicInfoKind.planets,
                              status: state.planets.status,
                              meaning: state.planets.item(planet)?.meaning,
                              textKey: ChartKey.planetMeaning,
                            ),
                      ),
                ),
                SizedBox(height: AppSpacing.lg),
                LifeMapPlanetPlacementsCard(
                  placements: _placements(detail, l10n),
                ),
                SizedBox(height: AppSpacing.xl),
                LifeMapPlanetPriestCard(
                  planet: name,
                  onTap: () => context.go(Routes.conversationList),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The charted facts in display order; each missing value is an em dash.
List<LifeMapPlanetPlacement> _placements(
  LifeMapPlanetDetail detail,
  AppLocalizations l10n,
) {
  final unavailable = l10n.lifeMapChartValueUnavailable;
  final planet = detail.planet;
  String text(String? value) =>
      value == null || value.trim().isEmpty ? unavailable : value;

  return [
    (
      role: 'sign',
      label: l10n.planetDetailSign,
      value:
          planet.sign.displayNameOrNull(l10n, mode: detail.mode) ?? unavailable,
    ),
    (
      role: 'degree',
      label: l10n.planetDetailDegree,
      value: text(planet.degree),
    ),
    (
      role: 'house',
      label: l10n.planetDetailHouse,
      value: text(detail.house?.toString()),
    ),
    ...switch (planet) {
      VedicPartnerChartPlanet(:final nakshatra, :final pada) => [
        (
          role: 'nakshatra',
          label: l10n.planetDetailNakshatra,
          value: text(nakshatra),
        ),
        (
          role: 'pada',
          label: l10n.planetDetailPada,
          value: text(pada?.toString()),
        ),
      ],
      WesternPartnerChartPlanet(:final lunarMansion, :final mansionQuarter) => [
        (
          role: 'lunarMansion',
          label: l10n.planetDetailLunarMansion,
          value: text(lunarMansion),
        ),
        (
          role: 'quarter',
          label: l10n.planetDetailQuarter,
          value: text(mansionQuarter?.toString()),
        ),
      ],
      _ => const <LifeMapPlanetPlacement>[],
    },
    (
      role: 'status',
      label: l10n.planetDetailStatus,
      value: switch (planet.motion) {
        PartnerChartPlanetMotion.direct => l10n.houseDetailDirect,
        PartnerChartPlanetMotion.retrograde => l10n.houseDetailRetrograde,
        null => unavailable,
      },
    ),
  ];
}
