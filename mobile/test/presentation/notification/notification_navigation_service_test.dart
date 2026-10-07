import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';

void main() {
  testWidgets('a sealed synastry push opens the sealed envelope', (
    tester,
  ) async {
    final repository = _Repository(
      currentTurn: _turn(SynastryTurnStatus.answeredSealed),
    );
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    final service = NotificationNavigationService(repository);
    unawaited(
      service.followPushData(tester.element(find.byKey(_homeKey)), {
        'type': 'synastry-answered',
        'turnId': 't1',
        'notificationId': 'n1',
      }),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(_sealedKey), findsOneWidget);
    expect(repository.openedIds, isEmpty);
  });

  testWidgets('an opened synastry push opens the full reading', (tester) async {
    final repository = _Repository(
      currentTurn: _turn(SynastryTurnStatus.answeredOpened),
      openedTurn: _turn(
        SynastryTurnStatus.answeredOpened,
        access: SynastryContentAccess.full,
        resultText: 'full reading',
      ),
    );
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    final service = NotificationNavigationService(repository);
    unawaited(
      service.followPushData(tester.element(find.byKey(_homeKey)), {
        'type': 'synastry-answered',
        'turnId': 't1',
        'notificationId': 'n1',
      }),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(_readingKey), findsOneWidget);
    expect(repository.openedIds, ['t1']);
  });

  testWidgets('duplicate delivery does not stack the same synastry route', (
    tester,
  ) async {
    final repository = _Repository(
      currentTurn: _turn(SynastryTurnStatus.answeredSealed),
    );
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    final service = NotificationNavigationService(repository);
    final context = tester.element(find.byKey(_homeKey));
    const data = {
      'type': 'synastry-answered',
      'turnId': 't1',
      'notificationId': 'n1',
    };
    unawaited(service.followPushData(context, data));
    unawaited(service.followPushData(context, data));
    await tester.pumpAndSettle();

    expect(find.byKey(_sealedKey), findsOneWidget);
    expect(repository.getTurnCalls, 1);
  });

  testWidgets('same turn from a push and in-app entry opens one destination', (
    tester,
  ) async {
    final repository = _Repository(
      currentTurn: _turn(SynastryTurnStatus.answeredSealed),
    );
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    final service = NotificationNavigationService(repository);
    final context = tester.element(find.byKey(_homeKey));
    unawaited(
      service.followPushData(context, const {
        'type': 'synastry-answered',
        'turnId': 't1',
        'notificationId': 'n-push',
      }),
    );
    unawaited(
      service.followNotification(
        context,
        NotificationEntity(
          id: 'n-feed',
          type: NotificationType.synastryAnswered,
          title: 'Synastry ready',
          body: 'Open your reading',
          createdAt: DateTime.utc(2026, 9, 25),
          data: const {'turnId': 't1'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(_sealedKey), findsOneWidget);
    expect(repository.getTurnCalls, 1);
    expect(router.routerDelegate.currentConfiguration.matches.length, 2);
  }, timeout: const Timeout(Duration(seconds: 10)));

  testWidgets('an in-app synastry notification uses the same status routing', (
    tester,
  ) async {
    final repository = _Repository(
      currentTurn: _turn(SynastryTurnStatus.answeredOpened),
      openedTurn: _turn(
        SynastryTurnStatus.answeredOpened,
        access: SynastryContentAccess.full,
        resultText: 'full reading',
      ),
    );
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    final service = NotificationNavigationService(repository);
    final context = tester.element(find.byKey(_homeKey));
    unawaited(
      service.followNotification(
        context,
        NotificationEntity(
          id: 'n1',
          type: NotificationType.synastryAnswered,
          title: 'Synastry ready',
          body: 'Open your reading',
          createdAt: DateTime.utc(2026, 9, 25),
          data: const {'turnId': 't1'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(_readingKey), findsOneWidget);
    expect(repository.openedIds, ['t1']);
  });

  testWidgets(
    'a turn whose envelope was opened can be followed again from its notice',
    (tester) async {
      final repository = _Repository(
        currentTurn: _turn(SynastryTurnStatus.answeredSealed),
      );
      final router = _router();
      addTearDown(router.dispose);
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      final service = NotificationNavigationService(repository);
      final notice = NotificationEntity(
        id: 'n1',
        type: NotificationType.synastryAnswered,
        title: 'Synastry ready',
        body: 'Open your reading',
        createdAt: DateTime.utc(2026, 9, 25),
        data: const {'turnId': 't1'},
      );
      unawaited(
        service.followNotification(
          tester.element(find.byKey(_homeKey)),
          notice,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_sealedKey), findsOneWidget);

      // The envelope opens into the reading by replacing itself, as F-06
      // does, and the reader then goes back home.
      final opened = _turn(
        SynastryTurnStatus.answeredOpened,
        access: SynastryContentAccess.full,
        resultText: 'full reading',
      );
      unawaited(
        router.pushReplacement(
          Routes.synastryReading,
          extra: SynastryReadingArgs(turn: opened),
        ),
      );
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byKey(_homeKey), findsOneWidget);

      repository
        ..currentTurn = opened
        ..openedTurn = opened;
      unawaited(
        service.followNotification(
          tester.element(find.byKey(_homeKey)),
          notice,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(_readingKey), findsOneWidget);
    },
  );
}

const _homeKey = ValueKey<String>('test.home');
const _sealedKey = ValueKey<String>('test.synastry.sealed');
const _readingKey = ValueKey<String>('test.synastry.reading');

GoRouter _router() => GoRouter(
  initialLocation: Routes.home,
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (_, _) => const Scaffold(key: _homeKey),
    ),
    GoRoute(path: Routes.synastryLetters, builder: (_, _) => const Scaffold()),
    GoRoute(
      path: Routes.synastryResult,
      builder: (_, _) => const Scaffold(key: _sealedKey),
    ),
    GoRoute(
      path: Routes.synastryReading,
      builder: (_, _) => const Scaffold(key: _readingKey),
    ),
  ],
);

Widget _app(GoRouter router) => MaterialApp.router(routerConfig: router);

SynastryTurn _turn(
  SynastryTurnStatus status, {
  SynastryContentAccess? access,
  String? resultText,
}) => SynastryTurn(
  id: 't1',
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: status,
  createdAt: DateTime.utc(2026, 9, 25),
  contentAccess: access,
  resultText: resultText,
);

final class _Repository implements ISynastryRepository {
  _Repository({required this.currentTurn, this.openedTurn});

  SynastryTurn currentTurn;
  SynastryTurn? openedTurn;
  final openedIds = <String>[];
  int getTurnCalls = 0;

  @override
  Future<SynastryTurn> getTurn(String turnId) async {
    getTurnCalls++;
    return currentTurn;
  }

  @override
  Future<SynastryTurn> openTurn(String turnId) async {
    openedIds.add(turnId);
    return openedTurn ?? currentTurn;
  }

  @override
  Future<List<SynastryProfile>> getProfiles() => throw UnimplementedError();

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryWallet> getWallet() => throw UnimplementedError();

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      const Stream.empty();
}
