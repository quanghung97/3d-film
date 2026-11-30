import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen/widgets/astara_3d_chart_target_picker.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('chart targets expose stable keyed selection controls', (
    tester,
  ) async {
    String? selectedTargetId;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Astara3dChartTargetPicker(
            options: const [
              (id: 'planet-sun', label: 'Mặt Trời'),
              (id: 'sign-aries', label: 'Bạch Dương'),
            ],
            selectedTargetId: null,
            onSelected: (targetId) => selectedTargetId = targetId,
          ),
        ),
      ),
    );

    final sunOption = find.byKey(Astara3dKey.chartTargetOption('planet-sun'));
    expect(sunOption, findsOneWidget);
    await tester.tap(sunOption);

    expect(selectedTargetId, 'planet-sun');
  });

  testWidgets('chart target list scrolls to keyed options', (tester) async {
    String? selectedTargetId;
    final options = List.generate(
      24,
      (index) => (id: 'target-$index', label: 'Target $index'),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Astara3dChartTargetPicker(
            options: options,
            selectedTargetId: null,
            onSelected: (targetId) => selectedTargetId = targetId,
          ),
        ),
      ),
    );

    final target = find.byKey(Astara3dKey.chartTargetOption('target-23'));
    final list = find.byKey(Astara3dKey.chartTargetList);
    expect(list, findsOneWidget);
    final viewport = Rect.fromLTWH(
      0,
      0,
      tester.view.physicalSize.width / tester.view.devicePixelRatio,
      tester.view.physicalSize.height / tester.view.devicePixelRatio,
    );

    for (
      var attempt = 0;
      attempt < 24 && target.hitTestable().evaluate().isEmpty;
      attempt++
    ) {
      final visibleList = tester.getRect(list).intersect(viewport);
      expect(visibleList.isEmpty, isFalse);
      await tester.dragFrom(visibleList.center, const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(target.hitTestable(), findsOneWidget);
    await tester.tap(target);

    expect(selectedTargetId, 'target-23');
  });
}
