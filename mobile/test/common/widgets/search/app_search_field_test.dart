import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/search/app_search_field.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  testWidgets('anchors the overlay dropdown below the target field', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      _harness(
        AppSearchField(
          controller: controller,
          focusNode: focusNode,
          fieldKey: const ValueKey<String>('search.field'),
          hintText: 'Search city',
          onChanged: (_) {},
          showDropdown: true,
          dropdownBuilder: (_) => const SizedBox(
            key: ValueKey<String>('search.dropdown'),
            height: 80,
          ),
        ),
      ),
    );
    await tester.pump();

    final target = tester.getRect(
      find.byKey(const ValueKey<String>('search.field')),
    );
    final dropdown = tester.getRect(
      find.byKey(const ValueKey<String>('search.dropdown')),
    );

    expect(dropdown.left, closeTo(target.left, 0.1));
    expect(dropdown.top, greaterThanOrEqualTo(target.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports text changes from the target field', (tester) async {
    final changes = <String>[];
    await tester.pumpWidget(
      _harness(
        AppSearchField(
          fieldKey: const ValueKey<String>('search.field'),
          hintText: 'Search city',
          onChanged: changes.add,
          dropdownBuilder: (_) => const SizedBox.shrink(),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey<String>('search.field')),
      'Var',
    );

    expect(changes, ['Var']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unfocuses when tapping outside the field', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      _harness(
        SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSearchField(
                focusNode: focusNode,
                fieldKey: const ValueKey<String>('search.field'),
                hintText: 'Search city',
                onChanged: (_) {},
                dropdownBuilder: (_) => const SizedBox.shrink(),
              ),
              GestureDetector(
                key: const ValueKey<String>('search.outside'),
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: const SizedBox(height: 80, width: 100),
              ),
            ],
          ),
        ),
      ),
    );

    final field = find.byKey(const ValueKey<String>('search.field'));
    await tester.tap(field);
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    await tester.tap(find.byKey(const ValueKey<String>('search.outside')));
    await tester.pump();

    expect(focusNode.hasFocus, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'syncs an externally selected value without a passed controller',
    (tester) async {
      var value = 'Par';
      await tester.pumpWidget(
        _harness(
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                AppSearchField(
                  initialValue: value,
                  fieldKey: const ValueKey<String>('search.field'),
                  hintText: 'Search city',
                  onChanged: (_) {},
                  dropdownBuilder: (_) => const SizedBox.shrink(),
                ),
                TextButton(
                  key: const ValueKey<String>('search.select'),
                  onPressed: () => setState(() => value = 'Paris, France'),
                  child: const Text('Select'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey<String>('search.select')));
      await tester.pump();

      expect(
        tester
            .widget<TextField>(
              find.byKey(const ValueKey<String>('search.field')),
            )
            .controller!
            .text,
        'Paris, France',
      );
    },
  );
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);
