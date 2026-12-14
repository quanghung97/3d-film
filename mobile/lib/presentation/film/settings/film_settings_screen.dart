import 'dart:async';

import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/film/film_preferences.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_device_voices.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/settings/widgets/film_preference_assets.dart';
import 'package:astara/presentation/film/settings/widgets/film_preference_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Film-specific settings (Figma 3242:7423).
class FilmSettingsScreen extends StatefulWidget {
  const FilmSettingsScreen({
    required this.voice,
    required this.lineStyle,
    required this.onVoiceChanged,
    required this.onStyleChanged,
    super.key,
  });

  final FilmReadingVoice voice;
  final FilmLineStyle lineStyle;
  final Future<void> Function(FilmReadingVoice, ValueChanged<double>)?
  onVoiceChanged;
  final Future<void> Function(FilmLineStyle)? onStyleChanged;

  @override
  State<FilmSettingsScreen> createState() => _FilmSettingsScreenState();
}

class _FilmSettingsScreenState extends State<FilmSettingsScreen> {
  late FilmReadingVoice _voice = widget.voice;
  late FilmLineStyle _style = widget.lineStyle;
  bool _openingVoice = false;

  Future<void> _pickVoice() async {
    final change = widget.onVoiceChanged;
    if (change == null || _openingVoice) return;
    _openingVoice = true;
    final voices = await filmVoiceOptions(
      _voice.locale,
      preferredVoice: _voice.name,
    );
    _openingVoice = false;
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final l10n = AppLocalizations.of(context)!;
    final next = await FilmPreferencePicker.show<FilmReadingVoice>(
      context,
      (_) => FilmPreferencePicker(
        title: l10n.settingsReadingVoiceTitle,
        options: voices,
        selected:
            voices.where((voice) => voice.name == _voice.name).firstOrNull ??
            voices.first,
        imageSize: 152,
        slideGap: 32,
        optionId: (voice) => voice.name,
        artwork: (voice) => voice.artwork.image(fit: BoxFit.contain),
        label: (context, voice) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                voice.displayName,
                style: _mono(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(width: AppSpacing.xs),
            voice.flag.svg(width: context.w(22), height: context.h(15)),
          ],
        ),
        progressMessage: l10n.filmVoiceDownloadStay,
        onChange: change,
      ),
    );
    if (mounted && next != null) setState(() => _voice = next);
  }

  Future<void> _pickStyle() async {
    final change = widget.onStyleChanged;
    if (change == null) return;
    final l10n = AppLocalizations.of(context)!;
    final next = await FilmPreferencePicker.show<FilmLineStyle>(
      context,
      (_) => FilmPreferencePicker(
        title: l10n.filmLineColor,
        options: FilmLineStyle.values,
        selected: _style,
        imageSize: 96,
        slideGap: 64,
        optionId: (style) => style.name,
        artwork: (style) => style.artwork.image(fit: BoxFit.contain),
        label: (context, style) => Text(
          style.title(l10n),
          style: _mono(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        onChange: (style, _) => change(style),
      ),
    );
    if (mounted && next != null) setState(() => _style = next);
  }

  TextStyle _mono(BuildContext context) => context.textTheme.body.text4Mono
      .copyWith(color: context.appColors.text.base.whiteSecondary);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        key: FilmKey.settings,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0F0F0F), Color(0xFF0F0F0F), Color(0xFF30281D)],
              stops: [0, .76, 1],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.w(560)),
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  children: [
                    //* Settings Header Section: Back to the live Film scene.
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      child: Row(
                        children: [
                          FilmControl(
                            header: true,
                            icon: Icons.chevron_left,
                            controlKey: FilmKey.settingsBack,
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              l10n.filmSettingsTitle,
                              style: context
                                  .textTheme
                                  .body
                                  .text2Intrinsic
                                  .medium
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxl),
                    //* Film Preferences Section: Select a voice or line palette.
                    _row(
                      context,
                      FilmKey.settingsVoice,
                      l10n.filmSettingsVoice,
                      _voice.displayName,
                      widget.onVoiceChanged == null
                          ? null
                          : () => unawaited(_pickVoice()),
                    ),
                    _row(
                      context,
                      FilmKey.settingsStyle,
                      l10n.filmSettingsStyle,
                      _style.title(l10n),
                      widget.onStyleChanged == null
                          ? null
                          : () => unawaited(_pickStyle()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    Key key,
    String title,
    String value,
    VoidCallback? onTap,
  ) {
    return ListTile(
      key: key,
      contentPadding: EdgeInsets.zero,
      minTileHeight: context.h(61),
      title: Text(
        title,
        style: context.textTheme.body.text4Medium.copyWith(color: Colors.white),
      ),
      subtitle: Text(
        value,
        style: context.textTheme.body.text5Mono.copyWith(
          color: const Color(0xCCFFFFFF),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        size: context.r(18),
        color: Colors.white,
      ),
      onTap: onTap,
    );
  }
}
