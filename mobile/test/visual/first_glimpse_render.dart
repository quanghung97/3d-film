import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_signature.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/aha_moment/aha_moment_screen.dart';
import 'package:lifelight/presentation/aha_moment/keys/aha_moment_key.dart';

void main() {
  setUpAll(() async {
    final loader = FontLoader('Lora')
      ..addFont(
        File(
          'assets/fonts/Lora-Variable.ttf',
        ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
      );
    await loader.load();
  });

  testWidgets('captures First Glimpse source, swipe, empty and narrow states', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1982);
    addTearDown(tester.view.reset);
    await _pump(tester, _sourceSignatures());
    await _capture(tester, 'first-card', '390x991');
    await tester.drag(find.byKey(AhaMomentKey.carousel), const Offset(-400, 0));
    await tester.pumpAndSettle();
    await _capture(tester, 'second-card', '390x991');
    await _pump(tester, const []);
    await _capture(tester, 'empty', '390x991');
    tester.view.physicalSize = const Size(640, 1136);
    await _pump(
      tester,
      _sourceSignatures(),
      locale: const Locale('vi'),
      textScaler: const TextScaler.linear(1.5),
    );
    await _capture(tester, 'long-large-text', '320x568', locale: 'vi');
    expect(tester.takeException(), isNull);
  });
}

List<OnboardingSignature> _sourceSignatures() {
  final source = File(
    '../.ui-workspace/onboarding-first-glimpse/figma_json/node.json',
  ).readAsStringSync();
  // Use the cached design copy as controlled comparison data, never as production copy.
  final json = _readNode(source);
  return [
    OnboardingSignature(
      id: 'design',
      insight: '## ${json.$1}\n\n${json.$2}',
      question: json.$3,
    ),
    const OnboardingSignature(
      id: 'second',
      insight:
          '## Your connections\n\n**Strengths**\n- You offer **care and attention**.\n\n**Challenges**\n- Allow yourself time to recharge.',
      question: 'How can I connect while respecting my boundaries?',
    ),
  ];
}

(String, String, String) _readNode(String source) {
  final data = jsonDecode(source) as Map<String, dynamic>;
  final root =
      (data['nodes'] as Map<String, dynamic>)['2452:18077']
          as Map<String, dynamic>;
  final text = <String, String>{};
  void walk(Map<String, dynamic> node) {
    if (node['characters'] case final String copy) {
      text[node['id'] as String] = copy;
    }
    for (final child in node['children'] as List<dynamic>? ?? const []) {
      walk(child as Map<String, dynamic>);
    }
  }

  walk(root['document'] as Map<String, dynamic>);
  return (text['2522:20250']!, text['2522:20252']!, text['2522:20255']!);
}

Future<void> _pump(
  WidgetTester tester,
  List<OnboardingSignature> signatures, {
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: const EdgeInsets.only(top: 44, bottom: 34),
            textScaler: textScaler,
          ),
          child: RepaintBoundary(
            key: AhaMomentKey.card,
            child: AhaMomentScreen(
              signatures: signatures,
              onContinue: () async {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(
    () => precacheImage(
      const AssetImage('assets/images/first_glimpse_backdrop.webp'),
      tester.element(find.byKey(AhaMomentKey.screen)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _capture(
  WidgetTester tester,
  String state,
  String viewport, {
  String locale = 'en',
}) async {
  final bytes = await tester.runAsync(() async {
    final image = tester
        .renderObject<RenderRepaintBoundary>(find.byKey(AhaMomentKey.card))
        .toImageSync(pixelRatio: 2);
    final data = await image.toByteData(format: ImageByteFormat.png);
    image.dispose();
    return data;
  });
  final stamp = DateTime.now()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll('-', '')
      .replaceAll(':', '')
      .replaceAll('T', '-');
  final path =
      '../.ui-workspace/onboarding-first-glimpse/app_screenshots/first-glimpse--$state--$viewport--$locale--western--$stamp.png';
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}
