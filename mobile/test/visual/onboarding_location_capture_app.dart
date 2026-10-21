import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/location/onboarding_location_permission.dart';

import '../support/conversation_location_test_doubles.dart';

// Controlled visual fixture; no account, network, or native permission changes.
void main() => runApp(const _LocationCaptureApp());

class _LocationCaptureApp extends StatelessWidget {
  const _LocationCaptureApp();

  @override
  Widget build(BuildContext context) => ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => OnboardingLocationPermission(
            locationManager: FakeLocationManager(
              null,
              LocationPermissionState.deniedForever,
            ),
            onComplete: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(
                  body: Center(child: Text('Profile fixture')),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
