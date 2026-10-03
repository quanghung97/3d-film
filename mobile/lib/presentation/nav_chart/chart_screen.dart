import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/access_mode.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/chart_feature_card.dart';
import 'package:lifelight/presentation/nav_chart/widgets/chart_rectification_card.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_tabs.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/chart_life_map_section.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';

/// The Chart tab (Figma `2174:27215` for Life Map access, `2174:27439` for
/// Journal access): the reader's chart houses and Life Aspects readings, and
/// the entry points into Rectification and Synastry.
///
/// A reader without a birth time has no chart yet, so only the entry cards
/// show, under a line asking for one.
class ChartScreen extends StatelessWidget {
  const ChartScreen({
    required this.deepDiveBlocs,
    required this.currentDomainNotifier,
    required this.createRectificationEntry,
    required this.createLifeMapChart,
    required this.onSynastryTap,
    super.key,
  });

  /// One reading per Life Aspect, owned by the home shell so a reading
  /// survives switching tabs.
  final Map<InterpretationDomain, InterpretationDeepDiveBloc> deepDiveBlocs;

  /// The Life Aspect whose reading is showing.
  final ValueNotifier<InterpretationDomain> currentDomainNotifier;

  /// Builds the cubit the Rectification card owns, forwarded from the home
  /// composition boundary.
  final RectificationEntryCubit Function() createRectificationEntry;

  /// Builds the chart reader owned by the Life Map section.
  final LifeMapChartBloc Function() createLifeMapChart;

  /// Opens Synastry; the shell owns the workflow it runs on.
  final VoidCallback onSynastryTap;

  void _onLifeAspectChanged(
    BuildContext context,
    InterpretationDomain domain, {
    bool isRetry = false,
  }) {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      AppToast.error(
        message: AppLocalizations.of(context)!.userNotAuthenticated,
      );
      return;
    }
    deepDiveBlocs[domain]!.add(
      InterpretationDeepDiveEvent.started(user: user, isRetry: isRetry),
    );
    currentDomainNotifier.value = domain;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Column(
      children: [
        //* Header Section: the tab's title and subtitle.
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: AppBarWrapper(
            key: ChartKey.header,
            hasLeading: false,
            // Figma `top-bar` `2174:27236`: 16pt above and below the title.
            padding: EdgeInsets.symmetric(vertical: 16.h),
            title: l10n.chartTitle,
            description: l10n.chartSubtitle,
            titleStyle: body.text1Intrinsic.medium.copyWith(
              color: colors.text.base.white,
            ),
            descriptionStyle: body.text4Normal140.fontNormal.copyWith(
              color: colors.text.base.white,
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<AuthBloc, AuthState>(
            buildWhen: (previous, current) =>
                previous.user?.accessMode != current.user?.accessMode,
            builder: (context, state) {
              final hasLifeMap =
                  (state.user?.accessMode ?? AccessMode.journal).isLifeMap;

              return SingleChildScrollView(
                key: ChartKey.screen,
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 56.h),
                child: Column(
                  children: [
                    //* Life Map Section: ribbon and the twelve chart houses.
                    if (hasLifeMap)
                      ChartLifeMapSection(createChartBloc: createLifeMapChart),
                    //* Entry Cards Section: Rectification and Synastry.
                    _EntryCards(
                      hasLifeMap: hasLifeMap,
                      createRectificationEntry: createRectificationEntry,
                      onSynastryTap: onSynastryTap,
                    ),
                    Assets.images.chart.imageChartOrnament.image(
                      key: ChartKey.ornament,
                      width: 165.r,
                      height: 50.r,
                      excludeFromSemantics: true,
                    ),
                    //* Life Aspects Section: per-domain reading tabs.
                    if (hasLifeMap) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: Text(
                          l10n.chartLifeAspectsTitle,
                          key: ChartKey.lifeAspectsTitle,
                          textAlign: TextAlign.center,
                          style: body.text2Intrinsic.copyWith(
                            color: colors.text.base.white,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: ValueListenableBuilder(
                          valueListenable: currentDomainNotifier,
                          builder: (context, domain, _) => ChartLifeAspectTabs(
                            currentDomain: domain,
                            onTabChanged: (domain) =>
                                _onLifeAspectChanged(context, domain),
                          ),
                        ),
                      ),
                      ValueListenableBuilder(
                        valueListenable: currentDomainNotifier,
                        builder: (context, domain, _) => ChartLifeAspectContent(
                          interpretationDeepDiveBloc: deepDiveBlocs[domain]!,
                          onRetry: () => _onLifeAspectChanged(
                            context,
                            domain,
                            isRetry: true,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The access-mode hint over the Rectification card, then the Synastry card
/// (Figma `Frame 1000004521`).
class _EntryCards extends StatelessWidget {
  const _EntryCards({
    required this.hasLifeMap,
    required this.createRectificationEntry,
    required this.onSynastryTap,
  });

  final bool hasLifeMap;
  final RectificationEntryCubit Function() createRectificationEntry;
  final VoidCallback onSynastryTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        children: [
          Text(
            hasLifeMap
                ? l10n.chartRectificationHint
                : l10n.chartRectificationRequiredHint,
            key: ChartKey.rectificationHint,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text5Intrinsic128.copyWith(
              color: colors.text.base.whiteSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          ChartRectificationCard(createEntry: createRectificationEntry),
          SizedBox(height: 16.h),
          ChartFeatureCard(
            key: ChartKey.synastryCard,
            titleKey: ChartKey.synastryCardTitle,
            subtitleKey: ChartKey.synastryCardSubtitle,
            title: l10n.chartSynastryTitle,
            subtitle: l10n.chartSynastrySubtitle,
            // Figma `image 194`: the cupid overhangs the card's bottom edge
            // before `CardBg` clips it.
            artwork: Positioned(
              top: 3.r,
              right: 3.r,
              child: Assets.images.chart.imageChartSynastryCupid.image(
                width: 111.r,
                height: 99.r,
                excludeFromSemantics: true,
              ),
            ),
            onTap: onSynastryTap,
          ),
        ],
      ),
    );
  }
}
