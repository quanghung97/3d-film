import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

/// Matches the basic-info API's saved-profile language precedence.
String lifeMapBasicInfoLanguage(BuildContext context) {
  final saved = context.watch<AuthBloc?>()?.state.user?.language;
  if (saved == 'vi' || saved == 'en') return saved!;
  return Localizations.localeOf(context).languageCode == 'vi' ? 'vi' : 'en';
}

AstrologyMode lifeMapBasicInfoMode(BuildContext context) =>
    context.watch<AuthBloc?>()?.state.user?.astrologyMode ??
    context.appThemeAssets.mode;
