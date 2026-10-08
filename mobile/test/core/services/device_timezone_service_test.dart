import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/services/device_timezone_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter_timezone');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late DeviceTimezoneService service;

  setUp(() {
    service = DeviceTimezoneService();
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test(
    'reads the fresh native identifier on every call, not its label',
    () async {
      final calls = <MethodCall>[];
      final zones = ['Asia/Ho_Chi_Minh', 'America/New_York'];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return {
          'identifier': zones[calls.length - 1],
          'localizedName': 'Localized timezone label',
          'locale': 'en_US',
        };
      });

      expect(await service.getCurrentTimezone(), 'Asia/Ho_Chi_Minh');
      expect(await service.getCurrentTimezone(), 'America/New_York');
      expect(calls.map((call) => call.method), [
        'getLocalTimezone',
        'getLocalTimezone',
      ]);
      expect(calls.every((call) => call.arguments == null), isTrue);
    },
  );

  test('accepts UTC when it is the actual native timezone', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => 'UTC');

    expect(await service.getCurrentTimezone(), 'UTC');
  });

  test('platform failure is best effort and retries a fresh read', () async {
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (_) async {
      if (++calls == 1) {
        throw PlatformException(code: 'timezone_unavailable');
      }
      return {'identifier': 'Europe/Paris'};
    });

    expect(await service.getCurrentTimezone(), isNull);
    expect(await service.getCurrentTimezone(), 'Europe/Paris');
    expect(calls, 2);
  });

  test(
    'missing native plugin returns null rather than fabricated UTC',
    () async {
      expect(await service.getCurrentTimezone(), isNull);
    },
  );
}
