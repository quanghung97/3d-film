import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_text_styles.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Static "I agree to the Terms & Privacy Policy" copy shown next to the
/// login checkbox. Plain text for now — wire up real Terms/Privacy URLs via
/// `url_launcher` when they exist.
class TermsAgreementLabel extends StatelessWidget {
  const TermsAgreementLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Text(l10n.loginTermsAgreement, style: AppTextStyles.bodySmall);
  }
}
