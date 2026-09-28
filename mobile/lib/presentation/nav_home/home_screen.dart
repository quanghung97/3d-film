import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/lifemap_cta/app_lifemap_cta.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/auth/entities/access_mode.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_header.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_rectification_cta.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_overview.dart';
import 'package:lifelight/presentation/nav_home/widgets/life_map_tabs/home_life_map_domain_content.dart';
import 'package:lifelight/presentation/nav_home/widgets/life_map_tabs/home_life_map_tabs.dart';
import 'package:lifelight/presentation/nav_home/widgets/lifemap_table_sheet/lifemap_table_sheet.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/l10n/app_localizations.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.deepDiveBlocs,
    required this.currentDomainNotifider,
    required this.createRectificationEntry,
    required this.createLifeMapChart,
    super.key,
  });

  final Map<InterpretationDomain, InterpretationDeepDiveBloc> deepDiveBlocs;
  final ValueNotifier<InterpretationDomain> currentDomainNotifider;

  /// Builds the cubit the rectification CTA owns, forwarded from the Home
  /// composition boundary. The CTA lives inside a scrolling column that is
  /// rebuilt as Home's state changes, so the factory travels rather than an
  /// instance that a rebuild would orphan.
  final RectificationEntryCubit Function() createRectificationEntry;

  /// Builds the chart reader owned by the Life Map detail sheet.
  final LifeMapChartBloc Function() createLifeMapChart;

  InterpretationDeepDiveBloc _blocByDomain(InterpretationDomain domain) =>
      deepDiveBlocs[domain]!;

  /// Opens the notification center and reloads the unread badge once the
  /// user returns — reading it there may have changed what is still unread,
  /// and the shell's cubit only loaded it once, at Home's own composition.
  Future<void> _onNotificationTap(BuildContext context) async {
    await context.push<void>(Routes.notifications);
    if (!context.mounted) return;
    context.read<NotificationBadgeCubit>().load();
  }

  Future<void> _onRefresh(BuildContext context) async {
    final transitBloc = context.read<HomeTransitBloc>();
    final completer = transitBloc.stream.where((state) => !state.isBusy).first;
    transitBloc.add(
      HomeTransitEvent.refreshed(
        context.read<AuthBloc>().state.user?.mode ?? AstrologyMode.western,
      ),
    );
    await completer;
  }

  void _onLifeMapTabChanged(
    BuildContext context,
    InterpretationDomain interest, {
    bool isRetry = false,
  }) {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      AppToast.error(
        message: AppLocalizations.of(context)!.userNotAuthenticated,
      );
      return;
    }
    final bloc = _blocByDomain(interest);

    bloc.add(InterpretationDeepDiveEvent.started(user: user, isRetry: isRetry));

    currentDomainNotifider.value = interest;
  }

  Widget _buildContent() {
    return ValueListenableBuilder(
      valueListenable: currentDomainNotifider,
      builder: (context, value, child) {
        final bloc = _blocByDomain(value);
        return HomeLifeMapDomainContent(
          interpretationDeepDiveBloc: bloc,
          onRetry: () => _onLifeMapTabChanged(context, value, isRetry: true),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous != current && current is AuthAuthenticated,
      builder: (context, state) {
        final user = (state as AuthAuthenticated).user;
        final accessMode = user.accessMode ?? AccessMode.journal;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              HomeHeader(
                user: user,
                onNotificationTap: () => _onNotificationTap(context),
              ),

              Expanded(
                child: RefreshWrapper(
                  onRefresh: () async => _onRefresh(context),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(height: AppSpacing.xl),
                        //* Transit Overview Section: ribbon heading and
                        //* today's transit rows.
                        HomeTransitOverview(
                          mode: user.mode ?? AstrologyMode.western,
                        ),

                        //* into Flow E.
                        32.verticalSpace,
                        HomeRectificationCta(
                          createEntry: createRectificationEntry,
                        ),
                        //* Rectification CTA Section: the Home entry point

                        //* Life Map CTA Section: shown only in Life Map access mode.
                        if (accessMode.isLifeMap) ...[
                          24.verticalSpace,
                          KeyedSubtree(
                            key: HomeKey.lifeMapCta,
                            child: AppLifemapCta(
                              title: AppLocalizations.of(context)!.lifeMap,
                              mode: user.mode ?? AstrologyMode.western,
                              onTap: () => AppBottomSheet.show<void>(
                                context: context,
                                builder: (sheetContext) => LifemapTableSheet(
                                  onClose: () =>
                                      Navigator.of(sheetContext).pop(),
                                  createChartBloc: createLifeMapChart,
                                ),
                              ),
                            ),
                          ),
                          32.verticalSpace,

                          ValueListenableBuilder(
                            valueListenable: currentDomainNotifider,
                            builder: (context, value, child) {
                              return HomeLifeMapTabs(
                                onTabChanged: (interest) =>
                                    _onLifeMapTabChanged(context, interest),
                                currentDomain: value,
                              );
                            },
                          ),
                          16.verticalSpace,
                          _buildContent(),
                        ],
                        60.verticalSpace,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
