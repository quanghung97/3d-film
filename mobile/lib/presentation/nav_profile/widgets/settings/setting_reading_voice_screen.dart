import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice_options.dart';
import 'package:lifelight/presentation/onboarding/interests/widgets/onboarding_reading_voice_card.dart';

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

  void _onChanged(BuildContext context, ReadingVoiceEnum voice) {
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

    return BlocConsumer<
      InterpretationPreferencesBloc,
      InterpretationPreferencesState
    >(
      listener: _onSubmitReadingVoiceListener,
      listenWhen: (previous, current) => previous.status != current.status,
      buildWhen: (previous, current) =>
          previous.readingVoice != current.readingVoice ||
          previous.status != current.status,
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
                child: ListView.separated(
                  key: SettingReadingVoiceKey.readingVoiceScrollView,
                  padding: EdgeInsets.only(bottom: 20.h),
                  itemCount: ReadingVoiceEnum.values.length,
                  separatorBuilder: (_, _) => 16.verticalSpace,
                  itemBuilder: (context, index) {
                    final voice = ReadingVoiceEnum.values[index];

                    return OnboardingReadingVoiceCard(
                      key: SettingReadingVoiceKey.readingVoiceOption(
                        voice.name,
                      ),
                      title: voice.title(l10n),
                      description: voice.description(l10n),
                      selected: voice == selected,
                      onTap: () => _onChanged(context, voice),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SettingReadingVoiceKey {
  static const readingVoiceScrollView = Key('readingVoiceScrollView');

  static Key readingVoiceOption(String name) => Key('readingVoiceOption_$name');
}
