import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycles_view.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

/// The "Life cycles" section of the Chart tab: a tiered period timeline with
/// a summary of the selected period.
///
/// Owns a section-scoped [LifeMapChartBloc] (the persisted chart reader) and
/// keeps the selected tier/period as local widget state.
class ChartLifeCyclesSection extends StatelessWidget {
  const ChartLifeCyclesSection({
    required this.createChartBloc,
    this.now,
    super.key,
  });

  /// Creates the Bloc owned by this section for as long as it is mounted.
  final LifeMapChartBloc Function() createChartBloc;

  /// Clock for period phase and countdowns; defaults to [DateTime.now].
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => createChartBloc()..add(const LifeMapChartEvent.started()),
    child: ChartLifeCyclesView(now: now ?? DateTime.now),
  );
}
