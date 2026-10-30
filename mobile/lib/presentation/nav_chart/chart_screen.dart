import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/app_blur_unlock_viewport.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_chart/chart_screen/widgets/chart_birth_time_required.dart';
import 'package:astara/presentation/nav_chart/widgets/chart_feature_card.dart';
import 'package:astara/presentation/nav_chart/widgets/chart_rectification_card.dart';
import 'package:astara/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content.dart';
import 'package:astara/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_tabs.dart';
import 'package:astara/presentation/nav_chart/widgets/life_cycles/chart_life_cycles_section.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';

/// The Chart tab: planetary life cycles and Life Aspects readings, with
/// entry points into the Life Map, Rectification and Synastry.
///
/// A reader without verified birth time sees rectification in place of readings.
class ChartScreen extends StatefulWidget {
  const ChartScreen({
    required this.deepDiveBlocs,
    required this.currentDomainNotifier,
    required this.createRectificationEntry,
    required this.createLifeMapChart,
    required this.onSynastryTap,
    this.lifeCyclesNow,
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

  /// Builds the chart reader owned by the Life Cycles section.
  final LifeMapChartBloc Function() createLifeMapChart;

  /// Opens Synastry; the shell owns the workflow it runs on.
  final VoidCallback onSynastryTap;

  /// Optional section clock for deterministic cycle journeys.
  final DateTime Function()? lifeCyclesNow;

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen>
    with AutomaticKeepAliveClientMixin<ChartScreen> {
  @override
  bool get wantKeepAlive => true;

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
    widget.currentDomainNotifier.value = domain;
    if (!user.hasVerifiedBirthTime) return;
    widget.deepDiveBlocs[domain]!.add(
      InterpretationDeepDiveEvent.started(user: user, isRetry: isRetry),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;
    return Column(
      children: [
        const _ChartHeader(),
        Expanded(
          child: AppBlurUnlockViewport(
            child: BlocBuilder<AuthBloc, AuthState>(
              buildWhen: (previous, current) =>
                  previous.user?.id != current.user?.id ||
                  previous.user?.language != current.user?.language ||
                  previous.user?.accessMode != current.user?.accessMode ||
                  previous.user?.astrologyMode != current.user?.astrologyMode ||
                  previous.user?.birthDate != current.user?.birthDate ||
                  previous.user?.birthCity != current.user?.birthCity ||
                  previous.user?.birthTimezone != current.user?.birthTimezone ||
                  previous.user?.birthLatitude != current.user?.birthLatitude ||
                  previous.user?.birthLongitude !=
                      current.user?.birthLongitude ||
                  previous.user?.birthHour != current.user?.birthHour ||
                  previous.user?.birthMinute != current.user?.birthMinute,
              builder: (context, state) {
                final hasLifeMap = state.user?.hasVerifiedBirthTime ?? false;

                return SingleChildScrollView(
                  key: ChartKey.screen,
                  padding: EdgeInsets.only(top: 12.h, bottom: 56.h),
                  child: Column(
                    children: [
                      if (hasLifeMap)
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24),
                          child: ChartLifeCyclesSection(
                            key: ValueKey((
                              state.user?.id,
                              state.user?.language,
                              state.user?.astrologyMode,
                              state.user?.birthDate,
                              state.user?.birthCity,
                              state.user?.birthTimezone,
                              state.user?.birthLatitude,
                              state.user?.birthLongitude,
                              state.user?.birthHour,
                              state.user?.birthMinute,
                            )),
                            createChartBloc: widget.createLifeMapChart,
                            now: widget.lifeCyclesNow,
                          ),
                        ),
                      //* Entry Cards Section: Rectification and Synastry.
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _EntryCards(
                          hasLifeMap: hasLifeMap,
                          createRectificationEntry:
                              widget.createRectificationEntry,
                          onSynastryTap: widget.onSynastryTap,
                        ),
                      ),
                      Assets.images.chart.imageChartOrnament.image(
                        key: ChartKey.ornament,
                        width: 165.r,
                        height: 50.r,
                        excludeFromSemantics: true,
                      ),
                      //* Life Aspects Section: per-domain reading tabs.
                      ...[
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
                          padding: EdgeInsets.symmetric(
                            vertical: 16.h,
                            horizontal: 16.w,
                          ),
                          child: ValueListenableBuilder(
                            valueListenable: widget.currentDomainNotifier,
                            builder: (context, domain, _) =>
                                ChartLifeAspectTabs(
                                  currentDomain: domain,
                                  onTabChanged: (domain) =>
                                      _onLifeAspectChanged(context, domain),
                                ),
                          ),
                        ),
                        if (!hasLifeMap)
                          const ChartBirthTimeRequired()
                        else
                          ValueListenableBuilder(
                            valueListenable: widget.currentDomainNotifier,
                            builder: (context, domain, _) =>
                                ChartLifeAspectContent(
                                  horizontalPadding: 28.w,
                                  interpretationDeepDiveBloc:
                                      widget.deepDiveBlocs[domain]!,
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
        ),
      ],
    );
  }
}

class _ChartHeader extends StatelessWidget {
  const _ChartHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Padding(
      key: ChartKey.header,
      padding: const EdgeInsets.fromLTRB(24, 16, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.chartTitle,
                  key: ChartKey.headerTitle,
                  style: body.text0Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.chartSubtitle,
                  key: ChartKey.headerSubtitle,
                  style: body.text4Normal140.fontNormal.copyWith(
                    color: colors.text.base.whiteSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            key: ChartKey.lifeMapAction,
            tooltip: l10n.lifeMap,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            onPressed: () => context.push(
              context.read<AuthBloc>().state.user?.hasVerifiedBirthTime == true
                  ? Routes.lifeMap
                  : Routes.rectification,
            ),
            icon: Assets.icons.iconLifeMap.svg(width: 32, height: 32),
          ),
        ],
      ),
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
