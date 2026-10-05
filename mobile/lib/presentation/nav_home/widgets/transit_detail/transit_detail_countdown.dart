import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Counts down to the transit (`Active next 5 days`: Manjari 400/14 at 140%
/// in `tx-base-white secondary`, start-aligned): days while its date is
/// ahead, then the time it happens once the day has come — with the date,
/// once that day has passed. Re-reads the clock every minute, so it turns
/// over at midnight while open.
class TransitDetailCountdown extends StatefulWidget {
  const TransitDetailCountdown({
    required this.occursAt,
    required this.clock,
    super.key,
  });

  final DateTime occursAt;
  final DateTime Function() clock;

  @override
  State<TransitDetailCountdown> createState() => _TransitDetailCountdownState();
}

class _TransitDetailCountdownState extends State<TransitDetailCountdown> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final occursAt = widget.occursAt;
    final days = occursAt.calendarDaysFrom(widget.clock());
    final label = switch (days) {
      > 0 => l10n.homeTransitOrbitActiveIn(days),
      0 => l10n.homeTransitOrbitActiveAt(
        occursAt.toLocalizedTime(locale: locale),
      ),
      _ => l10n.homeTransitOrbitActiveAt(
        occursAt.toLocalizedDateTime(locale: locale),
      ),
    };

    return Text(
      label,
      key: HomeKey.transitOrbitDetailCountdown,
      textAlign: TextAlign.start,
      style: context.textTheme.body.text4Normal140.fontNormal.copyWith(
        color: context.appColors.text.base.whiteSecondary,
      ),
    );
  }
}
