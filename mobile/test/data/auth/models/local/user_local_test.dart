import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/models/local/user_local.dart';

void main() {
  test('preserves user onboarding data in the local cache', () {
    final user = UserLocal.fromJson({
      'id': 'user-1',
      'email': null,
      'name': 'Nguyen Van A',
      'avatar_url': null,
      'is_new_user': true,
      'has_completed_onboarding': false,
      'language': 'vi',
      'access_mode': 'journal',
    });

    expect(user.toEntity().isNewUser, isTrue);
    expect(user.toEntity().hasCompletedOnboarding, isFalse);
    expect(user.toEntity().language, 'vi');
    expect(user.toEntity().accessMode, 'journal');
    expect(user.toJson()['is_new_user'], isTrue);
    expect(user.toJson()['has_completed_onboarding'], isFalse);
    expect(user.toJson()['language'], 'vi');
    expect(user.toJson()['access_mode'], 'journal');
  });

  test(
    'uses compatible defaults for cached users saved before these fields',
    () {
      final user = UserLocal.fromJson({'id': 'user-1'});

      expect(user.toEntity().isNewUser, isFalse);
      expect(user.toEntity().hasCompletedOnboarding, isFalse);
      expect(user.toEntity().language, 'en');
      expect(user.toEntity().accessMode, isNull);
    },
  );
}
