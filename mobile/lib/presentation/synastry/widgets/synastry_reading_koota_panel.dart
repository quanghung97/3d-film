import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_row.dart';

/// F-07b Ashta Koota panel (Figma `2174:29853`, 358x420): every factor as a
/// [SynastryReadingKootaRow], straight off [SynastryAshtaKoota.scores].
///
/// The section carries no fill or stroke of its own — the rows read directly
/// off the screen's dark ground rather than a card surface — so this widget
/// is a plain column that hugs its content, whatever the real row count.
class SynastryReadingKootaPanel extends StatelessWidget {
  const SynastryReadingKootaPanel({required this.scores, super.key});

  final List<SynastryKootaScore> scores;

  @override
  Widget build(BuildContext context) => Column(
    key: SynastryKey.readingKootaPanel,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final score in scores) ...[
        SynastryReadingKootaRow(score: score),
        // Figma `2174:29855` uses a 16pt row gap; AppSpacing has no token
        // between md=12 and xl=24, so this is a literal responsive value.
        if (score != scores.last) SizedBox(height: 16.h),
      ],
    ],
  );
}
