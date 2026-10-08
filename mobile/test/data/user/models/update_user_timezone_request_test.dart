import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/user/models/update_user_timezone_request.dart';

void main() {
  test('serializes only the account device IANA timezone', () {
    const request = UpdateUserTimezoneRequest(timezone: 'Asia/Ho_Chi_Minh');

    expect(request.toJson(), {'timezone': 'Asia/Ho_Chi_Minh'});
  });

  test('round-trips an open IANA alias without normalization', () {
    final request = UpdateUserTimezoneRequest.fromJson({
      'timezone': 'US/Eastern',
    });

    expect(request.timezone, 'US/Eastern');
    expect(request.toJson(), {'timezone': 'US/Eastern'});
  });
}
