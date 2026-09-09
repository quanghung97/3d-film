import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:lifelight/presentation/paywall/widgets/paywall_benefit_row.dart';
import 'package:lifelight/presentation/paywall/widgets/paywall_plan_card.dart';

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
      AppToast.show(message: l10n.paywallPurchaseSuccess);
    } else if (state.purchaseStatus == AppBlocStatus.failure) {
      final message = switch (state.error?.code) {
        PaywallErrorCode.purchaseFailed => l10n.paywallPurchaseFailed,
        PaywallErrorCode.noPurchases => l10n.paywallNoPurchases,
        _ => state.error?.displayError(l10n) ?? l10n.paywallPurchaseFailed,
      };
      AppToast.show(message: message, type: AppToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final benefits = [
      (l10n.paywallBenefit1Title, l10n.paywallBenefit1Description),
      (l10n.paywallBenefit2Title, l10n.paywallBenefit2Description),
      (l10n.paywallBenefit3Title, l10n.paywallBenefit3Description),
      (l10n.paywallBenefit4Title, l10n.paywallBenefit4Description),
    ];

    return AppScaffold(
      showBackButton: true,
      body: BlocConsumer<PaywallBloc, PaywallState>(
        buildWhen: (previous, current) =>
            previous.loadProductsStatus != current.loadProductsStatus ||
            previous.selectedProductId != current.selectedProductId ||
            previous.products != current.products,
        listenWhen: (previous, current) =>
            previous.purchaseStatus != current.purchaseStatus,
        listener: _listener,
        builder: (context, state) {
          final isLoading = state.loadProductsStatus == AppBlocStatus.loading;
          final selectedId = state.selectedProductId;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.paywallTitle,
                style: AppTypography.of(context).title.large,
              ),
              SizedBox(height: AppSpacing.xl),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < benefits.length; i++) ...[
                        if (i > 0) SizedBox(height: AppSpacing.md),
                        PaywallBenefitRow(
                          title: benefits[i].$1,
                          description: benefits[i].$2,
                        ),
                      ],
                      SizedBox(height: AppSpacing.xl),
                      for (final product in state.products) ...[
                        PaywallPlanCard(
                          product: product,
                          selected: product.id == selectedId,
                          enabled: !isLoading,
                          onTap: () => context.read<PaywallBloc>().add(
                            PaywallEvent.planSelected(product.id),
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: l10n.paywallCta,
                  enabled: !isLoading && selectedId != null,
                  onPressed: () => context.read<PaywallBloc>().add(
                    const PaywallEvent.purchaseRequested(),
                  ),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () => context.read<PaywallBloc>().add(
                    const PaywallEvent.restoreRequested(),
                  ),
                  child: Text(l10n.paywallRestore),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
