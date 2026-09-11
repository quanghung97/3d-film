import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/plan_card.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/paywall/entities/plan_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:lifelight/presentation/paywall/keys/paywall_key.dart';
import 'package:lifelight/presentation/paywall/widgets/paywall_feature_chips.dart';

/// Premium paywall screen shown at [Routes.paywall].
///
/// All copy (benefits) and product data are mock/placeholder — see
/// `MockIapService` and `AppSubscriptionProduct`
/// (TODO(replace-store-ids)). Lists the benefits and the (mock) purchasable
/// products, and runs the purchase/restore flow through [PaywallBloc].
class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  void _listener(BuildContext context, PaywallState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.purchaseStatus == AppBlocStatus.loading) {
      AppLoading.show();
      return;
    }
    AppLoading.dismiss(context);
    if (state.purchaseStatus == AppBlocStatus.success) {
      context.pop(true);
    } else if (state.purchaseStatus == AppBlocStatus.failure) {
      final message = switch (state.error?.code) {
        PaywallErrorCode.purchaseFailed => l10n.paywallPurchaseFailed,
        PaywallErrorCode.noPurchases => l10n.paywallNoPurchases,
        _ => state.error?.displayError(l10n) ?? l10n.paywallPurchaseFailed,
      };
      AppToast.show(
        message: message,
        type: AppToastType.error,
        messageKey: PaywallKey.failureToast,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.appColors.bg.scaffold,
      body: BlocConsumer<PaywallBloc, PaywallState>(
        buildWhen: (previous, current) =>
            previous.loadProductsStatus != current.loadProductsStatus ||
            previous.selectedProductId != current.selectedProductId ||
            previous.products != current.products,
        listenWhen: (previous, current) =>
            previous.purchaseStatus != current.purchaseStatus,
        listener: _listener,
        builder: (context, state) {
          // final isLoading = state.loadProductsStatus == AppBlocStatus.loading;
          // final selectedId = state.selectedProductId;
          final selectedPlanType = state.selectedPlanType;

          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Assets.images.imagePaywallHero.image(
                  fit: BoxFit.fitWidth,
                ),
              ),
              //* Close and restore buttons
              ..._buildActionsButton(context),

              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      240.verticalSpace,
                      Text(
                        l10n.deepenYourCosmicJourneyTitle,
                        style: context.textTheme.title.large.regular.copyWith(
                          color: context.appColors.text.base.white,
                          fontFamily: AppTokenFontFamilies.serif,
                          fontSize: 30.sp,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      16.verticalSpace,
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              l10n.deepenYourCosmicJourneyDescription,
                              style: context.textTheme.body.compact.copyWith(
                                color: context.appColors.text.base.white
                                    .withValues(alpha: 0.8),
                                fontFamily: AppTokenFontFamilies.serif,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            20.verticalSpace,
                            //* Row chip can scoll horizontally
                            PaywallFeatureChips(
                              features: selectedPlanType.features,
                            ),
                            24.verticalSpace,
                            _buildPlanCardRow(
                              context: context,
                              selectedPlanType: selectedPlanType,
                            ),
                            16.verticalSpace,
                            // TODO: Replace the hardcoded '7' with the actual trial days from the plan configuration
                            AppButton(
                              label: l10n.startWithProTrial(7),
                              buttonKey: PaywallKey.startTrialButton,
                              onPressed: () => context.read<PaywallBloc>().add(
                                const PaywallEvent.purchaseRequested(),
                              ),
                            ),
                            8.verticalSpace,
                            AppButton(
                              label: l10n.continueWithFree,
                              variant: AppButtonVariant.secondary,
                              buttonKey: PaywallKey.continueWithFreeButton,
                              onPressed: () => context.pop(false),
                            ),
                            8.verticalSpace,
                            Text(
                              l10n.trialCancelAnytime,
                              style: context.textTheme.body.text5.copyWith(
                                color:
                                    context.appColors.text.base.whiteSecondary,
                                fontFamily: AppTokenFontFamilies.serif,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPlanCardRow({
    required PlanType selectedPlanType,
    required BuildContext context,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(PlanType.values.length, (index) {
          final plan = PlanType.values[index];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index != PlanType.values.length - 1 ? 16.w : 0,
              ),
              child: PlanCard(
                fullWidth: true,
                onTap: () {
                  context.read<PaywallBloc>().add(
                    PaywallEvent.planSelected(plan.storeId),
                  );
                },
                planType: plan,
                isActive: plan == selectedPlanType,
              ),
            ),
          );
        }),
      ),
    );
  }

  List<Widget> _buildActionsButton(BuildContext context) {
    return [
      Positioned(
        top: 40.h,
        left: 16.w,
        child: IconButton(
          key: PaywallKey.closeButton,
          onPressed: () => Navigator.pop(context, false),
          icon: Assets.icons.circleXmark.svg(
            color: Colors.white,
            width: 20.r,
            height: 20.r,
          ),
        ),
      ),
      Positioned(
        top: 40.h,
        right: 16.w,
        child: IconButton(
          key: PaywallKey.restoreButton,
          onPressed: () => context.read<PaywallBloc>().add(
            const PaywallEvent.restoreRequested(),
          ),
          icon: Text(
            AppLocalizations.of(context)!.paywallRestore,
            style: context.textTheme.body.compact.medium.copyWith(
              color: context.appColors.text.base.white,
            ),
          ),
        ),
      ),
    ];
  }
}
