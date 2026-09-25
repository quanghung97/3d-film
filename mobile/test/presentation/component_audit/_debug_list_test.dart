import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/component_audit/component_audit_screen.dart';
import 'package:lifelight/presentation/component_audit/keys/component_audit_key.dart';

const _expectedEntries = <String>[
  'appButton',
  'appCheckbox',
  'appChip',
  'appInput',
  'appCardSelect',
  'appCardSelectOption',
  'appLifemapCta',
  'appBottomNav',
  'appSearchIcon',
  'appBtnBg',
];

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('lists every catalogued component', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final scrollableFinder = find.descendant(
      of: find.byKey(ComponentAuditKey.list),
      matching: find.byType(Scrollable),
    );
    print('scrollable count: ${scrollableFinder.evaluate().length}');
    final scrollableState = tester.state<ScrollableState>(scrollableFinder);
    print('maxScrollExtent: ${scrollableState.position.maxScrollExtent}');

    for (final id in _expectedEntries) {
      print('trying $id, pixels=${scrollableState.position.pixels}, max=${scrollableState.position.maxScrollExtent}');
      await tester.scrollUntilVisible(
        find.byKey(ComponentAuditKey.entry(id)),
        200,
        scrollable: scrollableFinder,
      );
      print('found $id');
      expect(
        find.byKey(ComponentAuditKey.entry(id)),
        findsOneWidget,
        reason: '$id should be listed in the component audit',
      );
    }
    expect(tester.takeException(), isNull);
  });
}

Widget _harness() => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const ComponentAuditScreen(),
  ),
);
