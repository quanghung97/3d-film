import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_header.dart';

void main() {
  testWidgets('history header has localized title and back without compose', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var backs = 0;
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.vedic,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ConversationListHeader(onBack: () => backs++)),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
      'History',
    );
    expect(find.byKey(ConversationListKey.backButton), findsOneWidget);
    expect(find.byKey(ConversationListKey.composeButton), findsNothing);
    await tester.tap(find.byKey(ConversationListKey.backButton));
    expect(backs, 1);
  });
}
