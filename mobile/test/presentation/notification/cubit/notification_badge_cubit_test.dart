import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import '../../../support/notification_repository_test_stubs.dart';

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

final class _NotificationRepository with NoopDeviceTokenRegistration implements INotificationRepository {
  _NotificationRepository(this._count) : _error = null;
  _NotificationRepository.error()
    : _count = null,
      _error = const AppFailure(AppFailureReason.network);

  final int? _count;
  final AppFailure? _error;

  @override
  Future<int> getUnreadCount() async {
    if (_error case final error?) throw error;
    return _count!;
  }

  @override
  Future<NotificationPageEntity> getFeed({
    int page = INotificationRepository.defaultPageSize,
    int limit = INotificationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<void> markRead(String notificationId) => throw UnimplementedError();
}
