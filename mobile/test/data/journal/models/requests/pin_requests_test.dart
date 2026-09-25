import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/journal/models/requests/reset_pin_request.dart';
import 'package:lifelight/data/journal/models/requests/set_pin_request.dart';
import 'package:lifelight/data/journal/models/requests/unlock_request.dart';

void main() {
  test('SetPinRequest.toJson sends pin and confirmPin', () {
    const request = SetPinRequest(pin: '123456', confirmPin: '123456');

    expect(request.toJson(), {'pin': '123456', 'confirmPin': '123456'});
  });

  test('UnlockRequest.toJson sends only pin', () {
    const request = UnlockRequest(pin: '123456');

    expect(request.toJson(), {'pin': '123456'});
  });

  test('ResetPinRequest.toJson sends pin and confirmPin', () {
    const request = ResetPinRequest(
      pin: '654321',
      confirmPin: '654321',
      resetToken: 'reset-token',
    );

    expect(request.toJson(), {
      'pin': '654321',
      'confirmPin': '654321',
      'resetToken': 'reset-token',
    });
  });
}
