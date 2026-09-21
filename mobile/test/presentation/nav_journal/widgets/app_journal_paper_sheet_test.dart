import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/nav_journal/widgets/app_journal_paper_sheet.dart';

Widget _wrap(Widget child) {
  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  testWidgets('lays the given child on top of the paper background', (
    tester,
  ) async {
    const childKey = ValueKey<String>('test.paperChild');
    await tester.pumpWidget(
      _wrap(AppJournalPaperSheet(child: Container(key: childKey))),
    );

    expect(find.byKey(childKey), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
