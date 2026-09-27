import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/display/astrology_mode_display.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/wrapper/common_bloc_listener.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

class AstrologySystemBottomSheet extends StatelessWidget {
  const AstrologySystemBottomSheet({super.key});

  void _onChangeAstrologyMode(
    BuildContext context,
    UserEntity user,
    AstrologyMode mode,
  ) {
    if (mode == AstrologyMode.vedic && !user.isPro) {
      context.push(Routes.paywall);
      return;
    }

    if (user.astrologyMode == mode) return;

    context.read<InterpretationPreferencesBloc>().add(
      InterpretationPreferencesEvent.changeAstrologyMode(mode: mode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<
      InterpretationPreferencesBloc,
      InterpretationPreferencesState
    >(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) => CommonBlocListener.handle(
        context: context,
        status: state.status,
        onSuccess: () {
          if (state.user case final updatedUser?) {
            context.read<AuthBloc>().add(
              AuthEvent.userUpdated(user: updatedUser),
            );
          }
          AppToast.show(message: l10n.updateSuccess);
          Navigator.of(context).pop();
        },
        onFailure: () {
          AppToast.error(
            message: state.error.displayMessageOrGeneric(l10n),
          );
        },
      ),
      child: AuthUserWrapper(
        builder: (context, user) {
          return Stack(
            key: NavProfileKey.astrologySystemSheet,
            children: [
              const Positioned.fill(child: AppDialogBg(isDark: true)),
              Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                decoration: BoxDecoration(
                  // gradient: context.appColors.bg.gradient,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    40.verticalSpace,
                    Text(
                      l10n.settingsAstrologySystemTitle,
                      style: context.textTheme.body.text2.semibold.copyWith(
                        color: context.appColors.text.base.white,
                      ),
                    ),
                    32.verticalSpace,
                    ...AstrologyMode.values.map((code) {
                      final isVedicOption = code == AstrologyMode.vedic;
                      final canSwap = user.isPro || !isVedicOption;

                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: code == AstrologyMode.values.last ? 0 : 8.h,
                        ),
                        child: _AstrologyModeItem(
                          mode: code,
                          selected: user.astrologyMode == code,
                          canSwap: canSwap,
                          onTap: () =>
                              _onChangeAstrologyMode(context, user, code),
                        ),
                      );
                    }),
                    24.verticalSpace,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AstrologyModeItem extends StatelessWidget {
  const _AstrologyModeItem({
    required this.mode,
    required this.selected,
    required this.canSwap,
    required this.onTap,
  });

  final AstrologyMode mode;
  final bool selected;
  final bool canSwap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final optionKey = mode == AstrologyMode.vedic
        ? NavProfileKey.astrologyVedicOption
        : NavProfileKey.astrologyWesternOption;

    return InkWell(
      key: optionKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(4.r),
      child: Container(
        key: mode == AstrologyMode.vedic
            ? NavProfileKey.astrologyVedicSurface
            : NavProfileKey.astrologyWesternSurface,
        decoration: BoxDecoration(
          color: selected || !canSwap
              ? context.appColors.bg.unactive
              : Colors.transparent,
          borderRadius: BorderRadius.circular(4.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        child: canSwap
            ? _buildContent(context)
            : Opacity(
                key: NavProfileKey.astrologyVedicOverlay,
                opacity: 0.5,
                child: _buildContent(context),
              ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                mode.name.capitalizeFirstLetter,
                key: mode == AstrologyMode.vedic
                    ? NavProfileKey.astrologyVedicTitle
                    : null,
                style: context.textTheme.body.text3.semibold.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
              12.verticalSpace,
              Text(
                mode.description(l10n),
                style: context.textTheme.body.text4.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
            ],
          ),
        ),
        16.horizontalSpace,
        if (!canSwap)
          KeyedSubtree(
            key: NavProfileKey.astrologyVedicLock,
            child: Assets.images.imageCardSelectLock.image(height: 16.h),
          )
        else if (selected)
          Container(
            height: 8.r,
            width: 8.r,
            decoration: BoxDecoration(
              color: context.appColors.text.base.white,
              shape: BoxShape.circle,
              gradient: AppGradients.primaryBorder,
            ),
          ),
      ],
    );
  }
}
