import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// Back navigation and the period tag above the detail reading.
class TransitDetailTopBar extends StatelessWidget {
  const TransitDetailTopBar({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 24.r, vertical: 16.r),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Semantics(
          label: AppLocalizations.of(context)!.transitDetailClose,
          button: true,
          child: const RotatedBox(
            key: HomeKey.transitOrbitDetailChevron,
            quarterTurns: 3,
            child: AppBackButton(key: HomeKey.transitOrbitDetailBack),
          ),
        ),
        _PeriodTag(
          label: AppLocalizations.of(context)!.homeTransitOrbitDetailPeriod,
        ),
      ],
    ),
  );
}

/// The "Period" tag (`Day label`): Lora 400/14 at 128% on a 40% black
/// fill, both unbound in Figma.
class _PeriodTag extends StatelessWidget {
  const _PeriodTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 4.r),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        label,
        key: HomeKey.transitOrbitDetailPeriod,
        style: context.textTheme.body.text4Intrinsic.copyWith(
          color: Colors.white,
        ),
      ),
    );
  }
}
