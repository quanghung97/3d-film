import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/common/widgets/button/app_glass_button.dart';
import 'package:astara/common/widgets/keys/app_button_key.dart';
import 'package:astara/common/widgets/loading/app_loading.dart';
import 'package:astara/common/widgets/plan_card.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/toast/app_toast_type.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';
import 'package:astara/presentation/paywall/paywall_screen/widgets/onboarding_paywall_free_button.dart';
import 'package:astara/presentation/paywall/paywall_screen/widgets/onboarding_paywall_plan_card.dart';
import 'package:astara/shared/extensions/iap_product_extensions.dart';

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
          final onboarding = trigger == PaywallTrigger.onboarding;
          final titleStyle = onboarding
              ? context.textTheme.title.paywallOnboarding
              : context.textTheme.title.large.regular.copyWith(fontSize: 30.sp);
          final descriptionStyle = onboarding
              ? context.textTheme.body.text4Intrinsic
              : context.textTheme.body.compact;

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Stack(
              clipBehavior: onboarding ? Clip.none : Clip.hardEdge,
              children: [
                Positioned(
                  top: 0,
                  left: onboarding ? -16.w : 0,
                  right: onboarding ? -16.w : 0,
                  child: Assets.images.imagePaywallHero.image(
                    fit: BoxFit.fitWidth,
                  ),
                ),

                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      key: PaywallKey.scrollView,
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
                                style: titleStyle.copyWith(
                                  color: context.appColors.text.base.white,
                                  fontFamily: AppTokenFontFamilies.serif,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              16.verticalSpace,
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: onboarding ? context.w(14) : 0,
                                ),
                                child: Text(
                                  l10n.deepenYourCosmicJourneyDescription,
                                  key: PaywallKey.description,
                                  style: descriptionStyle.copyWith(
                                    color: context
                                        .appColors
                                        .text
                                        .base
                                        .whiteSecondary,
                                    fontFamily: AppTokenFontFamilies.serif,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              24.verticalSpace,
                              if (onboarding) const Spacer(),
                              _buildPlanCardRow(
                                context: context,
                                selectedPlanType: selectedPlanType,
                                products: state.products,
                              ),
                              16.verticalSpace,
                              if (!onboarding) const Spacer(),
                              if (onboarding)
                                AppGlassButton(
                                  label: l10n.paywallStartWithPro,
                                  labelKey: AppButtonKey.label,
                                  buttonKey: PaywallKey.startTrialButton,
                                  onPressed: () => _requestPurchase(context),
                                )
                              else
                                AppButton(
                                  label: l10n.paywallCta,
                                  buttonKey: PaywallKey.startTrialButton,
                                  onPressed: () => _requestPurchase(context),
                                ),
                              8.verticalSpace,
                              if (onboarding) ...[
                                OnboardingPaywallFreeButton(
                                  onPressed: () => context.pop(
                                    PaywallResult.cancelled(trigger),
                                  ),
                                ),
                                8.verticalSpace,
                                Text(
                                  l10n.paywallCancelAnytime,
                                  key: PaywallKey.cancellationDisclosure,
                                  style: context.textTheme.body.text5Mono
                                      .copyWith(
                                        color: context
                                            .appColors
                                            .text
                                            .base
                                            .whiteSecondary,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                20.verticalSpace,
                              ] else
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
                            right: plan != products.last.productId
                                ? (trigger == PaywallTrigger.onboarding
                                      ? 12.w
                                      : 16.w)
                                : 0,
                          ),
                          child: trigger == PaywallTrigger.onboarding
                              ? OnboardingPaywallPlanCard(
                                  key: PaywallKey.planCard(plan.wireValue),
                                  product: product,
                                  selected: plan == selectedPlanType,
                                  onTap: () => context.read<PaywallBloc>().add(
                                    PaywallEvent.planSelected(plan),
                                  ),
                                  savings:
                                      plan == StoreProductId.annual &&
                                          savings != null
                                      ? l10n.paywallAnnualSavings(savings)
                                      : null,
                                )
                              : PlanCard(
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
                                  priceKey: PaywallKey.planPrice(
                                    plan.wireValue,
                                  ),
                                  savingsLabel:
                                      plan == StoreProductId.annual &&
                                          savings != null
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
