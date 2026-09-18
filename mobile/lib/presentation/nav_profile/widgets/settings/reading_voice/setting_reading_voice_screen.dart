import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/reading_voice/bloc/interpretation_preferences_bloc.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice_options.dart';
import 'package:lifelight/presentation/onboarding/interests/widgets/onboarding_reading_voice_card.dart';

class SettingReadingVoiceScreen extends StatelessWidget {
  const SettingReadingVoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthBloc>().state.user!;

    return BlocProvider(
      create: (_) => sl<InterpretationPreferencesBloc>()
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
  ) {}

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<
      InterpretationPreferencesBloc,
      InterpretationPreferencesState
    >(
      buildWhen: (previous, current) =>
          previous.readingVoice != current.readingVoice ||
          previous.status != current.status,
      builder: (context, state) {
        final selected = state.readingVoice;

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                key: SettingReadingVoiceKey.readingVoiceScrollView,
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
                itemCount: ReadingVoiceEnum.values.length,
                separatorBuilder: (_, _) => 16.verticalSpace,
                itemBuilder: (context, index) {
                  final voice = ReadingVoiceEnum.values[index];

                  return OnboardingReadingVoiceCard(
                    key: SettingReadingVoiceKey.readingVoiceOption(voice.name),
                    title: voice.title(l10n),
                    description: voice.description(l10n),
                    selected: voice == selected,
                    onTap: () => _onChanged(context, voice),
                  );
                },
              ),
            ),
          ],
        );
      },
      listener: _onSubmitReadingVoiceListener,
    );
  }
}

class SettingReadingVoiceKey {
  static const readingVoiceScrollView = Key('readingVoiceScrollView');

  static Key readingVoiceOption(String name) => Key('readingVoiceOption_$name');
}
