import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/display/astrology_house_display.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/life_map_basic_info_context.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/life_map_house_detail_content.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/life_map_priest_question.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_basic_info_description.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_house_detail_cards.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_house_detail_header.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_house_detail_planets.dart';

class LifeMapHouseDetailScreen extends StatefulWidget {
  const LifeMapHouseDetailScreen({required this.detail, super.key});

  final LifeMapHouseDetail detail;

  @override
  State<LifeMapHouseDetailScreen> createState() =>
      _LifeMapHouseDetailScreenState();
}

class _LifeMapHouseDetailScreenState extends State<LifeMapHouseDetailScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<LifeMapBasicInfoCubit>().loadHouseDetail(
      mode: widget.detail.mode,
      language: lifeMapBasicInfoLanguage(context),
    );
  }

  @override
  void didUpdateWidget(covariant LifeMapHouseDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detail.mode != widget.detail.mode) {
      context.read<LifeMapBasicInfoCubit>().loadHouseDetail(
        mode: widget.detail.mode,
        language: lifeMapBasicInfoLanguage(context),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      key: ChartKey.houseDetail,
      title: detail.title(l10n),
      appBarContentPadding: const EdgeInsets.symmetric(vertical: 16),
      // ignore: avoid_redundant_argument_values
      hasAppBar: true,
      titleTextStyle: context.textTheme.body.text2Intrinsic.medium.copyWith(
        color: context.appColors.text.base.white,
      ),
      onBack: () =>
          context.canPop() ? context.pop() : context.go(Routes.lifeMap),
      body: SingleChildScrollView(
        key: ChartKey.houseDetailScroll,
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //* House introduction Section: Theme and actual chart sign.
                LifeMapHouseDetailHeader(
                  detail: detail,
                  subtitle: l10n.houseDetailSubtitle(
                    detail.number?.toString() ?? '',
                  ),
                ),
                const SizedBox(height: 24),
                //* House themes Section: Ornament and localized keyword pills.
                LifeMapHouseThemes(keywords: detail.house.displayName(l10n)),
                if (detail.planets case final planets?
                    when planets.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  LifeMapHouseDetailPlanets(detail: detail),
                ],
                const SizedBox(height: 24),
                //* House prose Section: API house and sign descriptions.
                BlocBuilder<LifeMapBasicInfoCubit, LifeMapBasicInfoState>(
                  buildWhen: (previous, current) =>
                      previous.houses != current.houses ||
                      previous.signs != current.signs,
                  builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LifeMapBasicInfoDescription(
                        kind: LifeMapBasicInfoKind.houses,
                        status: state.houses.status,
                        meaning: state.houses.item(detail.house)?.meaning,
                        textKey: ChartKey.houseMeaning,
                        textAlign: TextAlign.center,
                        textStyle: context.textTheme.body.text4Intrinsic.regular
                            .copyWith(color: context.appColors.text.base.white),
                      ),
                      if (detail.sign != null) ...[
                        const SizedBox(height: 24),
                        LifeMapBasicInfoDescription(
                          kind: LifeMapBasicInfoKind.signs,
                          status: state.signs.status,
                          meaning: state.signs
                              .item(detail.sign ?? ZodiacSign.unknown)
                              ?.meaning,
                          textKey: ChartKey.zodiacMeaning,
                          textAlign: TextAlign.center,
                          textStyle: context
                              .textTheme
                              .body
                              .text4Intrinsic
                              .regular
                              .copyWith(
                                color: context.appColors.text.base.white,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                //* Priest consultation Section: Send the selected house question.
                LifeMapHousePriestCard(
                  house: detail.title(l10n),
                  onTap: () => context.go(
                    Routes.conversationDraft,
                    extra: detail.priestQuestion(
                      l10n,
                      description:
                          [
                                context
                                    .read<LifeMapBasicInfoCubit>()
                                    .state
                                    .houses
                                    .item(detail.house)
                                    ?.meaning,
                                context
                                    .read<LifeMapBasicInfoCubit>()
                                    .state
                                    .signs
                                    .item(detail.sign ?? ZodiacSign.unknown)
                                    ?.meaning,
                              ].nonNulls
                              .where((text) => text.trim().isNotEmpty)
                              .join('\n\n'),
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
