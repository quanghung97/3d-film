import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// One action in an [AppSelectionToolbar].
@immutable
final class AppSelectionToolbarAction {
  const AppSelectionToolbarAction({
    required this.label,
    required this.onPressed,
    this.actionKey,
  });

  final String label;
  final VoidCallback onPressed;

  /// Key for the action's tappable surface, supplied by the owning feature.
  final Key? actionKey;
}

/// The floating toolbar over selected text (Figma `Tool_action`,
/// `2170:22878`): its actions side by side between hairline dividers on a
/// frosted `bg-input-disable` pill. The action under the finger lights up in
/// `bg-unactive`, the component's `Select` variant.
///
/// At least as wide as the design's 196px, with the last action taking any
/// spare width; longer localized labels widen it instead of clipping.
class AppSelectionToolbar extends StatelessWidget {
  const AppSelectionToolbar({required this.actions, super.key});

  final List<AppSelectionToolbarAction> actions;

  /// Figma's background blur of 10 is a radius; Flutter takes a sigma of half
  /// that.
  static const _blurSigma = 5.0;
  static const _minWidth = 196.0;
  static const _horizontalInset = 6.0;
  static const _actionPadding = 8.0;
  static const _dividerGap = 4.0;

  /// The width this toolbar will lay out at for [actions] in [context], so a
  /// caller can keep it on screen before it is built.
  static double widthOf(
    BuildContext context,
    List<AppSelectionToolbarAction> actions,
  ) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    var width = _horizontalInset.r * 2;
    for (final (index, action) in actions.indexed) {
      if (index > 0) width += _dividerGap.r * 2 + 1;
      painter
        ..text = TextSpan(text: action.label, style: _labelStyle(context))
        ..layout();
      width += _actionPadding.r * 2 + painter.width;
    }
    painter.dispose();
    return math.max(width, _minWidth.r);
  }

  static TextStyle _labelStyle(BuildContext context) => context
      .textTheme
      .body
      .text4Normal140
      .copyWith(color: context.appColors.text.base.white);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radius = BorderRadius.circular(48.r);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.input.disabledBackground,
            borderRadius: radius,
          ),
          // `Default` insets its 28px actions 6px all round; `Select` insets
          // its 32px pressed pill 4px. Actions keep the pill's height, so the
          // resting labels sit where `Default` puts them.
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _horizontalInset.r,
              vertical: 4.r,
            ),
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: (_minWidth - _horizontalInset * 2).r,
                ),
                child: Row(
                  children: [
                    for (final (index, action) in actions.indexed) ...[
                      if (index > 0)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: _dividerGap.r,
                          ),
                          child: SizedBox(
                            width: 1,
                            height: 28.r,
                            child: ColoredBox(
                              color: colors.stroke.strokeColor3,
                            ),
                          ),
                        ),
                      if (index == actions.length - 1)
                        Expanded(child: _ToolbarAction(action: action))
                      else
                        _ToolbarAction(action: action),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolbarAction extends StatefulWidget {
  const _ToolbarAction({required this.action});

  final AppSelectionToolbarAction action;

  @override
  State<_ToolbarAction> createState() => _ToolbarActionState();
}

class _ToolbarActionState extends State<_ToolbarAction> {
  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final action = widget.action;

    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: action.onPressed,
        child: Container(
          key: action.actionKey,
          height: 32.r,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: AppSelectionToolbar._actionPadding.r,
          ),
          decoration: _pressed
              ? BoxDecoration(
                  color: colors.bg.unactive,
                  borderRadius: BorderRadius.circular(24.r),
                )
              : null,
          child: Text(
            action.label,
            maxLines: 1,
            style: AppSelectionToolbar._labelStyle(context),
          ),
        ),
      ),
    );
  }
}
