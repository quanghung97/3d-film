import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/paywall/entities/subscription_display.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/current_subscription/keys/current_subscription_key.dart';

/// The cream notched card summarising the active Store subscription
/// (Figma `601:10086`): plan name, lifecycle badge, renewal line, price and
/// the closing thank-you note.
class SubscriptionSummaryCard extends StatelessWidget {
  const SubscriptionSummaryCard({
    required this.subscription,
    required this.priceDisplay,
    required this.renewalDate,
    super.key,
  });

  /// Verified Store subscription backing every line on the card.
  final PaymentSubscriptionSnapshotEntity subscription;

  /// Store-localized price for the subscription's current product; empty
  /// while the Store catalog is still loading.
  final String priceDisplay;

  /// Period end already formatted in the active locale.
  final String renewalDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColors = context.appColors.text;

    // The frame sizes itself to the content rather than the reverse: the card
    // grows with a wrapped plan name or a long localized note, and the notched
    // SVG stretches to whatever height that lands on.
    return Stack(
      children: [
        Positioned.fill(
          child: Assets.images.imageSubscriptionCardBg.svg(fit: BoxFit.fill),
        ),
        Padding(
          // Figma's ContentSet is 246.46 tall inside a 239 frame that clips
          // it; the real inset is the frame's own (239 - 181 content) / 2.
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 29.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _Header(
                subscription: subscription,
                renewalDate: renewalDate,
                l10n: l10n,
              ),
              20.verticalSpace,
              Divider(
                height: 1.h,
                thickness: 1,
                color: context.appColors.border.secondary,
              ),
              20.verticalSpace,
              _Price(
                priceDisplay: priceDisplay,
                billingPeriod: subscription.billingPeriod,
                l10n: l10n,
              ),
              20.verticalSpace,
              Text(
                l10n.currentSubscriptionThanks,
                key: CurrentSubscriptionKey.thanksNote,
                style: context.textTheme.body.text5Intrinsic.copyWith(
                  color: textColors.muted,
                  fontFamily: AppTokenFontFamilies.serif,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.subscription,
    required this.renewalDate,
    required this.l10n,
  });

  final PaymentSubscriptionSnapshotEntity subscription;
  final String renewalDate;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final textColors = context.appColors.text;
    // The Store's own renewal preference decides the wording: auto-renew off
    // still leaves the user Pro until the period ends, it is not an expiry.
    final renewalLine = subscription.autoRenewing
        ? l10n.currentSubscriptionNextRenewal(renewalDate)
        : l10n.currentSubscriptionExpiresOn(renewalDate);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subscription.currentProductId.planName(l10n),
                key: CurrentSubscriptionKey.planName,
                style: context.textTheme.body.text1Intrinsic.copyWith(
                  color: textColors.darkBlue.primary,
                  fontFamily: AppTokenFontFamilies.serif,
                ),
              ),
              4.verticalSpace,
              Text(
                renewalLine,
                key: CurrentSubscriptionKey.renewalLine,
                style: context.textTheme.body.text5Intrinsic.copyWith(
                  color: textColors.muted,
                  fontFamily: AppTokenFontFamilies.serif,
                ),
              ),
            ],
          ),
        ),
        12.horizontalSpace,
        _StatusBadge(status: subscription.status, l10n: l10n),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.l10n});

  final StoreSubscriptionStatus status;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: context.appColors.chip.selectedBackground.withValues(
          alpha: 0.15,
        ),
        border: Border.all(color: context.appColors.border.secondary),
        borderRadius: BorderRadius.circular(2.r),
      ),
      child: TextGradient(
        gradient: AppGradients.primaryBorder,
        child: Text(
          status.badgeLabel(l10n),
          key: CurrentSubscriptionKey.statusBadge,
          style: context.textTheme.body.text5Intrinsic.copyWith(
            fontFamily: AppTokenFontFamilies.serif,
          ),
        ),
      ),
    );
  }
}

class _Price extends StatelessWidget {
  const _Price({
    required this.priceDisplay,
    required this.billingPeriod,
    required this.l10n,
  });

  final String priceDisplay;
  final StoreBillingPeriod billingPeriod;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: TextGradient(
            gradient: AppGradients.primaryBorder,
            child: Text(
              priceDisplay,
              key: CurrentSubscriptionKey.price,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.body.text0Intrinsic.copyWith(
                fontFamily: AppTokenFontFamilies.serif,
              ),
            ),
          ),
        ),
        4.horizontalSpace,
        Text(
          billingPeriod.periodSuffix(l10n),
          key: CurrentSubscriptionKey.billingPeriod,
          style: context.textTheme.body.text4Intrinsic.copyWith(
            color: context.appColors.text.muted,
            fontFamily: AppTokenFontFamilies.serif,
          ),
        ),
      ],
    );
  }
}
