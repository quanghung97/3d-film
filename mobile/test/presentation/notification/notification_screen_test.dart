import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/notification_screen.dart';

void main() {
  testWidgets('renders Ask turns in the notification card list', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(_AskRepository.withTurn()));
    await tester.pump();

    final item = find.byKey(NotificationKey.turnItem('turn-1'));
    expect(item, findsOneWidget);
    expect(tester.widget<InkWell>(item).onTap, isNotNull);
  });

  testWidgets('renders the notification empty state when Ask has no turns', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(_AskRepository.empty()));
    await tester.pump();

    final emptyMessage = find.byKey(NotificationKey.emptyMessage);
    expect(emptyMessage, findsOneWidget);
    expect(
      tester.widget<Text>(emptyMessage).data,
      AppLocalizations.of(
        tester.element(emptyMessage),
      )!.notificationScreenEmpty,
    );
  });
}

Widget _harness(IAskRepository repository) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<AskLetterListBloc>(
      create: (_) =>
          AskLetterListBloc(repository)
            ..add(const AskLetterListEvent.started()),
      child: const NotificationScreen(),
    ),
  ),
);

final class _AskRepository implements IAskRepository {
  _AskRepository(this._turns);

  factory _AskRepository.withTurn() => _AskRepository(<AskTurnEntity>[
    AskTurnEntity(
      id: 'turn-1',
      sessionId: 'session-1',
      question: 'What should I focus on?',
      status: AskTurnStatus.answered,
      mode: AskMode.vedic,
      createdAt: DateTime.utc(2026, 9, 15, 8),
    ),
  ]);

  factory _AskRepository.empty() => _AskRepository(<AskTurnEntity>[]);

  final List<AskTurnEntity> _turns;

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async =>
      AskTurnPageEntity(turns: _turns, hasNextPage: false);

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}
