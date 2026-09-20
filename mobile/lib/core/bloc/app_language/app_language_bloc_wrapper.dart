import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';

typedef AppLanguageBuilder =
    Widget Function(BuildContext context, String selectedLanguage);

class AppLanguageBlocWrapper extends StatelessWidget {
  const AppLanguageBlocWrapper({required this.builder, super.key});

  final AppLanguageBuilder builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppLanguageBloc, AppLanguageState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        // Building before restoration finishes would mount the app in the
        // default language and then swap it, flashing the wrong locale.
        if (state is AppLanguageInitial) return const SizedBox.shrink();
        return builder(context, state.languageCode);
      },
    );
  }
}
