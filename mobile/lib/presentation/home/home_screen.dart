import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_spacing.dart';

/// Post-auth landing screen.
///
/// Deliberately minimal — a fork replaces this `Center(Text('Home'))` with
/// its own home UI. The "View Paywall" button exists only so
/// [Routes.paywall] is reachable/demoable out of the box.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Home'),
            SizedBox(height: AppSpacing.lg),
            TextButton(
              onPressed: () => context.push(Routes.paywall),
              child: const Text('View Paywall'),
            ),
          ],
        ),
      ),
    );
  }
}
