import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/conversation_compose/conversation_compose_screen.dart';
import 'package:lifelight/presentation/conversation_compose/keys/conversation_compose_key.dart';

void main() {
  testWidgets('renders the empty composer content and input bar', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(_harness(const ConversationComposeScreen()));

    expect(find.byKey(ConversationComposeKey.screen), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.content), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.description), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.questionField), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.sendAction), findsOneWidget);
  });
}

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.dark,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);
