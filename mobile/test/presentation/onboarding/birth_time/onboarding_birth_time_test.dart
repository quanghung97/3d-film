import 'dart:ui' show Tristate, ImageByteFormat;
import 'dart:io';
import 'package:flutter/rendering.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/birth_time/widgets/onboarding_birth_time_card.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('renders the exact birth time question and both choices', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.birthTimeCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthTimeYesOption), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthTimeNoOption), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthTimeYesBackground), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthTimeNoBackground), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.birthTimeYesTitle)).data,
      'Yes, I know my birth time',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.birthTimeUnknownTitle)).data,
      'No, I don\'t know my time',
    );
    expect(
      tester
          .getSemantics(find.byKey(OnboardingKey.birthTimeYesOption))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(find.byKey(OnboardingKey.birthTimeNoOption))
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );
  });

  testWidgets('cancel and close preserve the previous birth-time selection', (
    tester,
  ) async {
    BirthTimeKnowledge? selected;
    await tester.pumpWidget(_harness(onChanged: (value) => selected = value));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.unknownTimeCancel));
    await tester.pumpAndSettle();
    expect(selected, isNull);
    await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(selected, isNull);
    expect(find.byKey(OnboardingKey.unknownTimeDialog), findsNothing);
  });

  testWidgets('notifies when the user selects that the time is unknown', (
    tester,
  ) async {
    BirthTimeKnowledge? selected;

    await tester.pumpWidget(_harness(onChanged: (value) => selected = value));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
    await tester.pumpAndSettle();

    expect(selected, isNull);
    expect(find.byKey(OnboardingKey.unknownTimeDialog), findsOneWidget);
    if (Platform.environment['CAPTURE_ONBOARDING_WARNING'] == '1') {
      await tester.runAsync(() async {
        final view = tester.binding.renderViews.single;
        final boundary = view.debugLayer! as OffsetLayer;
        final image = await boundary.toImage(view.paintBounds);
        final bytes = await image.toByteData(format: ImageByteFormat.png);
        final stamp = DateTime.now().toIso8601String().replaceAll(
          RegExp(r'[:.]'),
          '-',
        );
        final file = File(
          '/Volumes/SSD/Projects/lifelight/.ui-workspace/onboarding-unknown-birth-time/app_screenshots/unknown-time--warning--widget-390x844--en--western--$stamp.png',
        );
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.tap(find.byKey(OnboardingKey.unknownTimeAgree));
    await tester.pumpAndSettle();
    expect(selected, BirthTimeKnowledge.unknown);
  });
}

Widget _harness({ValueChanged<BirthTimeKnowledge>? onChanged}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OnboardingBirthTimeCard(
            selected: BirthTimeKnowledge.known,
            onChanged: onChanged ?? (_) {},
          ),
        ),
      ),
    );
