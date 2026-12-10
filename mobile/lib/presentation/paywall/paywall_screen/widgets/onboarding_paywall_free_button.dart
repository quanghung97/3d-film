import 'package:flutter/material.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';

class OnboardingPaywallFreeButton extends StatelessWidget {
  const OnboardingPaywallFreeButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AppButton(
    buttonKey: PaywallKey.continueWithFreeButton,
    label: AppLocalizations.of(context)!.continueWithFree,
    size: AppButtonSize.l,
    variant: AppButtonVariant.glassSecondary,
    wrapLabel: true,
    onPressed: onPressed,
  );
}
