import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';

class HomeLifeMapTabs extends StatelessWidget {
  const HomeLifeMapTabs({required this.onTabChanged, super.key});

  final ValueChanged<InterpretationDomain> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InterpretationDeepDiveBloc, InterpretationDeepDiveState>(
      buildWhen: (previous, current) => previous.domain != current.domain,
      builder: (context, state) {
        final currentDomain = state.domain ?? InterpretationDomain.summary;

        return BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (previous, current) => previous != current,
          builder: (context, state) {
            final user = state.user;
            final isPro = user?.isPro ?? false;
            final userInterests = user?.interests ?? [];
            final lifeMapTabs = InterpretationDomain.lifeMapTabs(userInterests);

            return BlocSelector<
              InterpretationDeepDiveBloc,
              InterpretationDeepDiveState,
              InterpretationDomain
            >(
              selector: (state) {
                return state.domain ?? InterpretationDomain.summary;
              },
              builder: (context, domain) {
                return AppSegmentedTabs(
                  scrollable: true,
                  isTransparent: true,
                  items: [
                    for (final interest in lifeMapTabs)
                      AppSegmentedTabItem(
                        label: interest.displayName(l10n),
                        itemKey: HomeKey.lifeMapValues(interest.name),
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
