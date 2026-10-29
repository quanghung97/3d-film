import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/common/widgets/app_segmented_tabs.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_interests_options.dart';

/// The Life Aspects reading tabs (Figma `tabs-container` `2174:27421`).
class ChartLifeAspectTabs extends StatelessWidget {
  const ChartLifeAspectTabs({
    required this.onTabChanged,
    required this.currentDomain,
    super.key,
  });

  final ValueChanged<InterpretationDomain> onTabChanged;
  final InterpretationDomain currentDomain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final user = state.user;
        final hasLifeMap = user?.hasVerifiedBirthTime ?? false;
        final isPro = user?.isPro ?? false;
        final userInterests = user?.interests ?? [];
        final lifeMapTabs = InterpretationDomain.lifeMapTabs(userInterests);

        return AppSegmentedTabs(
          scrollable: true,
          isTransparent: true,
          items: [
            for (final interest in lifeMapTabs)
              AppSegmentedTabItem(
                label: interest.displayName(l10n),
                itemKey: ChartKey.lifeAspectTab(interest.name),
                needPro:
                    hasLifeMap &&
                    !isPro &&
                    !userInterests.contains(interest) &&
                    interest != InterpretationDomain.summary,
              ),
          ],
          selectedIndex: lifeMapTabs.indexOf(currentDomain),
          onChanged: (index) async {
            final interest = lifeMapTabs[index];
            final locked =
                hasLifeMap &&
                !isPro &&
                !userInterests.contains(interest) &&
                interest != InterpretationDomain.summary;
            if (locked) {
              final result = await context.push<PaywallResult>(Routes.paywall);
              if (!context.mounted) return;
              final verifiedPro =
                  result?.verified == true &&
                  result?.snapshot?.entitlement.plan == PaymentPlan.pro;
              if (!verifiedPro &&
                  !(context.read<AuthBloc>().state.user?.isPro ?? false)) {
                return;
              }
            }
            onTabChanged(interest);
          },
        );
      },
    );
  }
}
