import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_turn_push.dart';

/// Pure decoding logic, kept separate from [SynastryWorkflowBloc] so the
/// "which push matters" question is unit-testable without a bloc, a stream,
/// or a fake [PushNotificationService].
void main() {
  group('SynastryTurnPush.resolves', () {
    test('true for a synastry-answered push naming the turn', () {
      expect(
        SynastryTurnPush.resolves(
          const {'type': 'synastry-answered', 'turnId': 't1'},
          turnId: 't1',
        ),
        isTrue,
      );
    });

    test('true for a synastry-failed push naming the turn', () {
      expect(
        SynastryTurnPush.resolves(
          const {'type': 'synastry-failed', 'turnId': 't1'},
          turnId: 't1',
        ),
        isTrue,
      );
    });

    test('false for a push naming a different turn', () {
      expect(
        SynastryTurnPush.resolves(
          const {'type': 'synastry-answered', 'turnId': 't2'},
          turnId: 't1',
        ),
        isFalse,
      );
    });

    test('false for an unrelated push type', () {
      expect(
        SynastryTurnPush.resolves(
          const {'type': 'ask-answered', 'turnId': 't1'},
          turnId: 't1',
        ),
        isFalse,
        reason: 'ask-answered belongs to a different feature entirely',
      );
    });

    test('false when the payload carries no turn id', () {
      expect(
        SynastryTurnPush.resolves(
          const {'type': 'synastry-answered'},
          turnId: 't1',
        ),
        isFalse,
      );
    });

    test('false for a type string this build does not recognise', () {
      // Mirrors NotificationType.fromWireValue's own fallback: an older
      // client must not crash or misfire on a newer server's push type.
      expect(
        SynastryTurnPush.resolves(
          const {'type': 'some-future-type', 'turnId': 't1'},
          turnId: 't1',
        ),
        isFalse,
      );
    });
  });
}
