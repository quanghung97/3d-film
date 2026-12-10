import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Content-sized account confirmation surface used by Profile and Sign In.
class AccountConfirmationDialog extends StatelessWidget {
  const AccountConfirmationDialog({
    required this.title,
    required this.closeKey,
    required this.children,
    this.surfaceKey,
    this.titleKey,
    this.scrollKey,
    super.key,
  });

  final String title;
  final Key closeKey;
  final Key? surfaceKey;
  final Key? titleKey;
  final Key? scrollKey;
  final List<Widget> children;

  static Future<T?> show<T>(BuildContext context, WidgetBuilder builder) =>
      showDialog<T>(
        context: context,
        barrierDismissible: false,
        builder: builder,
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final closeSize = context.r(24);
    return Dialog(
      backgroundColor: const Color(0xFF161616),
      insetPadding: EdgeInsets.symmetric(
        horizontal: context.w(13),
        vertical: AppSpacing.lg,
      ),
      constraints: BoxConstraints(
        // Cap the same readable width on tablets and in landscape.
        maxWidth: context.w(364).clamp(0, 364.0).toDouble(),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.xxl),
        side: BorderSide(color: colors.border.onOverlay, width: context.r(1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        key: surfaceKey,
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    key: titleKey,
                    style: context.textTheme.body.text3Intrinsic.medium
                        .copyWith(color: const Color(0xFFEEEEEE)),
                  ),
                ),
                IconButton(
                  key: closeKey,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  visualDensity: VisualDensity.compact,
                  iconSize: closeSize,
                  onPressed: () => Navigator.of(context).pop(),
                  icon:
                      const SvgGenImage(
                        'assets/icons/account_dialog_close.svg',
                      ).svg(
                        width: closeSize,
                        height: closeSize,
                        excludeFromSemantics: true,
                      ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),
            Flexible(
              child: SingleChildScrollView(
                key: scrollKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum AccountActionStyle { secondary, stay, link }

class AccountDialogAction extends StatelessWidget {
  const AccountDialogAction({
    required this.label,
    required this.onPressed,
    required this.actionKey,
    this.style = AccountActionStyle.secondary,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final Key actionKey;
  final AccountActionStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final stay = style == AccountActionStyle.stay;
    final link = style == AccountActionStyle.link;
    final radius = BorderRadius.circular(AppRadius.full);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: style == AccountActionStyle.secondary
            ? AppColors.onboardingSecondaryActionFill
            : null,
        gradient: stay
            ? const LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  Color(0x74B6935D),
                  Color(0xC70A0C12),
                  Color(0xE606080C),
                ],
                stops: [0, .82, 1],
              )
            : null,
        border: link
            ? null
            : Border.all(
                color: stay
                    ? colors.text.yellow.primary.withValues(alpha: .55)
                    : const Color(0x29FFFFFF),
                width: context.r(1),
              ),
      ),
      child: TextButton(
        key: actionKey,
        style: TextButton.styleFrom(
          foregroundColor: stay
              ? colors.text.yellow.primary
              : link
              ? colors.text.base.whiteSecondary
              : colors.text.base.white,
          textStyle: link
              ? context.textTheme.body.text4Intrinsic
              : context.textTheme.body.text4Medium,
          minimumSize: Size.fromHeight(context.h(44)),
          padding: EdgeInsets.symmetric(
            vertical: context.h(9),
            horizontal: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: radius),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: onPressed,
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
