import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class AppCircularAvatar extends StatelessWidget {
  const AppCircularAvatar({
    required this.avatarUrl, required this.initialName, super.key,
  });

  final String? avatarUrl;
  final String initialName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppConstants.profileAvatarSize.r,
      height: AppConstants.profileAvatarSize.r,
      padding: EdgeInsets.all(1.33.r),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.subtleCardBorder,
      ),
      child: Container(
        padding: EdgeInsets.all(1.r),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.appColors.surface.frame,
        ),
        child: ClipOval(
          child: avatarUrl?.isNotEmpty == true
              ? CachedNetworkImage(
                  imageUrl: avatarUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      const AppCircularProgress(),
                  errorWidget: (context, url, error) =>
                      _AvatarPlaceHolder(initial: initialName),
                )
              : _AvatarPlaceHolder(initial: initialName),
        ),
      ),
    );
  }
}

class _AvatarPlaceHolder extends StatelessWidget {
  const _AvatarPlaceHolder({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Container(
      alignment: Alignment.center,
      color: context.appColors.surface.overlay,
      child: Text(
        initial,
        style: typography.body.text2.medium.copyWith(
          color: context.appColors.text.base.white,
        ),
      ),
    );
  }
}
