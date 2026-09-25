import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/paywall/entities/subscription_display.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/current_subscription/keys/current_subscription_key.dart';
import 'package:lifelight/presentation/current_subscription/widgets/subscription_feature_list.dart';
import 'package:lifelight/presentation/current_subscription/widgets/subscription_summary_card.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Shown at `Routes.paywall` instead of the paywall once the backend reports
/// a Pro entitlement (Figma `601:9947` western, `669:8632` vedic — identical
/// layout and tokens; the mode changes the background art and the listed
/// benefits).
///
/// Reuses [PaywallBloc] because it already owns exactly what this screen
/// renders: the verified payment snapshot and the Store catalog the price
/// comes from.
class CurrentSubscriptionScreen extends StatelessWidget {
  const CurrentSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      key: CurrentSubscriptionKey.screen,
      backgroundKey: CurrentSubscriptionKey.background,
      title: l10n.currentSubscriptionTitle,
      subtitle: l10n.currentSubscriptionSubtitle,
      titleTextStyle: context.textTheme.body.text1.medium.copyWith(
        color: context.appColors.text.base.white,
        fontFamily: AppTokenFontFamilies.serif,
      ),
      // The card sits 16 from the screen edge while the app bar and feature
      // list sit at 20, so the scaffold pads to the card's inset and the
      // other two add the remaining 4.
      paddingAll: EdgeInsets.symmetric(horizontal: 16.w),
      paddingAppBar: EdgeInsets.symmetric(horizontal: 4.w),
      body: BlocBuilder<PaywallBloc, PaywallState>(
        buildWhen: (previous, current) =>
            previous.paymentState != current.paymentState ||
            previous.products != current.products ||
            previous.loadProductsStatus != current.loadProductsStatus ||
            previous.error != current.error,
        builder: (context, state) {
          final subscription = state.paymentState?.subscription;
          final showSubscriptionCardSkeleton =
              subscription == null &&
              state.products.isEmpty &&
              state.error == null;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Figma leaves 12 between the top bar and the card; the
                // shared AppBarWrapper is 4 taller than that top bar and its
                // description wraps, so the remainder is absorbed here rather
                // than by resizing a widget every other screen shares.
                2.verticalSpace,
                if (subscription != null)
                  SubscriptionSummaryCard(
                    key: CurrentSubscriptionKey.card,
                    subscription: subscription,
                    priceDisplay: _priceFor(state, subscription),
                    renewalDate: _renewalDate(context, subscription),
                  )
                else if (showSubscriptionCardSkeleton)
                  const SubscriptionSummaryCardSkeleton(
                    key: CurrentSubscriptionKey.card,
                  ),
                24.verticalSpace,
                Assets.images.imageSubscriptionOrnament.image(
                  width: 214.w,
                  fit: BoxFit.fitWidth,
                ),
                24.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: SubscriptionFeatureList(
                    heading: l10n.currentSubscriptionIncludedFeatures,
                    features: context.appThemeAssets.mode.proFeatures(l10n),
                  ),
                ),
                AppSpacing.lg.verticalSpace,
              ],
            ),
          );
        },
      ),
    );
  }

  /// Store-localized price for the subscribed product. Empty until the Store
  /// catalog resolves, so the card never shows a guessed amount.
  String _priceFor(
    PaywallState state,
    PaymentSubscriptionSnapshotEntity subscription,
  ) =>
      state.products
          .where((product) => product.productId == subscription.currentProductId)
          .firstOrNull
          ?.priceDisplay ??
      '';

  /// Formats the period end in the active locale, falling back to the raw
  /// server value if it ever arrives unparseable.
  String _renewalDate(
    BuildContext context,
    PaymentSubscriptionSnapshotEntity subscription,
  ) {
    final parsed = DateTime.tryParse(subscription.currentPeriodEnd);
    if (parsed == null) return subscription.currentPeriodEnd;
    return parsed.toLocal().toLongDate(Localizations.localeOf(context));
  }
}
