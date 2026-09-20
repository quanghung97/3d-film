import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/lifemap_cta/app_lifemap_cta.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// Home's entry point into the birth-time rectification flow (Figma
/// `847:8502`, variant `rectification-cta`).
class HomeRectificationCta extends StatelessWidget {
  const HomeRectificationCta({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppLifemapCta(
      key: HomeKey.rectificationCta,
      mode: AppAstrologyMode.western,
      title: l10n.homeRectificationCtaTitle,
      subtitle: l10n.homeRectificationCtaSubtitle,
      onTap: () => context.push<void>(Routes.rectification),
    );
  }
}
