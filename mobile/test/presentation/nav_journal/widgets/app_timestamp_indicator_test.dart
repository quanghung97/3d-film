import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/nav_journal/widgets/app_timestamp_indicator.dart';

Widget _wrap(Widget child) {
  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      theme: AppTheme.western,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('renders the entry timestamp as date and time', (tester) async {
    await tester.pumpWidget(
      _wrap(
        AppTimestampIndicator(
          key: NavJournalKey.composeTimestamp,
          timestamp: DateTime(2026, 3, 14, 9, 30),
        ),
      ),
    );

    final textWidget = tester.widget<Text>(
      find.descendant(
        of: find.byKey(NavJournalKey.composeTimestamp),
        matching: find.byType(Text),
      ),
    );

    expect(textWidget.data, contains('Mar 14, 2026'));
    expect(textWidget.data, contains('9:30'));
  });
}
