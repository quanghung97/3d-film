import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

void main() {
  test('shows the badge only when unread notifications exist', () async {
    final cubit = NotificationBadgeCubit(_NotificationRepository(2));
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, isTrue);
  });

  test('keeps the badge hidden when the count request fails', () async {
    final cubit = NotificationBadgeCubit(_NotificationRepository.error());
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, isFalse);
  });
}

final class _NotificationRepository implements INotificationRepository {
  _NotificationRepository(this._count) : _error = null;
  _NotificationRepository.error()
    : _count = null,
      _error = ApiException.customError(errorMessage: 'offline');

  final int? _count;
  final ApiException? _error;

  @override
  Future<int> getUnreadCount() async {
    if (_error case final error?) throw error;
    return _count!;
  }
}
