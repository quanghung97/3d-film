import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/chart_feature_card.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// The Chart tab's entry point into the birth-time rectification flow (Figma
/// `Frame 1000004508`, `2174:27341`).
///
/// The tap resolves where it leads before navigating, so a caller still in a
/// free-swap window reaches that option instead of starting a new session.
class ChartRectificationCard extends StatelessWidget {
  const ChartRectificationCard({required this.createEntry, super.key});

  /// Builds the cubit this card owns, supplied by the Home composition
  /// boundary. A factory rather than an instance: the card is created per
  /// card rather than per route, because Chart is a persistent tab and a
  /// route-scoped cubit would outlive the taps it serves.
  final RectificationEntryCubit Function() createEntry;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RectificationEntryCubit>(
      create: (_) => createEntry(),
      child: const _ChartRectificationCardView(),
    );
  }
}

class _ChartRectificationCardView extends StatelessWidget {
  const _ChartRectificationCardView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<RectificationEntryCubit, RectificationEntryState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) => _handle(context, state, l10n),
      builder: (context, state) => ChartFeatureCard(
        key: ChartKey.rectificationCard,
        titleKey: ChartKey.rectificationCardTitle,
        subtitleKey: ChartKey.rectificationCardSubtitle,
        title: l10n.homeRectificationCtaTitle,
        subtitle: l10n.homeRectificationCtaSubtitle,
        // Figma `image 135`: 112pt square, overhanging the card's top and
        // trailing edges before `CardBg` clips it.
        artwork: Positioned(
          top: -4.r,
          right: -3.r,
          child: Assets.images.chart.imageChartRectificationClock.image(
            width: 112.r,
            height: 112.r,
            excludeFromSemantics: true,
          ),
        ),
        // Ignoring the tap while one is in flight, rather than hiding or
        // swapping the card, keeps the layout still during the round-trip.
        onTap: state.isResolving
            ? null
            : () => context.read<RectificationEntryCubit>().entryRequested(),
      ),
    );
  }

  void _handle(
    BuildContext context,
    RectificationEntryState state,
    AppLocalizations l10n,
  ) {
    final error = state.error;
    if (error != null) {
      AppToast.show(
        message: error.displayMessage(l10n),
        type: AppToastType.error,
      );
      context.read<RectificationEntryCubit>().destinationHandled();
      return;
    }

    final target = state.target;
    final recommendation = state.recommendation;
    if (target == null || recommendation == null) return;

    // Marked handled before navigating: this cubit is scoped to the card, so
    // it outlives the push, and leaving the destination set would let a stale
    // verdict fire again when the user returns to Chart.
    final cubit = context.read<RectificationEntryCubit>()..destinationHandled();

    switch (target) {
      case RectificationEntryTarget.intro:
        _pushThenInvalidate(context, cubit, Routes.rectification);
      case RectificationEntryTarget.swap:
        _pushThenInvalidate(context, cubit, Routes.rectificationSwap);
      case RectificationEntryTarget.paywall:
        _pushThenInvalidate(context, cubit, Routes.paywall);
      case RectificationEntryTarget.quotaBlocked:
        _showQuotaToast(context, recommendation, l10n);
    }
  }

  /// Navigates, then clears the resolved verdict once the user is back on
  /// Chart.
  void _pushThenInvalidate(
    BuildContext context,
    RectificationEntryCubit cubit,
    String location,
  ) {
    unawaited(
      context.push<void>(location).whenComplete(() {
        if (!cubit.isClosed) cubit.cacheInvalidated();
      }),
    );
  }

  /// Handles a legacy exhausted-quota response defensively. The current
  /// backend policy does not return one, but a generic error beats a message
  /// with a missing reset date if an older server does.
  void _showQuotaToast(
    BuildContext context,
    RectificationRecommendation recommendation,
    AppLocalizations l10n,
  ) {
    final resetsOn = recommendation.proResetIn;
    if (resetsOn == null) {
      AppToast.show(message: l10n.somethingWentWrong, type: AppToastType.error);
      return;
    }

    AppToast.show(
      title: l10n.homeRectificationQuotaBlockedTitle,
      message: l10n.homeRectificationQuotaBlockedDescription(
        resetsOn.toHHMM,
        resetsOn.toDDMMYYYY,
      ),
      messageKey: ChartKey.rectificationQuotaToastMessage,
      type: AppToastType.warning,
    );
  }
}
