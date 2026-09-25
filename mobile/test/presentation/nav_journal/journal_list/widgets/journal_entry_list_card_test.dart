import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_entry_list_card.dart';

JournalEntry _entry({String? title}) => JournalEntry(
  id: 'e1',
  calendarDayId: 'day-1',
  body: 'A quiet morning under the stars.',
  title: title,
  entryTimestamp: DateTime(2026, 10, 19, 6, 45),
  createdAt: DateTime(2026, 10, 19, 6, 45),
  updatedAt: DateTime(2026, 10, 19, 6, 45),
);

Widget _wrap(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) =>
      MaterialApp(theme: AppTheme.western, home: Scaffold(body: child)),
);

void main() {
  testWidgets('shows the title above the body preview', (tester) async {
    // Supersedes audit D-2 ("list card has no title"), which described the
    // list and calendar cards while they were still two widgets. They are one
    // widget now, and it shows the title on both surfaces.
    await tester.pumpWidget(
      _wrap(
        JournalEntryListCard(entry: _entry(title: 'A clear night'), onTap: () {}),
      ),
    );

    expect(find.text('A clear night'), findsOneWidget);
    expect(find.textContaining('A quiet morning'), findsOneWidget);
  });

  testWidgets('tapping the card reports a tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        JournalEntryListCard(
          key: const ValueKey('card'),
          entry: _entry(),
          onTap: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('card')));
    await tester.pump();

    expect(tapped, isTrue);
  });
}
