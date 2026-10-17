import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_summary.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_display.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_meaning.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_priest_card.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycles_skeleton.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_timeline.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

/// Tabs run from the coarsest tier to the finest.
const _tiers = [
  TransitDashaTier.maha,
  TransitDashaTier.antar,
  TransitDashaTier.praty,
];

class ChartLifeCyclesView extends StatefulWidget {
  const ChartLifeCyclesView({required this.now, super.key});

  final DateTime Function() now;

  @override
  State<ChartLifeCyclesView> createState() => _ChartLifeCyclesViewState();
}

class _ChartLifeCyclesViewState extends State<ChartLifeCyclesView> {
  TransitDashaTier _tier = TransitDashaTier.maha;

  /// Major whose sub-periods the middle tier lists; null follows the current.
  String? _majorId;

  /// Explicit selection per tier; absent follows the default period.
  final Map<TransitDashaTier, String> _selected = {};
  final _storage = PageStorageBucket();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _requestMinor(context.read<LifeMapChartBloc>().state);
  }

  void _requestMinor(LifeMapChartState state) {
    final chart = state.chart;
    if (_tier != TransitDashaTier.praty || chart == null || state.isBusy) {
      return;
    }
    final major = _contextMajor(chart.lifePeriods, widget.now());
    final parent = _selectedIn(
      major?.children ?? const [],
      widget.now(),
      TransitDashaTier.antar,
    );
    if (parent == null ||
        state.minorStatuses.containsKey(minorPeriodsKey(parent, chart.mode))) {
      return;
    }
    context.read<LifeMapChartBloc>().add(
      LifeMapChartEvent.minorPeriodsRequested(parent: parent, mode: chart.mode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final state = context.watch<LifeMapChartBloc>().state;
    final chart = state.chart;

    return BlocListener<LifeMapChartBloc, LifeMapChartState>(
      listenWhen: (previous, current) =>
          previous.chart != current.chart ||
          (previous.isBusy && !current.isBusy),
      listener: (_, current) => _requestMinor(current),
      child: PageStorage(
        bucket: _storage,
        child: Column(
          key: ChartKey.cyclesSection,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.chartLifeCyclesTitle,
              key: ChartKey.cyclesTitle,
              style: context.textTheme.title.small.copyWith(
                color: colors.text.yellow.primary,
              ),
            ),
            SizedBox(height: 12.h),
            _body(context, l10n, state, chart),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    LifeMapChartState state,
    PartnerChartResult? chart,
  ) {
    if (chart == null) {
      if (state.status == AppBlocStatus.failure) {
        return _Status(
          message: l10n.lifeMapChartFailure,
          retryLabel: l10n.tryAgain,
          onRetry: () => context.read<LifeMapChartBloc>().add(
            const LifeMapChartEvent.refreshed(),
          ),
        );
      }
      if (state.isBusy) {
        return const ChartLifeCyclesSkeleton(key: ChartKey.cyclesLoading);
      }
      return _Status(message: l10n.chartCyclesUnavailable);
    }

    final majors = chart.lifePeriods;
    if (majors.isEmpty) return _Status(message: l10n.chartCyclesUnavailable);

    final now = widget.now();
    final contextMajor = _contextMajor(majors, now);
    final subPeriods = contextMajor?.children ?? const <ChartLifePeriod>[];
    final parent = _selectedIn(subPeriods, now, TransitDashaTier.antar);
    final minorKey = parent == null
        ? null
        : minorPeriodsKey(parent, chart.mode);
    final items =
        List<ChartLifePeriod>.of(switch (_tier) {
          TransitDashaTier.maha => majors,
          TransitDashaTier.antar => subPeriods,
          TransitDashaTier.praty =>
            state.minorPeriods[minorKey] ?? const <ChartLifePeriod>[],
          TransitDashaTier.unknown => const <ChartLifePeriod>[],
        })..sort((a, b) {
          final start = a.start.compareTo(b.start);
          if (start != 0) return start;
          final end = a.end.compareTo(b.end);
          return end != 0 ? end : a.id.compareTo(b.id);
        });
    final minorStatus = state.minorStatuses[minorKey];
    final selected = _selectedIn(items, now, _tier);
    final meaning = selected?.meaningText(Localizations.localeOf(context));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSegmentedTabs(
          key: ChartKey.cyclesTabs,
          itemPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          items: [
            for (final tier in _tiers)
              AppSegmentedTabItem(
                label: l10n.chartCycleLevel(
                  chart.mode.wireValue,
                  tier.wireValue,
                ),
                itemKey: ChartKey.cycleTab(tier.wireValue),
                isExpanded: true,
              ),
          ],
          selectedIndex: _tiers.indexOf(_tier),
          onChanged: (index) {
            setState(() => _tier = _tiers[index]);
            _requestMinor(state);
          },
        ),
        SizedBox(height: 16.h),
        if (_tier == TransitDashaTier.praty &&
            parent != null &&
            (minorStatus == null || minorStatus == AppBlocStatus.loading))
          const ChartLifeCyclesSkeleton(key: ChartKey.cyclesLoading)
        else if (_tier == TransitDashaTier.praty &&
            minorStatus == AppBlocStatus.failure)
          _Status(
            message: l10n.lifeMapChartFailure,
            retryLabel: l10n.tryAgain,
            onRetry: () => context.read<LifeMapChartBloc>().add(
              LifeMapChartEvent.minorPeriodsRequested(
                parent: parent!,
                mode: chart.mode,
                force: true,
              ),
            ),
          )
        else if (selected == null)
          _Status(message: l10n.chartCycleLevelUnavailable)
        else ...[
          ChartLifeCycleTimeline(
            key: PageStorageKey(
              '${_tier.wireValue}|${switch (_tier) {
                TransitDashaTier.praty => minorKey,
                TransitDashaTier.antar => contextMajor?.id,
                _ => null,
              }}',
            ),
            periods: items,
            selectedId: selected.id,
            mode: chart.mode,
            onSelected: _select,
            detailsBuilder: (period) =>
                ChartLifeCycleSummary(period: period, now: now),
            action: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //* Period meaning Section: Explanation paired with the settled action.
                if (meaning != null) ...[
                  ChartLifeCycleMeaning(
                    key: ChartKey.cycleMeaning,
                    text: meaning,
                  ),
                  const SizedBox(height: 18),
                ],
                //* Priest consultation Section: Ask about this selected period.
                Align(
                  child: ChartLifeCyclePriestCard(
                    period: selected,
                    mode: chart.mode,
                    tier: _tier,
                    majorPeriod: _tier == TransitDashaTier.maha
                        ? selected
                        : contextMajor,
                    subPeriod: switch (_tier) {
                      TransitDashaTier.antar => selected,
                      TransitDashaTier.praty => parent,
                      _ => null,
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  ChartLifePeriod? _contextMajor(List<ChartLifePeriod> majors, DateTime now) {
    for (final major in majors) {
      if (major.id == _majorId) return major;
    }
    return ChartLifePeriod.pickDefault(majors, now);
  }

  ChartLifePeriod? _selectedIn(
    List<ChartLifePeriod> items,
    DateTime now,
    TransitDashaTier tier,
  ) {
    for (final item in items) {
      if (item.id == _selected[tier]) return item;
    }
    return ChartLifePeriod.pickDefault(items, now);
  }

  void _select(ChartLifePeriod period) => setState(() {
    _selected[_tier] = period.id;
    if (_tier == TransitDashaTier.maha) {
      _majorId = period.id;
      _selected.remove(TransitDashaTier.antar);
      _selected.remove(TransitDashaTier.praty);
    } else if (_tier == TransitDashaTier.antar) {
      _selected.remove(TransitDashaTier.praty);
    }
  });
}

class _Status extends StatelessWidget {
  const _Status({required this.message, this.retryLabel, this.onRetry});

  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        children: [
          Text(
            message,
            key: ChartKey.cyclesStatus,
            textAlign: TextAlign.center,
            style: body.text4.copyWith(color: colors.text.base.whiteSecondary),
          ),
          if (onRetry != null)
            TextButton(
              key: ChartKey.cyclesRetry,
              onPressed: onRetry,
              child: Text(
                retryLabel!,
                style: body.text4.copyWith(color: colors.text.yellow.primary),
              ),
            ),
        ],
      ),
    );
  }
}
