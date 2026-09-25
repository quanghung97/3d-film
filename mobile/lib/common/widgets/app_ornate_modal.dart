import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// One CTA rendered by [AppOrnateModal].
class AppOrnateModalAction {
  const AppOrnateModalAction({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.actionKey,
  });

  final String label;
  final VoidCallback onPressed;
  final AppButtonVariant variant;

  /// The owning feature's key for this button (testing.md — shared widgets
  /// accept explicit keys rather than importing feature key utilities).
  final Key? actionKey;
}

/// Reusable content for `AppDialogWrapper.showOrnamentalDialog`'s ornate
/// dialog frame (Flow G N-4): a title, a description, and 1-2 CTAs stacked
/// vertically. Covers all three Flow G confirmation modals: [actions] with
/// one entry renders the single-CTA layout (G-20 delete-confirm); two
/// entries render the stacked two-CTA layout (G-21 save-confirm, G-22
/// cancel), first action on top.
class AppOrnateModal extends StatelessWidget {
  const AppOrnateModal({
    required this.title,
    required this.description,
    required this.actions,
    this.axis = Axis.vertical,
    this.titleKey,
    this.descriptionKey,
    super.key,
  }) : assert(
         actions.length == 1 || actions.length == 2,
         'AppOrnateModal renders either a single CTA or two stacked CTAs',
       );

  final String title;
  final String description;
  final List<AppOrnateModalAction> actions;

  /// How two [actions] are arranged. Figma stacks them for the save-confirm
  /// (`355:11736`, buttons at y=468/524) and cancel (`860:8022`, y=473/533)
  /// modals, but places them side by side for delete-confirm (`355:11549`,
  /// two 150dp buttons at x=42/200). Ignored for a single action.
  final Axis axis;

  final Key? titleKey;
  final Key? descriptionKey;

  @override
  Widget build(BuildContext context) {
    final body = context.textTheme.body;
    final textColors = context.appColors.text;

    return Padding(
      // Figma `355:11549`: the ornate frame spans y=194..650 but its title
      // starts at y=365 — the copy sits in the lower half, clear of the
      // frame's decorative crest, rather than centred in the frame.
      // All three modals put their title at y≈365 and description at y≈405;
      // only the CTA block moves, following the description's height. So the
      // top inset is fixed, not the CTA position.
      padding: EdgeInsets.fromLTRB(24.w, 171.h, 24.w, 16.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              key: titleKey,
              textAlign: TextAlign.center,
              style: body.text1Intrinsic.semibold.copyWith(
                color: textColors.base.white,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              description,
              key: descriptionKey,
              textAlign: TextAlign.center,
              style: body.text4Intrinsic.copyWith(color: textColors.base.white),
            ),
            SizedBox(height: AppSpacing.lg),
            if (axis == Axis.horizontal && actions.length == 2)
              Row(
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) SizedBox(width: AppSpacing.sm),
                    Expanded(child: _button(actions[i])),
                  ],
                ],
              )
            else
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) SizedBox(height: AppSpacing.sm),
                SizedBox(width: double.infinity, child: _button(actions[i])),
              ],
          ],
        ),
      ),
    );
  }

  Widget _button(AppOrnateModalAction action) => AppButton(
    buttonKey: action.actionKey,
    label: action.label,
    variant: action.variant,
    onPressed: action.onPressed,
  );
}
