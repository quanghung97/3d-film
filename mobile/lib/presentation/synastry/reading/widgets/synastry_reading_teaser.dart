import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_locked_remainder.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_narrative.dart';

/// Teaser narrative shown when the full Synastry reading is paywalled.
class SynastryReadingTeaser extends StatelessWidget {
  const SynastryReadingTeaser({
    required this.turn,
    required this.onUpgrade,
    super.key,
  });

  final SynastryTurn turn;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SynastryReadingNarrative(resultText: turn.resultText),
          SizedBox(height: AppSpacing.lg),
          SynastryLockedRemainder(onUpgrade: onUpgrade),
        ],
      ),
    );
  }
}
