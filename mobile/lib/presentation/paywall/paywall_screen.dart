import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/display/plan_display.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/plan_card.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/paywall/entities/paywall_result.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:lifelight/presentation/paywall/keys/paywall_key.dart';
import 'package:lifelight/presentation/paywall/widgets/paywall_feature_chips.dart';
import 'package:lifelight/shared/extensions/iap_product_extensions.dart';

/// Premium paywall screen shown at [Routes.paywall].
///
/// Lists the Store-backed products and runs the verified purchase/restore flow
/// through [PaywallBloc].
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({this.trigger = PaywallTrigger.ordinary, super.key});

  final PaywallTrigger trigger;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  /// Stateful only so `paywall_view` (Sheet 1 #36) is reported once per open.
  /// `build` runs on every product load and selection; `initState` is the one
  /// place the screen becoming visible happens exactly once.
  @override
  void initState() {
    super.initState();
    context.read<PaywallBloc>().add(PaywallEvent.viewed(widget.trigger));
  }

  PaywallTrigger get trigger => widget.trigger;

  void _listener(BuildContext context, PaywallState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.purchaseStatus == AppBlocStatus.loading) {
      AppLoading.show();
      return;
    }
    AppLoading.dismiss(context);
    if (state.purchaseStatus == AppBlocStatus.success) {
      final snapshot = state.paymentState;
      if (snapshot != null) {
        context.read<AuthBloc?>()?.add(
          AuthEvent.entitlementSnapshotApplied(snapshot),
        );
        // Shown before the pop: the toast lives in the root overlay, so it
        // outlives this route and confirms the purchase on whatever screen
        // the user lands back on.
        AppToast.show(
          message: l10n.currentSubscriptionPurchased,
          messageKey: PaywallKey.successToast,
        );
        context.pop(PaywallResult.verified(trigger, snapshot));
      }
    } else if (state.purchaseStatus == AppBlocStatus.failure) {
      AppToast.show(
        // Every reason's copy now lives in one mapper, so the two cases this
        // switch used to special-case are no longer the screen's business.
        message:
            state.error?.displayMessage(l10n) ?? l10n.paywallPurchaseFailed,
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

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Assets.images.imagePaywallHero.image(
                    fit: BoxFit.fitWidth,
                  ),
                ),

                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              240.verticalSpace,
                              Text(
                                l10n.deepenYourCosmicJourneyTitle,
                                style: context.textTheme.title.large.regular
                                    .copyWith(
                                      color: context.appColors.text.base.white,
                                      fontFamily: AppTokenFontFamilies.serif,
                                      fontSize: 30.sp,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              16.verticalSpace,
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
                                scrollKey: PaywallKey.featureChipsScroll,
                                features: selectedPlanType.features(l10n),
                              ),
                              24.verticalSpace,
                              _buildPlanCardRow(
                                context: context,
                                selectedPlanType: selectedPlanType,
                                products: state.products,
                              ),
                              16.verticalSpace,
                              const Spacer(),
                              AppButton(
                                label: l10n.paywallCta,
                                buttonKey: PaywallKey.startTrialButton,
                                onPressed: () => _requestPurchase(context),
                              ),
                              8.verticalSpace,
                              AppButton(
                                label: l10n.continueWithFree,
                                variant: AppButtonVariant.secondary,
                                buttonKey: PaywallKey.continueWithFreeButton,
                                onPressed: () => context.pop(
                                  PaywallResult.cancelled(trigger),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                //* Close and restore buttons
                ..._buildActionsButton(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlanCardRow({
    required StoreProductId selectedPlanType,
    required BuildContext context,
    required List<IapProduct> products,
  }) {
    final savings = products.annualSavingsDisplay(
      Localizations.localeOf(context).toString(),
    );
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: products.isEmpty
              ? List.generate(
                  2,
                  (index) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index != 1 ? 16.w : 0),
                      child: const PlanCardSkeleton(),
                    ),
                  ),
                )
              : products
                    .map((product) {
                      final plan = product.productId;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: plan != products.last.productId ? 16.w : 0,
                          ),
                          child: PlanCard(
                            key: PaywallKey.planCard(plan.wireValue),
                            fullWidth: true,
                            onTap: () {
                              context.read<PaywallBloc>().add(
                                PaywallEvent.planSelected(plan),
                              );
                            },
                            planType: plan,
                            isActive: plan == selectedPlanType,
                            priceDisplay: product.priceDisplay,
                            priceKey: PaywallKey.planPrice(plan.wireValue),
                            savingsLabel:
                                plan == StoreProductId.annual && savings != null
                                ? l10n.paywallAnnualSavings(savings)
                                : null,
                            savingsKey: PaywallKey.annualSavings,
                          ),
                        ),
                      );
                    })
                    .toList(growable: false),
        ),
      ),
    );
  }

  List<Widget> _buildActionsButton(BuildContext context) {
    return [
      Positioned(
        top: 40.h,
        left: 0,
        child: IconButton(
          key: PaywallKey.closeButton,
          onPressed: () =>
              Navigator.pop(context, PaywallResult.cancelled(trigger)),
          icon: Assets.icons.circleXmark.svg(
            color: Colors.white,
            width: 20.r,
            height: 20.r,
          ),
        ),
      ),
      Positioned(
        top: 40.h,
        right: 0,
        child: IconButton(
          key: PaywallKey.restoreButton,
          onPressed: () => _requestRestore(context),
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

  void _requestPurchase(BuildContext context) {
    final authBloc = context.read<AuthBloc?>();
    if (authBloc != null && authBloc.state.user == null) {
      context.push(Routes.login, extra: Routes.paywall);
      return;
    }
    context.read<PaywallBloc>().add(const PaywallEvent.purchaseRequested());
  }

  void _requestRestore(BuildContext context) {
    final authBloc = context.read<AuthBloc?>();
    if (authBloc != null && authBloc.state.user == null) {
      context.push(Routes.login, extra: Routes.paywall);
      return;
    }
    context.read<PaywallBloc>().add(const PaywallEvent.restoreRequested());
  }
}
