import 'dart:async';

import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';

enum _PackStatus { checking, available, downloading, installed, failed }

const _voiceNames = {
  'en': 'Eleanor · English',
  'es': 'Alex · Español',
  'fr': 'Siwis · Français',
  'zh': 'Chaowen · 普通话',
  'ja': 'F2 · 日本語',
  'ko': 'Ppaso · 한국어',
};

final class FilmVoiceSheet extends StatefulWidget {
  const FilmVoiceSheet({
    required this.pack,
    required this.onPreview,
    this.onStopPreview,
    this.onRemove,
    super.key,
  });

  final FilmVoicePackStore pack;
  final Future<void> Function() onPreview;
  final Future<void> Function()? onStopPreview;
  final Future<void> Function()? onRemove;

  @override
  State<FilmVoiceSheet> createState() => _FilmVoiceSheetState();
}

class _FilmVoiceSheetState extends State<FilmVoiceSheet> {
  _PackStatus _status = _PackStatus.checking;
  CancelToken? _download;
  double _progress = 0;
  bool _previewing = false;
  bool _previewFailed = false;
  bool _removeFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_checkPack());
  }

  Future<void> _checkPack() async {
    try {
      final installed = await widget.pack.isInstalled();
      if (mounted) {
        setState(
          () => _status = installed
              ? _PackStatus.installed
              : _PackStatus.available,
        );
      }
    } catch (_) {
      if (mounted) setState(() => _status = _PackStatus.failed);
    }
  }

  Future<void> _install() async {
    if (_download != null) return;
    final token = CancelToken();
    _download = token;
    setState(() {
      _progress = 0;
      _status = _PackStatus.downloading;
    });
    try {
      await widget.pack.install(
        cancelToken: token,
        onProgress: (bytes) {
          if (!mounted || token.isCancelled) return;
          final progress = (bytes / widget.pack.downloadBytes).clamp(0.0, 1.0);
          if (progress - _progress >= .01 || progress == 1) {
            setState(() => _progress = progress);
          }
        },
      );
      if (mounted) setState(() => _status = _PackStatus.installed);
    } catch (_) {
      if (mounted) {
        setState(
          () => _status = token.isCancelled
              ? _PackStatus.available
              : _PackStatus.failed,
        );
      }
    } finally {
      _download = null;
    }
  }

  Future<void> _remove() async {
    setState(() {
      _status = _PackStatus.checking;
      _previewFailed = false;
      _removeFailed = false;
    });
    try {
      await widget.onRemove?.call();
      await widget.pack.remove();
      if (mounted) setState(() => _status = _PackStatus.available);
    } catch (_) {
      if (mounted) {
        setState(() {
          _status = _PackStatus.installed;
          _removeFailed = true;
        });
      }
    }
  }

  Future<void> _preview() async {
    if (_previewing) {
      await widget.onStopPreview?.call();
      return;
    }
    setState(() {
      _previewing = true;
      _previewFailed = false;
      _removeFailed = false;
    });
    try {
      await widget.onPreview();
    } catch (_) {
      if (mounted) setState(() => _previewFailed = true);
    } finally {
      if (mounted) setState(() => _previewing = false);
    }
  }

  @override
  void dispose() {
    _download?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final text = context.textTheme;
    final size = NumberFormat.decimalPatternDigits(
      locale: l10n.localeName,
      decimalDigits: 1,
    ).format(widget.pack.downloadBytes / 1000000);
    final percent = NumberFormat.percentPattern(
      l10n.localeName,
    ).format(_progress);
    final status = switch (_status) {
      _PackStatus.checking => l10n.filmVoiceChecking,
      _PackStatus.available => l10n.filmVoiceDownloadSize(size),
      _PackStatus.downloading => l10n.filmVoiceDownloading(percent),
      _PackStatus.installed when _previewFailed => l10n.filmVoicePreviewFailed,
      _PackStatus.installed when _removeFailed => l10n.filmVoiceRemoveFailed,
      _PackStatus.installed => l10n.filmVoiceInstalled,
      _PackStatus.failed => l10n.filmVoiceDownloadFailed,
    };
    return Material(
      key: FilmKey.voiceSheet,
      color: colors.surface.overlay,
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.filmVoiceTitle,
                style: text.body.text1.semibold.copyWith(
                  color: colors.text.onOverlay,
                ),
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                _voiceNames[widget.pack.locale] ?? l10n.filmVoiceVietnamese,
                key: FilmKey.voiceName,
                style: text.body.text2.medium.copyWith(
                  color: colors.text.onOverlay,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Semantics(
                liveRegion: _status != _PackStatus.downloading,
                child: Text(
                  status,
                  key: FilmKey.voiceStatus,
                  style: text.body.text4.copyWith(
                    color: colors.text.onOverlaySecondary,
                  ),
                ),
              ),
              if (_status != _PackStatus.checking)
                SizedBox(height: AppSpacing.lg),
              if (_status == _PackStatus.downloading) ...[
                LinearProgressIndicator(
                  value: _progress,
                  color: colors.text.accent,
                ),
                SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.commonCancel,
                  onPressed: () => _download?.cancel(),
                  variant: AppButtonVariant.outline,
                  buttonKey: FilmKey.voiceCancel,
                  wrapLabel: true,
                ),
              ] else if (_status == _PackStatus.available ||
                  _status == _PackStatus.failed)
                AppButton(
                  label: _status == _PackStatus.failed
                      ? l10n.tryAgain
                      : l10n.filmVoiceDownload,
                  onPressed: _install,
                  buttonKey: FilmKey.voiceDownload,
                  wrapLabel: true,
                )
              else if (_status == _PackStatus.installed) ...[
                AppButton(
                  label: _previewing
                      ? l10n.filmVoiceStopPreview
                      : l10n.filmVoicePreview,
                  onPressed: _preview,
                  buttonKey: FilmKey.voicePreview,
                  wrapLabel: true,
                ),
                if (!widget.pack.isBundled) ...[
                  SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: l10n.filmVoiceRemove,
                    onPressed: _previewing ? null : _remove,
                    variant: AppButtonVariant.outline,
                    buttonKey: FilmKey.voiceRemove,
                    wrapLabel: true,
                  ),
                ],
              ],
              SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.filmVoiceClose,
                onPressed: () => Navigator.of(context).pop(),
                variant: AppButtonVariant.link,
                buttonKey: FilmKey.voiceClose,
                wrapLabel: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
