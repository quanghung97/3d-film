import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/ask_priest_app_bar.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

import '../../support/test_auth_bloc.dart';

void main() {
  group('AskPriestAppBar', () {
    testWidgets('shows no remaining count before a snapshot arrives', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(TestAuthBloc()));

      expect(find.textContaining('remaining today'), findsNothing);
    });

    testWidgets('shows the exhausted count when the user has no asks left', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(TestAuthBloc.withQuota(remaining: 0, limit: 1)),
      );

      expect(find.text('0 of 1 remaining today'), findsOneWidget);
      expect(
        find.text('1 of 1 remaining today'),
        findsNothing,
        reason: 'the old hardcoded copy must be gone',
      );
    });

    testWidgets('reflects a pro allowance', (tester) async {
      await tester.pumpWidget(
        _harness(TestAuthBloc.withQuota(remaining: 2, limit: 3)),
      );

      expect(find.text('2 of 3 remaining today'), findsOneWidget);
    });
  });
}

Widget _harness(AuthBloc bloc) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.vedic,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<AuthBloc>.value(
      value: bloc,
      child: const Scaffold(body: AskPriestAppBar()),
    ),
  ),
);
