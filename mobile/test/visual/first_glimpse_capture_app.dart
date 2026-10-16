// Controlled production-screen fixture for simulator inspection; no network.
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_signature.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/aha_moment/aha_moment_screen.dart';

void main() => runApp(const FirstGlimpseCaptureApp());

class FirstGlimpseCaptureApp extends StatelessWidget {
  const FirstGlimpseCaptureApp({super.key});

  @override
  Widget build(BuildContext context) => ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AhaMomentScreen(
        signatures: const [
          OnboardingSignature(
            id: 'career',
            insight:
                '## Goals and responsibilities\n\n**Strengths**\n- Your **focus and persistence** can help you build something meaningful.\n- You bring **careful planning** to your work.\n\n**Challenges**\n- Give yourself **permission to rest** when expectations feel heavy.',
            question: 'How can I pursue my goals while making space for rest?',
          ),
          OnboardingSignature(
            id: 'connections',
            insight:
                '## Connections with others\n\n**Strengths**\n- You bring **attention and care** to relationships.\n\n**Challenges**\n- Allow yourself time to recharge.',
            question: 'How can I connect while respecting my boundaries?',
          ),
        ],
        onContinue: () async {},
      ),
    ),
  );
}
