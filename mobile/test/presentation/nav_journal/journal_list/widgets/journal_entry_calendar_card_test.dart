import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_entry_list_card.dart';

Widget _wrap(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('shows the title when present', (tester) async {
    final entry = JournalEntry(
      id: 'e1',
      calendarDayId: 'day-1',
      body: 'Body line one.\nBody line two.',
      title: 'Moon notes',
      entryTimestamp: DateTime(2026, 10, 19, 6, 45),
      createdAt: DateTime(2026, 10, 19, 6, 45),
      updatedAt: DateTime(2026, 10, 19, 6, 45),
    );

    await tester.pumpWidget(
      _wrap(JournalEntryListCard(entry: entry, onTap: () {})),
    );

    expect(find.text('Moon notes'), findsOneWidget);
  });

  testWidgets(
    'falls back to the first line of body when title is null (Q-15)',
    (tester) async {
      final entry = JournalEntry(
        id: 'e1',
        calendarDayId: 'day-1',
        body: 'First line here.\nSecond line here.',
        title: null,
        entryTimestamp: DateTime(2026, 10, 19, 6, 45),
        createdAt: DateTime(2026, 10, 19, 6, 45),
        updatedAt: DateTime(2026, 10, 19, 6, 45),
      );

      await tester.pumpWidget(
        _wrap(JournalEntryListCard(entry: entry, onTap: () {})),
      );

      expect(find.text('First line here.'), findsOneWidget);
      expect(find.text('Second line here.'), findsNothing);
    },
  );
}
