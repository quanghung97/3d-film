import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_row.dart';

/// F-07b Ashta Koota panel (Figma `461:9640`/`461:9671`, 358x333): one
/// parchment card holding every factor as a [SynastryReadingKootaRow],
/// straight off [SynastryAshtaKoota.scores].
///
/// Figma fixes this panel's height because its sample data is fixed; a real
/// reading varies its row count, so — like
/// `SynastryReadingTightConjunctionsCard` — this panel hugs its content
/// instead.
class SynastryReadingKootaPanel extends StatelessWidget {
  const SynastryReadingKootaPanel({required this.scores, super.key});

  final List<SynastryKootaScore> scores;

  @override
  Widget build(BuildContext context) => SizedBox(
    key: SynastryKey.readingKootaPanel,
    width: double.infinity,
    child: Stack(
      children: [
        const Positioned.fill(child: AppDialogBg()),
        Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final score in scores) ...[
                SynastryReadingKootaRow(score: score),
                // Figma `461:9671` uses a 10pt row gap; there is no matching
                // AppSpacing token (sm=8, md=12), so this is a literal
                // responsive value.
                if (score != scores.last) SizedBox(height: 10.h),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
