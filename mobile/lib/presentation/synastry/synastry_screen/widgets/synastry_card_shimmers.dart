import 'package:flutter/material.dart';
import 'package:astara/common/widgets/shimmer/app_shimmer.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'synastry_card_placeholder.dart';

/// A full section of placeholder rows, sharing one shimmer animation so
/// they sweep together rather than drifting apart.
class SynastryCardShimmers extends StatelessWidget {
  const SynastryCardShimmers({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: [
          for (var index = 0; index < 3; index++) ...[
            SynastryCardPlaceholder(key: SynastryKey.loadingCard(index)),
            SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
