import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/card_select/app_card_select.dart';
import 'package:lifelight/common/widgets/keys/app_card_select_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  testWidgets('renders title and description', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppCardSelectKey.title)).data,
      'Balanced',
    );
    expect(
      tester.widget<Text>(find.byKey(AppCardSelectKey.description)).data,
      'Deeper context',
    );
    expect(tester.takeException(), isNull);
  });

  for (final selected in [false, true]) {
    testWidgets('renders selected=$selected without exception', (tester) async {
      await tester.pumpWidget(
        _harness(
          AppCardSelect(
            title: 'Balanced',
            description: 'Deeper context',
            selected: selected,
            pro: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppCardSelectKey.card), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows the PRO badge only when gated', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: false,
          pro: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppCardSelectKey.proBadge), findsOneWidget);

    await tester.pumpWidget(
      _harness(
        const AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppCardSelectKey.proBadge), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the PRO badge label in Vietnamese', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: false,
          pro: true,
        ),
        locale: const Locale('vi'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppCardSelectKey.proLabel)).data,
      'PRO',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('title color tracks the selected state', (tester) async {
    late AppColors colors;
    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            colors = context.appColors;
            return const AppCardSelect(
              title: 'Balanced',
              description: 'Deeper context',
              selected: true,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(AppCardSelectKey.title)).style!.color,
      colors.text.onPrimary,
    );

    await tester.pumpWidget(
      _harness(
        const AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(AppCardSelectKey.title)).style!.color,
      colors.text.onOverlaySecondary,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _harness(
        AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: false,
          onTap: () => taps++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppCardSelectKey.card));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child, {Locale locale = const Locale('en')}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
