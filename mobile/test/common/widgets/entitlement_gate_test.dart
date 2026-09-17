import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/entitlement_gate.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';

import '../../support/test_auth_bloc.dart';

void main() {
  group('EntitlementGate', () {
    testWidgets('requests an entitlement refresh when it is first shown', (
      tester,
    ) async {
      final bloc = TestAuthBloc();

      await tester.pumpWidget(_harness(bloc));
      await tester.pump();

      expect(
        bloc.dispatchedEvents,
        contains(isA<AuthEntitlementRefreshRequested>()),
      );
    });

    testWidgets('is not ready before the refresh has been requested', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(TestAuthBloc()));

      expect(find.text('ready'), findsNothing);
      expect(find.text('waiting'), findsOneWidget);
    });

    testWidgets('becomes ready once the quota has landed', (tester) async {
      await tester.pumpWidget(
        _harness(TestAuthBloc.withQuota(remaining: 0, limit: 1)),
      );
      await tester.pump();

      expect(
        find.text('ready'),
        findsOneWidget,
        reason: 'an exhausted quota is still a resolved quota',
      );
    });

    testWidgets('stays gated while the caller precondition is unmet', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          TestAuthBloc.withQuota(remaining: 1, limit: 1),
          alsoWaitFor: false,
        ),
      );
      await tester.pump();

      expect(find.text('waiting'), findsOneWidget);
    });
  });
}

Widget _harness(AuthBloc bloc, {bool alsoWaitFor = true}) => MaterialApp(
  home: BlocProvider<AuthBloc>.value(
    value: bloc,
    child: Scaffold(
      body: EntitlementGate(
        alsoWaitFor: alsoWaitFor,
        builder: (context, isReady) => Text(isReady ? 'ready' : 'waiting'),
      ),
    ),
  ),
);
