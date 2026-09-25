import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_list_empty_state.dart';

Widget _wrap(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) =>
      MaterialApp(theme: AppTheme.western, home: Scaffold(body: child)),
);

void main() {
  testWidgets('renders title, description, and the CTA label', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        JournalListEmptyState(
          title: 'Your journal is waiting.',
          description: 'Capture your thoughts.',
          ctaLabel: 'Write your first journal',
          onCta: () {},
        ),
      ),
    );

    expect(find.text('Your journal is waiting.'), findsOneWidget);
    expect(find.text('Capture your thoughts.'), findsOneWidget);
    expect(find.text('Write your first journal'), findsOneWidget);
  });

  testWidgets('tapping the CTA reports a tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        JournalListEmptyState(
          title: 't',
          description: 'd',
          ctaLabel: 'Write',
          onCta: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.text('Write'));
    await tester.pump();

    expect(tapped, isTrue);
  });
}
