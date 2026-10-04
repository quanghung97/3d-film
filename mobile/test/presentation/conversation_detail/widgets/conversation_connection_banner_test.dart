import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_connection_banner.dart';

void main() {
  // Like a messaging app, the banner speaks up only once the connection is
  // lost: an ordinary connect or a silent refresh shows nothing.
  group('stays hidden while the connection is healthy', () {
    for (final state in [
      const ConversationDetailState(
        connectionState: ConversationConnectionState.connecting,
      ),
      const ConversationDetailState(
        connectionState: ConversationConnectionState.live,
      ),
      const ConversationDetailState(),
      const ConversationDetailState(
        snapshotSource: ConversationSnapshotSource.cache,
        isRefreshing: true,
      ),
    ]) {
      testWidgets('${state.connectionState.name}, '
          '${state.snapshotSource.name}, refreshing ${state.isRefreshing}', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(state));

        expect(
          find.byKey(ConversationDetailKey.connectionBanner),
          findsNothing,
        );
      });
    }
  });

  testWidgets('says it is reconnecting after the stream drops', (tester) async {
    await tester.pumpWidget(
      _harness(
        const ConversationDetailState(
          connectionState: ConversationConnectionState.reconnecting,
        ),
      ),
    );

    final banner = find.byKey(ConversationDetailKey.connectionBanner);
    final l10n = AppLocalizations.of(tester.element(banner))!;
    expect(
      tester
          .widget<Text>(find.byKey(ConversationDetailKey.connectionBannerText))
          .data,
      l10n.conversationDetailReconnecting,
    );
  });

  testWidgets('says the messages are saved ones while offline', (tester) async {
    await tester.pumpWidget(
      _harness(
        const ConversationDetailState(
          connectionState: ConversationConnectionState.offline,
        ),
      ),
    );

    final banner = find.byKey(ConversationDetailKey.connectionBanner);
    final l10n = AppLocalizations.of(tester.element(banner))!;
    expect(
      tester
          .widget<Text>(find.byKey(ConversationDetailKey.connectionBannerText))
          .data,
      l10n.conversationDetailOffline,
    );
  });
}

Widget _harness(ConversationDetailState state) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: ConversationConnectionBanner(state: state)),
  ),
);
