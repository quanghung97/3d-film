import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/common/widgets/loading/app_loading.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_voice_options.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_reading_voice_card.dart';

class SettingReadingVoiceScreen extends StatelessWidget {
  const SettingReadingVoiceScreen({required this.createPreferences, super.key});

  /// Builds the bloc this route owns, supplied by the route composition
  /// boundary in `app_router.dart`.
  final InterpretationPreferencesBloc Function() createPreferences;

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthBloc>().state.user!;

    return BlocProvider(
      create: (_) => createPreferences()
        ..add(
          InterpretationPreferencesInitial(readingVoice: user.readingVoice),
        ),
      child: const _SettingReadingVoiceView(),
    );
  }
}

class _SettingReadingVoiceView extends StatelessWidget {
  const _SettingReadingVoiceView();

  Future<void> _onChanged(BuildContext context, ReadingVoiceEnum voice) async {
    if (voice != ReadingVoiceEnum.beginnerFriendly &&
        !(context.read<AuthBloc>().state.user?.isPro ?? false)) {
      final result = await context.push<PaywallResult>(Routes.paywall);
      if (!context.mounted) return;
      final snapshot = result?.snapshot;
      if (result?.verified != true || snapshot == null || !snapshot.isPro) {
        return;
      }
      context.read<AuthBloc>().add(
        AuthEvent.entitlementSnapshotApplied(snapshot),
      );
    }
    context.read<InterpretationPreferencesBloc>().add(
      InterpretationPreferencesReadingVoiceChanged(voice),
    );
  }

  void _onSubmitReadingVoiceListener(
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
    final voices = ReadingVoiceEnum.values;

    return BlocConsumer<
      InterpretationPreferencesBloc,
      InterpretationPreferencesState
    >(
      listener: _onSubmitReadingVoiceListener,
      listenWhen: (previous, current) => previous.status != current.status,
      buildWhen: (previous, current) =>
          previous.readingVoice != current.readingVoice,
      builder: (context, state) {
        final selected = state.readingVoice;

        return AppScaffold(
          title: l10n.settingsReadingVoiceTitle,
          body: Column(
            children: [
              Text(
                l10n.onboardingReadingVoiceArchetypeDescription,
                style: context.textTheme.body.text4.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
              24.verticalSpace,
              Expanded(
                child: BlocBuilder<AuthBloc, AuthState>(
                  buildWhen: (previous, current) =>
                      previous.user?.isPro != current.user?.isPro,
                  builder: (context, authState) => ListView.separated(
                    key: NavProfileKey.readingVoiceScrollView,
                    padding: EdgeInsets.only(bottom: 20.h),
                    itemCount: voices.length,
                    separatorBuilder: (_, _) => 16.verticalSpace,
                    itemBuilder: (context, index) {
                      final voice = voices[index];

                      return OnboardingReadingVoiceCard(
                        key: NavProfileKey.readingVoiceOption(voice.name),
                        title: voice.title(l10n),
                        description: voice.description(l10n),
                        selected: voice == selected,
                        pro: voice != ReadingVoiceEnum.beginnerFriendly,
                        locked:
                            voice != ReadingVoiceEnum.beginnerFriendly &&
                            !(authState.user?.isPro ?? false),
                        lockKey: NavProfileKey.readingVoiceLock(voice.name),
                        onTap: () => _onChanged(context, voice),
                      );
                    },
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
