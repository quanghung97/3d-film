import 'package:flutter/material.dart';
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
  });

  final String label;
  final VoidCallback onPressed;
  final Key? actionKey;
  final Key? artKey;
  final Key? titleKey;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        key: actionKey,
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 202, minHeight: 48),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                top: 1,
                bottom: 1,
                child: Assets.images.lifeCycles.askPriestBackground.svg(
                  key: artKey,
                  fit: BoxFit.fill,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 13,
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
