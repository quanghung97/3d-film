import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/common/display/nakshatra_display.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:astara/domain/astrology/entities/partner_chart_options.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_chart/life_map_planet_detail/widgets/life_map_planet_detail_background.dart';
import 'package:astara/presentation/nav_chart/life_map_planet_detail/widgets/life_map_planet_detail_cards.dart';
import 'package:astara/presentation/nav_chart/life_map_planet_detail/widgets/life_map_planet_detail_header.dart';
import 'package:astara/presentation/nav_chart/widgets/life_map/life_map_basic_info_context.dart';
import 'package:astara/presentation/nav_chart/widgets/life_map/life_map_priest_question.dart';
import 'package:astara/presentation/nav_chart/widgets/life_map/widgets/life_map_basic_info_description.dart';
import 'package:astara/presentation/nav_chart/widgets/life_map/widgets/life_map_theme_decoration.dart';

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
      background: const LifeMapPlanetDetailBackground(),
      paddingAll: const EdgeInsets.symmetric(horizontal: 20),
      appBarContentPadding: const EdgeInsets.symmetric(vertical: 24),
      titleTextStyle: context.textTheme.body.text2Intrinsic.medium.copyWith(
        color: context.appColors.text.base.white,
      ),
      onBack: () =>
          context.canPop() ? context.pop() : context.go(Routes.lifeMap),
      body: SingleChildScrollView(
        key: ChartKey.planetDetailScroll,
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //* Planet introduction Section: Artwork and localized keyword pills.
                LifeMapPlanetDetailHeader(planet: planet),
                const SizedBox(height: 16),
                //* About planet Section: General meaning from the API catalog.
                LifeMapPlanetDetailCard(
                  title: l10n.planetDetailAbout(name),
                  titleKey: ChartKey.planetAbout,
                  child:
                      BlocBuilder<LifeMapBasicInfoCubit, LifeMapBasicInfoState>(
                        buildWhen: (previous, current) =>
                            previous.planets != current.planets,
                        builder: (context, state) =>
                            LifeMapBasicInfoDescription(
                              kind: LifeMapBasicInfoKind.planets,
                              status: state.planets.status,
                              meaning: state.planets.item(planet)?.meaning,
                              textKey: ChartKey.planetMeaning,
                              textStyle: context
                                  .textTheme
                                  .body
                                  .text4Intrinsic
                                  .regular
                                  .copyWith(
                                    color: context.appColors.text.base.white,
                                  ),
                            ),
                      ),
                ),
                const SizedBox(height: 16),
                //* Placement divider Section: Fading rules and the source star.
                const LifeMapThemeDivider(
                  key: ChartKey.planetDivider,
                  starKey: ChartKey.planetDividerStar,
                ),
                const SizedBox(height: 16),
                //* Your placement Section: Uninterpreted chart facts.
                LifeMapPlanetPlacementsCard(
                  placements: _placements(detail, l10n),
                ),
                const SizedBox(height: 16),
                //* Priest consultation Section: Send the selected planet question.
                LifeMapPlanetPriestCard(
                  planet: name,
                  onTap: () => context.go(
                    Routes.conversationDraft,
                    extra: detail.priestQuestion(
                      l10n,
                      description: context
                          .read<LifeMapBasicInfoCubit>()
                          .state
                          .planets
                          .item(planet)
                          ?.meaning,
                    ),
                  ),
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
          value: text(nakshatra?.nakshatraDisplayName(l10n)),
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
          value: text(lunarMansion?.nakshatraDisplayName(l10n)),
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
