import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

class MansionPathDetailSheetTitle extends StatelessWidget {
  const MansionPathDetailSheetTitle({super.key});

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context)!.synastryDashaJourneyThisYear,
    key: SynastryKey.readingDashaSheetTitle,
    textAlign: TextAlign.center,
    style: context.textTheme.body.text3Intrinsic.medium.copyWith(
      color: context.appColors.text.darkBlue.primary,
      fontStyle: FontStyle.italic,
    ),
  );
}
