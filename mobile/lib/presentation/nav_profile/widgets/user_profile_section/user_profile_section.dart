import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/nav_profile/widgets/user_profile_section/app_circular_avatar.dart';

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
            AppCircularAvatar(
              key: NavProfileKey.avatar,
              avatarUrl: avatarUrl,
              initialName: initial,
            ),
            SizedBox(width: context.w(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayName,
                    key: NavProfileKey.username,
                    style: context.textTheme.body.text2Intrinsic.medium
                        .copyWith(color: context.appColors.text.base.white),
                  ),
                  SizedBox(height: context.r(2)),
                  Text(
                    user?.email ?? '',
                    key: NavProfileKey.userEmail,
                    style: context.textTheme.body.text5Mono.copyWith(
                      color: context.appColors.text.base.whiteSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
