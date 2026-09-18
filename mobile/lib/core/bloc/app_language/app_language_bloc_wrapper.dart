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
        final selectedLanguage = state.languageCode;
        return builder(context, selectedLanguage);
      },
    );
  }
}
