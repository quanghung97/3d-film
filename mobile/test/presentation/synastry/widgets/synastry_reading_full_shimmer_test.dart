import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/reading/widgets/synastry_reading_full.dart';

import '../support/synastry_auth_bloc.dart';

void main() {
  testWidgets(
    'preview always offers unlock without premium narrative or shimmer',
    (tester) async {
      final preview = SynastryTurn(
        id: 'preview',
        profileId: 'p1',
        relationshipIntent: SynastryRelationshipIntent.love,
        astrologyMode: AstrologyMode.western,
        dashaWindowPreset: SynastryWindowPreset.threeYears,
        status: SynastryTurnStatus.answeredOpened,
        createdAt: DateTime.utc(2026),
        contentAccess: SynastryContentAccess.preview,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SynastryReadingFull(
              turn: preview,
              partnerName: null,
              tabIndex: 0,
              onTabChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.byKey(SynastryKey.readingUnlockButton), findsOneWidget);
      expect(find.byKey(SynastryKey.readingNarrative), findsNothing);
      expect(find.byKey(SynastryKey.readingShimmer), findsNothing);
    },
  );
  testWidgets(
    'keeps the full reading in shimmer while the turn is unfinished',
    (tester) async {
      await _pump(tester, isTurnDone: false);

      expect(find.byKey(SynastryKey.readingShimmer), findsOneWidget);
      expect(find.byKey(SynastryKey.readingSkeleton), findsOneWidget);
    },
  );

  testWidgets('removes shimmer after the turn emits done', (tester) async {
    await _pump(tester, isTurnDone: true);

    expect(find.byKey(SynastryKey.readingShimmer), findsNothing);
    expect(find.byKey(SynastryKey.readingNarrative), findsOneWidget);
  });
}

Future<void> _pump(WidgetTester tester, {required bool isTurnDone}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<AuthBloc>(
        create: (_) => SynastryAuthBloc(),
        child: Scaffold(
          body: SynastryReadingFull(
            turn: _turn,
            partnerName: null,
            tabIndex: 0,
            onTabChanged: (_) {},
            isTurnDone: isTurnDone,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

final _turn = SynastryTurn(
  id: 't1',
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: SynastryTurnStatus.answeredOpened,
  createdAt: DateTime.utc(2026, 9, 25),
  contentAccess: SynastryContentAccess.full,
);
