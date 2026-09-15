import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/notification/apis/notification_api.dart';
import 'package:lifelight/data/notification/models/responses/notification_badge_response.dart';
import 'package:lifelight/data/notification/repositories/notification_repository_impl.dart';

void main() {
  test('maps the unread notification count from the badge envelope', () async {
    final repository = NotificationRepositoryImpl(_NotificationApi());

    expect(await repository.getUnreadCount(), 3);
  });
}

final class _NotificationApi implements NotificationApi {
  @override
  Future<ApiResponse<NotificationBadgeResponse>> getBadge() async =>
      const ApiResponse(
        success: true,
        message: 'Badge loaded',
        data: NotificationBadgeResponse(unreadCount: 3),
      );
}
