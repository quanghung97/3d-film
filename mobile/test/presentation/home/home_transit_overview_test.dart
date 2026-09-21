import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_cubit/home_transit_cubit.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_overview.dart';

import '../../support/fake_transit_repository.dart';

void main() {
  testWidgets('shows placeholder rows while the feed is in flight, rather '
      'than an empty gap under the heading', (tester) async {
    _setViewport(tester);
    final gate = Completer<void>();
    final repository = FakeTransitRepository()..pendingLoad = gate.future;

    await tester.pumpWidget(_harness(repository));
    await tester.pump();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsOneWidget);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('replaces the placeholders with the loaded feed', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(_harness(FakeTransitRepository()));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
    expect(find.byKey(HomeKey.transitCard('evt-sun')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('names the planet and its position from the feed, not from '
      'placeholder copy', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(_harness(FakeTransitRepository()));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-moon')))
          .data,
      'Moon in Rohini',
      reason: 'a nakshatra change is placed by its nakshatra',
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-sun'))).data,
      'Sun in Virgo',
      reason: 'a sign change is placed by its sign',
    );
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardSubtitle('evt-moon')))
          .data,
      'Entering a new nakshatra',
    );
  });

  testWidgets('reads a nakshatra move in vedic terms, which is where the '
      'concept comes from', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(
      _harness(FakeTransitRepository(), theme: AppTheme.vedic),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-moon')))
          .data,
      'Moon in Rohini',
    );
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardSubtitle('evt-moon')))
          .data,
      'Entering a new nakshatra',
    );
  });

  testWidgets('places a nakshatra move by its sign in western mode, which '
      'has no nakshatra to name', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(
      _harness(FakeTransitRepository(), theme: AppTheme.western),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-moon')))
          .data,
      'Moon in Taurus',
    );
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardSubtitle('evt-moon')))
          .data,
      'Moving through Taurus',
    );
  });

  testWidgets('reports the window left against the device clock', (
    tester,
  ) async {
    _setViewport(tester);
    final now = DateTime.now();
    final repository = FakeTransitRepository(
      events: [
        TransitEvent(
          id: 'evt-soon',
          planet: 'Mercury',
          type: TransitEventType.direct,
          sign: 'Leo',
          nakshatra: 'Magha',
          from: now.subtract(const Duration(hours: 1)),
          to: now.add(const Duration(hours: 3, minutes: 30)),
        ),
      ],
    );

    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardTiming('evt-soon')))
          .data,
      'Active next 3h',
    );
  });

  testWidgets('hides the whole section on an empty feed, so Home does not '
      'carry a heading with nothing under it', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(_harness(FakeTransitRepository(events: const [])));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsNothing);
    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hides the section when the feed fails, rather than showing an '
      'error where a reading belongs', (tester) async {
    _setViewport(tester);
    final repository = FakeTransitRepository()
      ..failure = ApiException.customError(errorMessage: 'boom');

    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

void _setViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(FakeTransitRepository repository, {ThemeData? theme}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: theme ?? AppTheme.vedic,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider<HomeTransitCubit>(
            create: (_) => HomeTransitCubit(repository)..load(),
            child: const SingleChildScrollView(child: HomeTransitOverview()),
          ),
        ),
      ),
    );
