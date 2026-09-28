import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/extensions/synastry_dasha_display.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

class MansionPathDetailCategoryTitle extends StatelessWidget {
  const MansionPathDetailCategoryTitle({
    required this.tag,
    required this.count,
    required this.l10n,
    super.key,
  });

  final SynastryDashaTag tag;
  final int count;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      '${tag.label(l10n)} (${l10n.synastryDashaEventsCount(count)})',
      key: SynastryKey.readingDashaSheetCategory(tag.name),
      style: context.textTheme.body.text2Intrinsic.semibold.copyWith(
        color: context.appColors.text.darkBlue.primary,
      ),
      textAlign: TextAlign.center,
    ),
  );
}
