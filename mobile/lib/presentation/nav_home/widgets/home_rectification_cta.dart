import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/lifemap_cta/app_lifemap_cta.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Home's entry point into the birth-time rectification flow (Figma
/// `847:8502`, variant `rectification-cta`).
///
/// The tap resolves where it leads before navigating, rather than always
/// opening the intro: a caller with no allowance left would otherwise walk
/// the whole flow only to be refused mid-stream, and one still inside their
/// free-swap window would spend an allowance on a change that is free.
class HomeRectificationCta extends StatelessWidget {
  const HomeRectificationCta({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RectificationEntryCubit>(
      // Resolved per card rather than per route: Home is a persistent tab,
      // so a route-scoped cubit would outlive the taps it serves.
      create: (_) => sl<RectificationEntryCubit>(),
      child: const _HomeRectificationCtaView(),
    );
  }
}

class _HomeRectificationCtaView extends StatelessWidget {
  const _HomeRectificationCtaView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<RectificationEntryCubit, RectificationEntryState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) => _handle(context, state, l10n),
      builder: (context, state) => AppLifemapCta(
        key: HomeKey.rectificationCta,
        mode: AppAstrologyMode.western,
        title: l10n.homeRectificationCtaTitle,
        subtitle: l10n.homeRectificationCtaSubtitle,
        // Ignoring the tap while one is in flight, rather than hiding or
        // swapping the card, keeps the layout still during the round-trip.
        onTap: state.isResolving
            ? null
            : () => context.read<RectificationEntryCubit>().entryRequested(
                currentPlan: _currentPlan(context),
              ),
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
        message: error.displayError(l10n),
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
    // verdict fire again when the user returns to Home.
    final cubit = context.read<RectificationEntryCubit>()..destinationHandled();

    switch (target) {
      case RectificationEntryTarget.intro:
        _pushThenInvalidate(context, cubit, Routes.rectification);
      case RectificationEntryTarget.swap:
        // Non-null by construction: `entryTarget` only returns `swap` when
        // an applied session id is present, since that screen is addressed
        // by id.
        _pushThenInvalidate(
          context,
          cubit,
          Routes.rectificationSwapPath(recommendation.appliedSessionId!),
        );
      case RectificationEntryTarget.paywall:
        _pushThenInvalidate(context, cubit, Routes.paywall);
      case RectificationEntryTarget.quotaBlocked:
        _showQuotaToast(context, recommendation, l10n);
    }
  }

  /// Navigates, then forgets the cached verdict once the user is back on
  /// Home — they may have subscribed or spent their allowance while away,
  /// and neither is visible from here.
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

  /// The plan the app currently believes the user holds, which outranks the
  /// one baked into a cached recommendation.
  PaymentPlan? _currentPlan(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    return auth.paymentState?.entitlement.plan ?? auth.user?.plan;
  }

  /// Reports the refill moment in place. Only reached with a subscriber whose
  /// allowance is spent, which the backend always dates — but if one ever
  /// arrives without a date, a generic error beats a message with a gap in
  /// its sentence.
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
      messageKey: HomeKey.rectificationQuotaToastMessage,
      type: AppToastType.warning,
    );
  }
}
