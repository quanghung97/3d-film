import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown.dart';
import 'package:lifelight/common/widgets/markdown/markdown_text.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/extensions/synastry_dasha_display.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

class MansionPathDetailPeriodRow extends StatelessWidget {
  const MansionPathDetailPeriodRow({required this.point, super.key});

  final SynastryDashaPoint point;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final meaning = point.meaning;
    final events = point.events ?? const <SynastryDashaEvent>[];
    final descriptions = events
        .where((event) => event.detail.trim().isNotEmpty)
        .toList(growable: false);
    final levelStyle = context.textTheme.body.text4Intrinsic.copyWith(
      color: colors.text.muted,
    );
    final descriptionStyle = context.textTheme.body.text4Intrinsic.copyWith(
      color: colors.text.darkBlue.primary,
    );
    final lordStyle = context.textTheme.body.text4Intrinsic.copyWith(
      color: colors.text.darkBlue.primary,
      fontWeight: FontWeight.w600,
    );
    final personStyle = lordStyle.copyWith(fontWeight: FontWeight.w700);
    final separatorStyle = levelStyle.copyWith(color: colors.text.placeholder);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2.r),
          child: point.tag.eventAsset.image(width: 24.r, height: 24.r),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                point.periodRange,
                key: SynastryKey.readingDashaSheetPoint(
                  point.representativeDate,
                ),
                style: context.textTheme.body.text4Intrinsic.semibold.copyWith(
                  color: colors.text.darkBlue.primary,
                ),
              ),
              SizedBox(height: 6.r),
              if (meaning != null && meaning.trim().isNotEmpty) ...[
                if (meaning.hasMarkdownFormatting)
                  AppMarkdown(
                    meaning,
                    rendererKey: SynastryKey.readingDashaSheetMeaningMarkdown(
                      point.representativeDate,
                    ),
                    style: descriptionStyle,
                  )
                else
                  Text(
                    meaning,
                    key: SynastryKey.readingDashaSheetMeaning(
                      point.representativeDate,
                    ),
                    style: descriptionStyle,
                  ),
                SizedBox(height: AppSpacing.sm),
              ],
              for (final event in descriptions) ...[
                Text(
                  event.detail,
                  key: SynastryKey.readingDashaSheetEvent(
                    point.representativeDate,
                    event.occursAtUtc,
                    kind: event.kind.name,
                    planet: event.planet,
                  ),
                  style: descriptionStyle,
                ),
                SizedBox(height: AppSpacing.sm),
              ],
              Text.rich(
                key: SynastryKey.readingDashaSheetLords(
                  point.representativeDate,
                ),
                TextSpan(
                  children: [
                    TextSpan(text: 'A: ', style: personStyle),
                    TextSpan(
                      text: '${l10n.synastryDashaLevelMajor}: ',
                      style: levelStyle,
                    ),
                    TextSpan(
                      text: point.mahaLordA.displayName(
                        l10n,
                        mode: AstrologyMode.vedic,
                      ),
                      style: lordStyle,
                    ),
                    TextSpan(text: ' - ', style: separatorStyle),
                    TextSpan(
                      text: '${l10n.synastryDashaLevelSub}: ',
                      style: levelStyle,
                    ),
                    TextSpan(
                      text: point.antarLordA.displayName(
                        l10n,
                        mode: AstrologyMode.vedic,
                      ),
                      style: lordStyle,
                    ),
                    TextSpan(text: ' - ', style: separatorStyle),
                    TextSpan(
                      text: '${l10n.synastryDashaLevelSubSub}: ',
                      style: levelStyle,
                    ),
                    TextSpan(
                      text: point.pratyantarLordA.displayName(
                        l10n,
                        mode: AstrologyMode.vedic,
                      ),
                      style: lordStyle,
                    ),
                    TextSpan(text: '\nB: ', style: personStyle),
                    TextSpan(
                      text: '${l10n.synastryDashaLevelMajor}: ',
                      style: levelStyle,
                    ),
                    TextSpan(
                      text: point.mahaLordB.displayName(
                        l10n,
                        mode: AstrologyMode.vedic,
                      ),
                      style: lordStyle,
                    ),
                    TextSpan(text: ' - ', style: separatorStyle),
                    TextSpan(
                      text: '${l10n.synastryDashaLevelSub}: ',
                      style: levelStyle,
                    ),
                    TextSpan(
                      text: point.antarLordB.displayName(
                        l10n,
                        mode: AstrologyMode.vedic,
                      ),
                      style: lordStyle,
                    ),
                    TextSpan(text: ' - ', style: separatorStyle),
                    TextSpan(
                      text: '${l10n.synastryDashaLevelSubSub}: ',
                      style: levelStyle,
                    ),
                    TextSpan(
                      text: point.pratyantarLordB.displayName(
                        l10n,
                        mode: AstrologyMode.vedic,
                      ),
                      style: lordStyle,
                    ),
                  ],
                ),
                style: levelStyle,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
