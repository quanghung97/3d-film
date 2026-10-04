import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/nav_profile/widgets/user_profile_section/app_circular_avatar.dart';

class UserProfileSection extends StatelessWidget {
  const UserProfileSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous != current && current is AuthAuthenticated,
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        final avatarUrl = user?.avatarUrl;
        final displayName = user?.name?.trim() ?? '';
        final initial = displayName.isNotEmpty
            ? displayName.characters.first.toUpperCase()
            : '?';

        return Row(
          children: [
            //* Circle Avatar with border container
            AppCircularAvatar(avatarUrl: avatarUrl, initialName: initial),

            SizedBox(width: 16.w),
            //* User information column
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? '',
                  key: NavProfileKey.username,
                  style: context.textTheme.body.text2Intrinsic.medium.copyWith(
                    color: context.appColors.text.base.white,
                  ),
                ),
                2.verticalSpace,
                Text(
                  user?.email ?? '',
                  key: NavProfileKey.userEmail,
                  style: context.textTheme.body.text5Intrinsic128.copyWith(
                    color: context.appColors.text.base.whiteSecondary,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
