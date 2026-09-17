import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/common/widgets/ask_priest_app_bar.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_conversation_composer/ask_conversation_composer_screen.dart';
import 'package:lifelight/presentation/ask_conversation_composer/keys/ask_conversation_composer_key.dart';

import '../../support/test_auth_bloc.dart';

void main() {
  testWidgets('keeps only the app bar on Ask The Priest', (tester) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(_harness(const AskConversationComposerScreen()));
    await tester.pumpAndSettle();

    final screen = find.byKey(AskConversationComposerKey.screen);
    final title = find.byKey(AppBarWrapperKey.title);

    expect(screen, findsOneWidget);
    expect(find.byKey(AppBarWrapperKey.bar), findsOneWidget);
    expect(title, findsOneWidget);
    expect(
      tester.widget<Text>(title).data,
      AppLocalizations.of(tester.element(title))!.askPriestTitle,
    );

    final scaffold = tester.widget<Scaffold>(screen);
    expect(scaffold.body, isA<SafeArea>());
    expect((scaffold.body! as SafeArea).child, isA<AskPriestAppBar>());
  });
}

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(() {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    navigatorKey: rootNavigatorKey,
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<AuthBloc>(
      create: (_) => TestAuthBloc.withQuota(remaining: 1, limit: 1),
      child: child,
    ),
  ),
);
