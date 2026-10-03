import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';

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
                needPro: _getNeedPro(
                  isPro: isPro,
                  userInterests: userInterests,
                  interest: interest,
                ),
              ),
          ],
          selectedIndex: lifeMapTabs.indexOf(currentDomain),
          onChanged: (index) async {
            final interest = lifeMapTabs[index];
            final needPro = _getNeedPro(
              isPro: isPro,
              userInterests: userInterests,
              interest: interest,
            );
            if (needPro) {
              context.push(Routes.paywall).then((val) {
                if (val == true) {
                  onTabChanged(interest);
                }
              });

              return;
            }
            onTabChanged(interest);
          },
        );
      },
    );
  }

  bool _getNeedPro({
    required bool isPro,
    required List<InterpretationDomain> userInterests,
    required InterpretationDomain interest,
  }) {
    return !isPro &&
        !userInterests.contains(interest) &&
        interest != InterpretationDomain.summary;
  }
}
