import 'package:astara/common/widgets/bottom_nav/app_bottom_nav_destination.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/account_confirmation_dialog.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/home_shell/widgets/home_sidebar_header.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_profile/widgets/app_current_version.dart';
import 'package:astara/presentation/nav_profile/widgets/delete_account_content.dart';
import 'package:astara/presentation/nav_profile/widgets/logout_confirm_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Account and destinations from Figma 3232:112880.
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
    final destructiveColor = context.appColors.status.error;
    const destinations = [
      AppBottomNavDestination.home,
      AppBottomNavDestination.film,
      AppBottomNavDestination.ask,
      AppBottomNavDestination.profile,
    ];
    return Drawer(
      key: HomeKey.sidebar,
      width: context.w(288),
      backgroundColor: const Color(0xFF161616),
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        minimum: EdgeInsets.only(top: context.h(32)),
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
                        HomeSidebarHeader(user: user),
                        SizedBox(height: context.h(16)),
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
                              leading: switch (destination) {
                                AppBottomNavDestination.home =>
                                  const SvgGenImage(
                                    'assets/icons/home_sidebar_home.svg',
                                  ),
                                AppBottomNavDestination.film =>
                                  const SvgGenImage(
                                    'assets/icons/home_sidebar_birth_chart.svg',
                                  ),
                                AppBottomNavDestination.ask =>
                                  const SvgGenImage(
                                    'assets/icons/home_sidebar_priest.svg',
                                  ),
                                AppBottomNavDestination.profile =>
                                  const SvgGenImage(
                                    'assets/icons/home_sidebar_profile.svg',
                                  ),
                                _ => throw StateError(
                                  'Not a sidebar destination',
                                ),
                              }.svg(width: context.r(24), height: context.r(24)),
                              title: Text(switch (destination) {
                                AppBottomNavDestination.film =>
                                  l10n.filmSidebarBirthChart,
                                AppBottomNavDestination.ask =>
                                  l10n.homeChatWithPriest,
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
                    //* Sidebar Footer Section: Account actions and installed version.
                    Padding(
                      padding: EdgeInsets.only(
                        top: AppSpacing.xl,
                        bottom: AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (user != null)
                            ListTile(
                              key: HomeKey.sidebarDeleteAccount,
                              dense: true,
                              minTileHeight: context.h(48),
                              leading: Icon(
                                Icons.delete_outline,
                                size: context.r(24),
                                color: destructiveColor,
                              ),
                              title: Text(
                                l10n.settingsDeleteAccountTitle,
                                style: label.copyWith(color: destructiveColor),
                              ),
                              onTap: () {
                                final auth = context.read<AuthBloc>();
                                AccountConfirmationDialog.show<void>(
                                  context,
                                  (dialogContext) => DeleteAccountContent(
                                    onDeleteConfirmed: () {
                                      Navigator.of(dialogContext).pop();
                                      auth.add(const AuthEvent.deleteAccount());
                                    },
                                  ),
                                );
                              },
                            ),
                          Divider(
                            key: HomeKey.sidebarAccountDivider,
                            color: white.withValues(alpha: 0.25),
                          ),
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
                              AccountConfirmationDialog.show(
                                context,
                                (dialogContext) => LogoutConfirmContent(
                                  onLogoutConfirmed: () {
                                    Navigator.of(dialogContext).pop();
                                    auth.add(const AuthEvent.loggedOut());
                                  },
                                ),
                              );
                            },
                          ),
                          const AppCurrentVersion(
                            compact: true,
                            versionTextKey: HomeKey.sidebarVersion,
                          ),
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
