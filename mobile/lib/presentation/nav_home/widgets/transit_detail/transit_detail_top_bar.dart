import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// Back navigation above the detail reading.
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
      ],
    ),
  );
}
