import 'dart:io';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_stream_event.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:astara/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
import 'package:astara/presentation/synastry/synastry_reading_screen.dart';
import 'package:astara/presentation/paywall/paywall_screen.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import '../test/presentation/synastry/support/synastry_auth_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/data/synastry/models/responses/synastry_turn_response.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';

// Controlled transport fixture: no Store, backend or production network calls.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final locale in ['en', 'vi']) {
    testWidgets('$locale Free preview ends at Yoni and opens paywall', (
      tester,
    ) async {
      final turn = SynastryTurnResponse.fromJson(_preview).toEntity();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>(create: (_) => SynastryAuthBloc()),
                BlocProvider(
                  create: (_) =>
                      SynastryReadingFlowBloc(_ReadingRepository(turn)),
                ),
                BlocProvider(create: (_) => SynastryReadingTabCubit()),
              ],
              child: SynastryReadingScreen(turn: turn, partnerName: 'Partner'),
            ),
          ),
          GoRoute(
            path: Routes.paywall,
            builder: (context, _) => BlocProvider(
              create: (_) => PaywallBloc(
                _Store(),
                _Payment(),
                const NoopAnalyticsService(),
              )..add(const PaywallEvent.productsRequested()),
              child: const PaywallScreen(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(SynastryKey.readingKootaCard('yoni')), findsOneWidget);
      expect(find.byKey(SynastryKey.readingKootaCard('gana')), findsNothing);
      expect(find.byKey(SynastryKey.readingNarrative), findsNothing);
      final unlock = find.byKey(SynastryKey.readingUnlockButton);
      await tester.ensureVisible(unlock);
      await tester.pumpAndSettle();
      await _capture(binding, 'free-preview', locale);
      await tester.tap(unlock);
      await tester.pumpAndSettle();
      expect(
        find.byKey(PaywallKey.planCard(StoreProductId.annual.wireValue)),
        findsOneWidget,
      );
      await _capture(binding, 'production-paywall', locale);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final full = SynastryTurnResponse.fromJson({
        ..._preview,
        'contentAccess': 'full',
        'result': {
          ...(_preview['result'] as Map<String, dynamic>),
          'synastry': {
            'lagnaComparison': {
              'signA': 'Leo',
              'signB': 'Leo',
              'sameSign': true,
              'lordRelationship': 'same',
            },
            'houseOverlay': [],
            'crossAspects': [],
            'tightConjunctions': [],
          },
          'ashtaKoota': {
            'total': 28,
            'maxTotal': 36,
            'scores': [
              for (final (factor, maximum) in [
                ('Varna', 1),
                ('Vashya', 2),
                ('Tara', 3),
                ('Yoni', 4),
                ('Graha Maitri', 5),
                ('Gana', 6),
                ('Bhakoot', 7),
                ('Nadi', 8),
              ])
                {
                  'factor': factor,
                  'vedicFactor': factor,
                  'score': maximum,
                  'maxScore': maximum,
                  'detail': 'Compatible',
                },
            ],
          },
        },
        'resultText': locale == 'vi'
            ? 'Hai bạn có sự hòa hợp tự nhiên và cùng nuôi dưỡng mối quan hệ.'
            : 'You share a natural connection and nurture your relationship together.',
      }).toEntity();
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            debugShowCheckedModeBanner: false,
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>(
                  create: (_) => SynastryAuthBloc(
                    user: UserEntity(
                      id: 'policy-pro',
                      isNewUser: false,
                      hasCompletedOnboarding: true,
                      language: locale,
                      plan: PaymentPlan.pro,
                    ),
                  ),
                ),
                BlocProvider(
                  create: (_) =>
                      SynastryReadingFlowBloc(_ReadingRepository(full)),
                ),
                BlocProvider(create: (_) => SynastryReadingTabCubit()),
              ],
              child: SynastryReadingScreen(turn: full, partnerName: 'Partner'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(SynastryKey.readingUnlockButton), findsNothing);
      expect(find.byKey(SynastryKey.readingOverviewTab), findsOneWidget);
      expect(full.result!.ashtaKoota.scores, hasLength(8));
      expect(full.resultText, isNotEmpty);
      expect(find.byKey(SynastryKey.readingKootaCard('nadi')), findsOneWidget);
      await _capture(binding, 'pro-full', locale);
      final narrative = find.byKey(SynastryKey.readingNarrative);
      expect(narrative, findsOneWidget);
      await tester.drag(
        find.byKey(SynastryKey.readingScroll),
        const Offset(0, -1600),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(narrative).bottom,
        lessThan(
          tester.view.physicalSize.height / tester.view.devicePixelRatio,
        ),
      );
      await _capture(binding, 'pro-premium-narrative', locale);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

Future<void> _capture(
  IntegrationTestWidgetsFlutterBinding binding,
  String state,
  String locale,
) async {
  final bytes = await binding.takeScreenshot(
    'synastry--$state--iphone-14-pro-max--$locale--western',
  );
  const output = String.fromEnvironment('POLICY_SCREENSHOT_DIR');
  if (output.isNotEmpty) {
    final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
      RegExp('[:.]'),
      '-',
    );
    await File(
      '$output/synastry--$state--iphone-14-pro-max--$locale--western--$stamp.png',
    ).writeAsBytes(bytes);
  }
}

final class _ReadingRepository implements ISynastryRepository {
  _ReadingRepository(this.turn);
  final SynastryTurn turn;
  @override
  Future<SynastryTurn> openTurn(String turnId) async => turn;
  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      Stream.value(SynastryDoneStreamEvent(sequence: 1, turnId: turnId));
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Store implements IIapService {
  @override
  Stream<IapPurchase> get purchaseUpdates => const Stream.empty();
  @override
  Future<List<IapProduct>> queryProducts() async => [
    for (final id in StoreProductId.values)
      IapProduct(
        productId: id,
        title: id.name,
        priceDisplay: id == StoreProductId.annual ? r'$79.99' : r'$9.99',
        rawPrice: id == StoreProductId.annual ? 79.99 : 9.99,
        currencyCode: 'USD',
      ),
  ];
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('No store action authorized in screenshot journey');
}

final class _Payment implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError(
    'No purchase verification authorized in screenshot journey',
  );
}

final _preview = <String, dynamic>{
  'id': 'preview-turn',
  'profileId': 'partner',
  'relationshipIntent': 'love',
  'astrologyMode': 'western',
  'dashaWindowPreset': '3y',
  'status': 'answered_opened',
  'contentAccess': 'preview',
  'createdAt': '2026-10-30T00:00:00Z',
  'result': {
    'mode': 'western',
    'partnerA': _partner,
    'partnerB': _partner,
    'ashtaKoota': {
      'total': 28,
      'maxTotal': 36,
      'scores': [
        for (final (factor, maximum) in [
          ('Varna', 1),
          ('Vashya', 2),
          ('Tara', 3),
          ('Yoni', 4),
        ])
          {
            'factor': factor,
            'vedicFactor': factor,
            'score': maximum,
            'maxScore': maximum,
            'detail': 'Compatible',
          },
      ],
    },
    'synastry': {
      'houseOverlay': [],
      'crossAspects': [],
      'tightConjunctions': [],
    },
  },
};
const _partner = {
  'ascSign': 'Leo',
  'birthInfo': {
    'date': '1992-04-18',
    'time': '07:30:00',
    'place': 'Hanoi',
    'latitude': 21.0285,
    'longitude': 105.8542,
    'timezone': 'Asia/Ho_Chi_Minh',
  },
};
