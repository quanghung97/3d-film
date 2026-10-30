import 'package:flutter/material.dart';
import 'package:astara/common/widgets/feature_chip.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';
import 'package:astara/core/theme/app_spacing.dart';

class PaywallFeatureChips extends StatelessWidget {
  const PaywallFeatureChips({
    required this.features,
    this.scrollKey,
    super.key,
  });

  final List<String> features;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: scrollKey,
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final (index, feature) in features.take(2).indexed) ...[
                FeatureChip(
                  label: feature,
                  labelKey: index == 1 ? PaywallKey.savedProfilesFeature : null,
                ),
                SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (final feature in features.skip(2).take(2)) ...[
                FeatureChip(label: feature),
                SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
