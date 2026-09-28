import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_parchment_sheet.dart';
import 'package:lifelight/common/widgets/keys/app_parchment_sheet_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  testWidgets('renders its child content', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppParchmentSheet(
          onClose: _noop,
          child: Text('Hello sheet', key: Key('test.child')),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('test.child')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('test.child'))).data,
      'Hello sheet',
    );
  });

  testWidgets('shows the parchment background asset', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppParchmentSheet(onClose: _noop, child: SizedBox.shrink()),
      ),
    );
    await tester.pump();

    expect(find.byKey(AppParchmentSheetKey.parchment), findsOneWidget);
  });

  testWidgets('invokes onClose exactly once when the close button is tapped', (
    tester,
  ) async {
    var closed = 0;
    await tester.pumpWidget(
      _harness(
        AppParchmentSheet(
          onClose: () => closed++,
          child: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(AppParchmentSheetKey.closeButton));
    await tester.pump();

    expect(closed, 1);
  });

  testWidgets('close button carries an accessible label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _harness(
        const AppParchmentSheet(onClose: _noop, child: SizedBox.shrink()),
      ),
    );
    await tester.pump();

    final closeButton = find.byKey(AppParchmentSheetKey.closeButton);
    expect(tester.getSemantics(closeButton).label, isNotEmpty);
    handle.dispose();
  });

  testWidgets('scrolls content that overflows the sheet rather than '
      'overflowing', (tester) async {
    await tester.pumpWidget(
      _harness(
        AppParchmentSheet(
          onClose: _noop,
          child: Column(
            key: const Key('test.longColumn'),
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 40, child: Text('Row $i')),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final scrollable = find.byKey(AppParchmentSheetKey.scrollable);
    expect(scrollable, findsOneWidget);

    final before = tester.getTopLeft(find.text('Row 0')).dy;
    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pump();

    expect(tester.getTopLeft(find.text('Row 0')).dy, lessThan(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps a fixed header outside the scrollable body', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        AppParchmentSheet(
          onClose: _noop,
          fixedHeader: const Text('Pinned header', key: Key('test.header')),
          child: Column(
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 40, child: Text('Body row $i')),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final headerTop = tester
        .getTopLeft(find.byKey(const Key('test.header')))
        .dy;
    final bodyTop = tester.getTopLeft(find.text('Body row 0')).dy;
    await tester.drag(
      find.byKey(AppParchmentSheetKey.scrollable),
      const Offset(0, -300),
    );
    await tester.pump();

    expect(
      tester.getTopLeft(find.byKey(const Key('test.header'))).dy,
      headerTop,
    );
    expect(tester.getTopLeft(find.text('Body row 0')).dy, lessThan(bodyTop));
    expect(tester.takeException(), isNull);
  });

  testWidgets('holds its shape with near-empty content', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppParchmentSheet(onClose: _noop, child: SizedBox.shrink()),
      ),
    );
    await tester.pump();

    expect(find.byKey(AppParchmentSheetKey.parchment), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SizedBox(width: 391, height: 700, child: child)),
  ),
);
