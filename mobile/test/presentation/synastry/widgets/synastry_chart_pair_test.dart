import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_avatar.dart';
import 'package:lifelight/presentation/synastry/chart_pair/synastry_chart_pair.dart';

import '../support/synastry_auth_bloc.dart';

/// Both cells of the F-01 chart pair are the same ornate disc; only their
/// contents differ. A filled cell that is sized differently from an empty one
/// makes the pair visibly lopsided.
void main() {
  testWidgets('both chart cells are the same size whether filled or empty', (
    tester,
  ) async {
    await _pump(tester, partner: null);
    final empty = tester
        .widgetList<SynastryAvatar>(find.byType(SynastryAvatar))
        .toList();

    expect(empty, hasLength(2));
    expect(
      empty.first.width,
      empty.last.width,
      reason: 'the own and partner cells must share one width',
    );
    expect(empty.first.height, empty.last.height);
  });

  testWidgets('a filled cell keeps the size the empty cell had', (
    tester,
  ) async {
    await _pump(tester, partner: null);
    final emptyWidth = tester
        .widgetList<SynastryAvatar>(find.byType(SynastryAvatar))
        .last
        .width;

    await _pump(tester, partner: _partner);
    final filledWidth = tester
        .widgetList<SynastryAvatar>(find.byType(SynastryAvatar))
        .last
        .width;

    expect(filledWidth, emptyWidth);
  });

  testWidgets('the add action sits below the cell, not on top of it', (
    tester,
  ) async {
    await _pump(tester, partner: null);

    final cell = tester.getRect(find.byType(SynastryAvatar).last);
    final add = tester.getRect(find.byKey(SynastryKey.addProfile));

    expect(
      add.top,
      greaterThanOrEqualTo(cell.bottom),
      reason: 'the add affordance must not overlap the chart disc',
    );
  });
}

final _partner = SynastryProfile(
  id: 'p1',
  name: 'Thanh Ha',
  birthDate: '1999-04-12',
  birthTime: '08:45:00',
  birthCity: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  latitude: 21.0285,
  longitude: 105.8542,
  gender: SynastryProfileGender.female,
  status: SynastryProfileStatus.active,
  createdAt: DateTime.utc(2026, 9, 23),
);

Future<void> _pump(
  WidgetTester tester, {
  required SynastryProfile? partner,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // `SynastryChartPair` reads the signed-in user through
        // `AuthUserWrapper` to label "your chart", so the harness supplies the
        // `AuthBloc` the app provides at its root.
        home: BlocProvider<AuthBloc>(
          create: (_) => SynastryAuthBloc(),
          child: Scaffold(
            body: SynastryChartPair(
              partner: partner,
              canAddPartner: true,
              onAddPartner: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
