import 'dart:math' as math;

import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// A single carousel shared by the two Film settings sheets.
class FilmPreferencePicker<T extends Enum> extends StatefulWidget {
  const FilmPreferencePicker({
    required this.title,
    required this.options,
    required this.selected,
    required this.imageSize,
    required this.slideGap,
    required this.bottomGap,
    required this.label,
    required this.artwork,
    required this.onChange,
    this.progressMessage,
    super.key,
  });

  final String title;
  final List<T> options;
  final T selected;
  final double imageSize;
  final double slideGap;
  final double bottomGap;
  final Widget Function(BuildContext, T) label;
  final Widget Function(T) artwork;
  final Future<void> Function(T, ValueChanged<double>) onChange;
  final String? progressMessage;

  @override
  State<FilmPreferencePicker<T>> createState() =>
      _FilmPreferencePickerState<T>();
}

class _FilmPreferencePickerState<T extends Enum>
    extends State<FilmPreferencePicker<T>> {
  static const _centerCycle = 40;
  late int _index =
      widget.options.length * _centerCycle +
      widget.options.indexOf(widget.selected);
  late final _controller = PageController(
    initialPage: _index,
    viewportFraction: (widget.imageSize + widget.slideGap) / 364,
  );
  bool _saving = false;
  bool _failed = false;
  double _progress = 0;

  T get _choice => widget.options[_index % widget.options.length];

  Future<void> _confirm() async {
    if (_saving) return;
    final choice = _choice;
    setState(() {
      _saving = true;
      _failed = false;
      _progress = 0;
    });
    try {
      await widget.onChange(choice, (progress) {
        if (mounted) setState(() => _progress = progress);
      });
      if (mounted) Navigator.of(context).pop(choice);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final image = context.r(widget.imageSize);
    final labelStyle = context.textTheme.body.text4Mono;
    final labelSpace = math.max(
      context.h(20),
      MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) *
          labelStyle.height!,
    );
    final footerPadding = context.h(25);
    final bottom = math.max(
      context.h(widget.bottomGap),
      MediaQuery.paddingOf(context).bottom - footerPadding,
    );
    final edgeFade = context.w(83);
    final colors = context.appColors;
    return PopScope(
      canPop: !_saving,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(context.w(13), 0, context.w(13), bottom),
          child: Material(
            color: const Color(0xFF161616),
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: colors.border.onOverlay,
                width: context.r(1),
              ),
              borderRadius: BorderRadius.circular(context.r(32)),
            ),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  //* Preference Header Section: Picker title and close.
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.w(25),
                      context.h(20),
                      context.w(21),
                      context.h(21),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.title,
                            style: context.textTheme.body.text3Intrinsic.medium
                                .copyWith(color: const Color(0xFFEEEEEE)),
                          ),
                        ),
                        FilmControl(
                          header: true,
                          bare: true,
                          icon: Icons.close,
                          controlKey: FilmKey.preferenceClose,
                          tooltip: l10n.filmVoiceClose,
                          onTap: _saving
                              ? null
                              : () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  //* Preference Carousel Section: Artwork and label move as a single slide.
                  SizedBox(
                    height: image + AppSpacing.xl + labelSpace,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) {
                        final edge = math.min(edgeFade / bounds.width, .5);
                        return LinearGradient(
                          colors: const [
                            Colors.transparent,
                            Colors.white,
                            Colors.white,
                            Colors.transparent,
                          ],
                          stops: [0, edge, 1 - edge, 1],
                        ).createShader(bounds);
                      },
                      child: PageView.builder(
                        key: FilmKey.preferenceCarousel,
                        controller: _controller,
                        itemCount: widget.options.length * _centerCycle * 2,
                        physics: _saving
                            ? const NeverScrollableScrollPhysics()
                            : null,
                        onPageChanged: (index) =>
                            setState(() => _index = index),
                        itemBuilder: (context, index) {
                          final option =
                              widget.options[index % widget.options.length];
                          return AnimatedBuilder(
                            animation: _controller,
                            child: Semantics(
                              key: FilmKey.preferenceOption(option.name),
                              selected: index == _index,
                              button: true,
                              child: GestureDetector(
                                onTap: _saving || index == _index
                                    ? null
                                    : () {
                                        if (reduceMotion) {
                                          _controller.jumpToPage(index);
                                        } else {
                                          _controller.animateToPage(
                                            index,
                                            duration: const Duration(
                                              milliseconds: 240,
                                            ),
                                            curve: Curves.easeOutCubic,
                                          );
                                        }
                                      },
                                child: Column(
                                  children: [
                                    SizedBox.square(
                                      dimension: image,
                                      child: widget.artwork(option),
                                    ),
                                    SizedBox(height: AppSpacing.xl),
                                    Flexible(
                                      child: widget.label(context, option),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            builder: (context, child) {
                              final page =
                                  _controller.hasClients &&
                                      _controller.position.haveDimensions
                                  ? _controller.page ?? _index.toDouble()
                                  : _index.toDouble();
                              final distance = (page - index).abs().clamp(
                                0.0,
                                1.0,
                              );
                              return Opacity(
                                opacity: 1 - distance * .32,
                                child: Transform.scale(
                                  scale: reduceMotion ? 1 : 1 - distance * .125,
                                  child: child,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                  //* Preference Actions Section: Confirm the centered selection.
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.w(25),
                      AppSpacing.xl,
                      context.w(25),
                      footerPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilmControl(
                          label: l10n.filmPreferenceChange,
                          controlKey: FilmKey.preferenceChange,
                          onTap: _saving ? null : _confirm,
                        ),
                        if ((_saving && widget.progressMessage != null) ||
                            _failed) ...[
                          if (_saving)
                            SizedBox(
                              height: AppSpacing.lg,
                              child: Center(
                                child: LinearProgressIndicator(
                                  key: FilmKey.preferenceProgress,
                                  minHeight: context.h(2),
                                  value: _progress == 0
                                      ? null
                                      : math.min(1, _progress),
                                ),
                              ),
                            )
                          else
                            SizedBox(height: AppSpacing.lg),
                          Text(
                            _failed
                                ? widget.progressMessage == null
                                      ? l10n.filmLoadFailed
                                      : l10n.filmVoiceDownloadFailed
                                : widget.progressMessage!,
                            textAlign: TextAlign.center,
                            style: context.textTheme.body.text5Mono.copyWith(
                              color: colors.text.base.whiteSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
