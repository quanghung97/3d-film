import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/common/widgets/loading/app_loading.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_reading_length_card.dart';

class SettingReadingDepthScreen extends StatelessWidget {
  const SettingReadingDepthScreen({required this.createPreferences, super.key});

  /// Builds the bloc this route owns, supplied by the route composition
  /// boundary in `app_router.dart`.
  final InterpretationPreferencesBloc Function() createPreferences;

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthBloc>().state.user!;

    return BlocProvider(
      create: (_) => createPreferences()
        ..add(
          InterpretationPreferencesInitial(readingDepth: user.readingLength),
        ),
      child: const _SettingReadingDepthView(),
    );
  }
}

class _SettingReadingDepthView extends StatelessWidget {
  const _SettingReadingDepthView();

  void _onChanged(BuildContext context, ReadingDepthEnum depth) {
    context.read<InterpretationPreferencesBloc>().add(
      InterpretationPreferencesReadingDepthChanged(depth),
    );
  }

  Future<void> _onPaidOptionSelected(
    BuildContext context,
    ReadingDepthEnum depth, {
    required bool isPro,
  }) async {
    if (isPro) {
      _onChanged(context, depth);
      return;
    }

    final result = await context.push(Routes.paywall);

    if (result is PaywallResult &&
        result.verified &&
        result.snapshot != null &&
        context.mounted) {
      _onChanged(context, depth);
    }
  }

  void _onSubmitReadingDepthListener(
    BuildContext context,
    InterpretationPreferencesState state,
  ) {
    if (state.status.isLoading) {
      AppLoading.show();
    } else {
      AppLoading.dismiss(context);
      final l10n = AppLocalizations.of(context)!;
      if (state.status.isFailure) {
        AppToast.show(message: state.error.displayMessageOrGeneric(l10n));
      } else if (state.status.isSuccess) {
        if (state.user case final updatedUser?) {
          context.read<AuthBloc>().add(
            AuthEvent.userUpdated(user: updatedUser),
          );
        }
        AppToast.show(message: l10n.updateSuccess);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<
      InterpretationPreferencesBloc,
      InterpretationPreferencesState
    >(
      listener: _onSubmitReadingDepthListener,
      listenWhen: (previous, current) => previous.status != current.status,
      buildWhen: (previous, current) =>
          previous.readingDepth != current.readingDepth ||
          previous.status != current.status,
      builder: (context, state) {
        final selected = state.readingDepth;

        return AppScaffold(
          title: l10n.settingsReadingDepthTitle,
          body: Column(
            children: [
              Text(
                l10n.onboardingLifeMapDetailLevelDescription,
                style: context.textTheme.body.text4.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
              24.verticalSpace,
              BlocBuilder<AuthBloc, AuthState>(
                buildWhen: (previous, current) => previous != current,
                builder: (context, authState) {
                  final isPro = authState.user?.isPro ?? false;

                  return Expanded(
                    child: ListView.separated(
                      key: SettingReadingDepthKey.readingDepthScrollView,
                      padding: EdgeInsets.only(bottom: 20.h),
                      itemCount: ReadingDepthEnum.values.length,
                      separatorBuilder: (_, _) => SizedBox(height: 16.h),
                      itemBuilder: (context, index) {
                        final value = ReadingDepthEnum.values[index];
                        return OnboardingReadingDepthCard(
                          cardKey: SettingReadingDepthKey.readingDepthOption(
                            value.name,
                          ),
                          lockKey: SettingReadingDepthKey.readingDepthLock(
                            value.name,
                          ),
                          title: value.title(l10n),
                          description: value.description(l10n),
                          selected: value == selected,
                          pro: value != ReadingDepthEnum.brief,
                          locked: value != ReadingDepthEnum.brief && !isPro,
                          onTap: switch (value) {
                            ReadingDepthEnum.brief => () => _onChanged(
                              context,
                              value,
                            ),
                            ReadingDepthEnum.balanced ||
                            ReadingDepthEnum.deep =>
                              () => _onPaidOptionSelected(
                                context,
                                value,
                                isPro: isPro,
                              ),
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class SettingReadingDepthKey {
  static const readingDepthScrollView = Key('readingDepthScrollView');

  static Key readingDepthOption(String name) => Key('readingDepthOption_$name');
  static Key readingDepthLock(String name) => Key('readingDepthLock_$name');
}
