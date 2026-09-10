import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/home/keys/home_key.dart';

/// Post-auth landing screen.
///
/// Deliberately minimal — a fork replaces this `Center(Text('Home'))` with
/// its own home UI. The "View Paywall" button exists only so
/// [Routes.paywall] is reachable/demoable out of the box.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.homeTitle, key: HomeKey.title),
            SizedBox(height: AppSpacing.lg),
            TextButton(
              key: HomeKey.viewPaywall,
              onPressed: () => context.push(Routes.paywall),
              child: Text(
                l10n.homeViewPaywall,
                key: HomeKey.viewPaywallLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
