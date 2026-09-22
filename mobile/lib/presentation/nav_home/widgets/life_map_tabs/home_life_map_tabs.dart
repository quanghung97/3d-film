import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';

class HomeLifeMapTabs extends StatelessWidget {
  const HomeLifeMapTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final user = state.user;
        final isPro = user?.isPro ?? false;
        final userInterests = user?.interests ?? [];
        final lifeMapTabs = OnboardingInterest.lifeMapTabs(userInterests);

        return AppSegmentedTabs(
          scrollable: true,
          isTransparent: true,
          items: [
            AppSegmentedTabItem(
              label: l10n.homeTransitOverviewTitle,
              itemKey: HomeKey.overviewTab,
            ),
            for (final interest in lifeMapTabs)
              AppSegmentedTabItem(
                label: interest.displayName(l10n),
                itemKey: HomeKey.lifeMapValues(interest.name),
              ),
          ],
          selectedIndex: 0,
          onChanged: (index) {},
        );
      },
    );
  }
}
