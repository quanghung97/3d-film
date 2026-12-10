import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_interest_chip.dart';

/// Displays the selectable life-domain chips for the interests step.
class OnboardingInterestsCard extends StatelessWidget {
  const OnboardingInterestsCard({
    required this.selected,
    required this.onInterestToggled,
    super.key,
  });

  /// Interests currently rendered as selected.
  final List<InterpretationDomain> selected;

  /// Called when a chip is tapped.
  final ValueChanged<InterpretationDomain> onInterestToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KeyedSubtree(
      key: OnboardingKey.interestsCard,
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          key: OnboardingKey.interestsCatalog,
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            _interestOption(InterpretationDomain.health, l10n),
            _interestOption(InterpretationDomain.career, l10n),
            _interestOption(InterpretationDomain.finance, l10n),
            _interestOption(InterpretationDomain.spiritual, l10n),
            _interestOption(InterpretationDomain.love, l10n),
          ],
        ),
      ),
    );
  }

  Widget _interestOption(InterpretationDomain value, AppLocalizations l10n) =>
      OnboardingInterestChip(
        key: OnboardingKey.interestOption(value.name),
        label: value.displayName(l10n),
        labelKey: OnboardingKey.interestLabel(value.name),
        selected: selected.contains(value),
        onTap: () => onInterestToggled(value),
      );
}
