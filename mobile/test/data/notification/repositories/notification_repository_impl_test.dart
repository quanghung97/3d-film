import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/notification/apis/notification_api.dart';
import 'package:lifelight/data/notification/models/responses/notification_badge_response.dart';
import 'package:lifelight/data/notification/models/responses/notification_response.dart';
import 'package:lifelight/data/notification/repositories/notification_repository_impl.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';

void main() {
  test('maps the unread notification count from the badge envelope', () async {
    final repository = NotificationRepositoryImpl(_NotificationApi());

    expect(await repository.getUnreadCount(), 3);
  });

  test('maps the notification feed envelope to a domain page', () async {
    final api = _NotificationApi();
    final repository = NotificationRepositoryImpl(api);

    final page = await repository.getFeed(page: 2, limit: 10);

    expect(api.requestedPage, 2);
    expect(api.requestedLimit, 10);
    expect(page.notifications, hasLength(1));
    expect(page.notifications.single.id, 'notif-1');
    expect(page.notifications.single.type, NotificationType.askAnswered);
    expect(page.hasNextPage, isTrue);
  });

  test('marks a notification as read through the existing API contract', () async {
    final api = _NotificationApi();
    final repository = NotificationRepositoryImpl(api);

    await repository.markRead('notif-1');

    expect(api.markedReadId, 'notif-1');
  });
}

final class _NotificationApi implements NotificationApi {
  int? requestedPage;
  int? requestedLimit;
  String? markedReadId;

  @override
  Future<ApiResponse<NotificationBadgeResponse>> getBadge() async =>
      const ApiResponse(
        success: true,
        message: 'Badge loaded',
        data: NotificationBadgeResponse(unreadCount: 3),
      );

  @override
  Future<ApiResponse<List<NotificationResponse>>> getNotifications({
    required int page,
    required int limit,
  }) async {
    requestedPage = page;
    requestedLimit = limit;
    return ApiResponse(
      success: true,
      message: 'Notifications loaded',
      data: [
        NotificationResponse(
          id: 'notif-1',
          type: NotificationType.askAnswered,
          title: 'Your Ask reply is ready',
          body: 'Open the letter to reveal your answer.',
          createdAt: DateTime.utc(2026, 9, 14, 8),
        ),
      ],
      meta: ApiPaginationMeta(
        limit: limit,
        hasNextPage: true,
        hasPrevPage: page > 1,
        page: page,
        total: 2,
        totalPages: 2,
      ),
    );
  }

  @override
  Future<void> markRead(String id) async {
    markedReadId = id;
  }
}
