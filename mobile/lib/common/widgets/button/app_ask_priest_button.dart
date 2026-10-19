import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Compact ornate "ask the priest" action shared by cycle and calendar views.
///
/// Navigation and analytics stay with the caller through [onPressed]. The
/// optional keys target the real tappable, artwork, and title widgets.
class AppAskPriestButton extends StatelessWidget {
  const AppAskPriestButton({
    required this.label,
    required this.onPressed,
    this.actionKey,
    this.artKey,
    this.titleKey,
    super.key,
  }) : description = null,
       descriptionKey = null;

  /// Wide action and caption from Figma `2574:28560`, retaining caller-owned
  /// navigation and the compact Cycles variant above.
  const AppAskPriestButton.guidance({
    required this.label,
    required this.onPressed,
    required this.description,
    this.actionKey,
    this.artKey,
    this.titleKey,
    this.descriptionKey,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final Key? actionKey;
  final Key? artKey;
  final Key? titleKey;
  final String? description;
  final Key? descriptionKey;

  @override
  Widget build(BuildContext context) {
    if (description case final caption?) {
      return Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 358),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: (constraints.maxWidth - 16).clamp(0, 342),
                    child: _button(context),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                caption,
                key: descriptionKey,
                textAlign: TextAlign.center,
                style: context.textTheme.body.text5Intrinsic128.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return _button(context);
  }

  Widget _button(BuildContext context) {
    final guidance = description != null;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        key: actionKey,
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: guidance ? 0 : 202,
            minHeight: guidance ? 52 : 48,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                top: guidance ? 0 : 1,
                bottom: guidance ? 0 : 1,
                child: guidance
                    ? Assets.images.lifeCycles.priestGuidanceBackground.image(
                        key: artKey,
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      )
                    : Assets.images.lifeCycles.askPriestBackground.svg(
                        key: artKey,
                        fit: BoxFit.fill,
                      ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: guidance ? 15.76 : 13,
                ),
                child: ShaderMask(
                  shaderCallback: AppGradients.lifeCycleActionText.createShader,
                  blendMode: BlendMode.srcIn,
                  child: Text(
                    label,
                    key: titleKey,
                    textAlign: TextAlign.center,
                    style: context.textTheme.body.text3Intrinsic.medium,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
