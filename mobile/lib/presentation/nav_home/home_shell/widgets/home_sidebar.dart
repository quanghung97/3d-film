import 'package:astara/common/widgets/bottom_nav/app_bottom_nav_destination.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_profile/widgets/app_current_version.dart';
import 'package:astara/presentation/nav_profile/widgets/logout_confirm_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Account and destinations from the Film Home sidebar (Figma 3232:112880).
class HomeSidebar extends StatelessWidget {
  const HomeSidebar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final AppBottomNavDestination selected;
  final ValueChanged<AppBottomNavDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final white = context.appColors.text.base.white;
    final label = context.textTheme.body.text4Intrinsic.copyWith(color: white);
    const destinations = [
      AppBottomNavDestination.film,
      AppBottomNavDestination.chart,
      AppBottomNavDestination.ask,
      AppBottomNavDestination.profile,
      AppBottomNavDestination.calendar,
      AppBottomNavDestination.home,
    ];
    return Drawer(
      key: HomeKey.sidebar,
      width: context.w(288),
      backgroundColor: const Color(0xFF161616),
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        //* Sidebar Header Section: Brand and current account.
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const AssetGenImage(
                                'assets/images/film_sidebar_brand.webp',
                              ).image(
                                width: context.r(64),
                                height: context.r(64),
                              ),
                              Text('stara.', style: label),
                            ],
                          ),
                        ),
                        SizedBox(height: AppSpacing.lg),
                        CircleAvatar(
                          radius: context.r(16),
                          foregroundImage: switch (user?.avatarUrl) {
                            final String url when url.isNotEmpty =>
                              NetworkImage(url),
                            _ => null,
                          },
                          child: Icon(
                            Icons.person_outline,
                            size: context.r(16),
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        if (user?.email ?? user?.name case final String name)
                          Text(
                            name,
                            style: label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                          ),
                        if (user != null)
                          Text(
                            user.isPro
                                ? l10n.settingsCurrentSubscriptionProActive
                                : l10n.settingsCurrentSubscriptionFreeActive,
                            textAlign: TextAlign.center,
                            style: context.textTheme.body.text5Mono.copyWith(
                              color: white,
                            ),
                          ),
                        SizedBox(height: AppSpacing.xl),
                        //* Sidebar Navigation Section: Select a destination in the current shell.
                        for (final destination in destinations)
                          Padding(
                            padding: EdgeInsets.only(bottom: AppSpacing.xs),
                            child: ListTile(
                              key: HomeKey.sidebarDestination(destination.name),
                              dense: true,
                              minTileHeight: context.h(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              selected: destination == selected,
                              selectedTileColor: white.withValues(alpha: 0.15),
                              leading:
                                  destination == AppBottomNavDestination.film
                                  ? Icon(
                                      Icons.home_outlined,
                                      size: context.r(24),
                                      color: white,
                                    )
                                  : destination.iconWidget(
                                      size: context.r(24),
                                      tint: white,
                                    ),
                              title: Text(switch (destination) {
                                AppBottomNavDestination.film =>
                                  l10n.bottomNavHome,
                                AppBottomNavDestination.ask =>
                                  l10n.conversationAskTitle,
                                AppBottomNavDestination.chart =>
                                  l10n.filmSidebarBirthChart,
                                AppBottomNavDestination.home =>
                                  l10n.homeTransitOrbitLabel,
                                AppBottomNavDestination.calendar =>
                                  l10n.calendarTitle,
                                _ => destination.label(l10n),
                              }, style: label),
                              onTap: () {
                                Navigator.of(context).pop();
                                onSelected(destination);
                              },
                            ),
                          ),
                      ],
                    ),
                    //* Sidebar Footer Section: Log out and display the installed version.
                    Padding(
                      padding: EdgeInsets.only(
                        top: AppSpacing.xl,
                        bottom: AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(color: white.withValues(alpha: 0.25)),
                          ListTile(
                            key: HomeKey.sidebarLogout,
                            dense: true,
                            leading: Icon(
                              Icons.logout,
                              size: context.r(16),
                              color: white,
                            ),
                            title: Text(l10n.settingsLogoutTitle, style: label),
                            onTap: () {
                              final auth = context.read<AuthBloc>();
                              AppDialogWrapper.showOrnamentalDialog(
                                context: context,
                                content: (dialogContext) =>
                                    LogoutConfirmContent(
                                      onLogoutConfirmed: () {
                                        Navigator.of(dialogContext).pop();
                                        auth.add(const AuthEvent.loggedOut());
                                      },
                                    ),
                              );
                            },
                          ),
                          Text('astara.', style: label),
                          const AppCurrentVersion(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
