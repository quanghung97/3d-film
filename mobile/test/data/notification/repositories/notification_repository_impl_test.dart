import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/notification/apis/notification_api.dart';
import 'package:lifelight/data/notification/models/requests/register_device_token_request.dart';
import 'package:lifelight/data/notification/models/requests/unregister_device_token_request.dart';
import 'package:lifelight/data/notification/models/requests/update_notification_preferences_request.dart';
import 'package:lifelight/data/notification/models/responses/notification_badge_response.dart';
import 'package:lifelight/data/notification/models/responses/notification_preferences_response.dart';
import 'package:lifelight/data/notification/models/responses/notification_response.dart';
import 'package:lifelight/data/notification/repositories/notification_repository_impl.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';

void main() {
  test(
    'resolves one owned notification envelope without marking it read',
    () async {
      final api = _NotificationApi();
      final notice = await NotificationRepositoryImpl(
        api,
      ).getNotification('notif-1');
      expect(api.requestedId, 'notif-1');
      expect(notice.id, 'notif-1');
      expect(notice.action, isNotNull);
      expect(api.markedReadId, isNull);
    },
  );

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

  test(
    'marks a notification as read through the existing API contract',
    () async {
      final api = _NotificationApi();
      final repository = NotificationRepositoryImpl(api);

      await repository.markRead('notif-1');

      expect(api.markedReadId, 'notif-1');
    },
  );

  test('registers a device token with its platform', () async {
    final api = _NotificationApi();
    final repository = NotificationRepositoryImpl(api);

    await repository.registerDeviceToken(
      token: 'fcm-token-1',
      platform: DevicePlatform.android,
    );

    expect(api.registeredToken, 'fcm-token-1');
    expect(api.registeredPlatform, DevicePlatform.android);
  });

  test('unregisters a device token', () async {
    final api = _NotificationApi();
    final repository = NotificationRepositoryImpl(api);

    await repository.unregisterDeviceToken('fcm-token-1');

    expect(api.unregisteredToken, 'fcm-token-1');
  });

  test('wraps a device-token transport failure as a typed failure', () async {
    // A raw DioException must not escape the data boundary into presentation.
    final repository = NotificationRepositoryImpl(_FailingNotificationApi());

    await expectLater(
      repository.registerDeviceToken(
        token: 'fcm-token-1',
        platform: DevicePlatform.ios,
      ),
      throwsA(allOf(isA<AppFailure>(), isNot(isA<ApiException>()))),
    );
  });
}

final class _NotificationApi implements NotificationApi {
  String? requestedId;
  int? requestedPage;
  int? requestedLimit;
  String? markedReadId;
  String? registeredToken;
  DevicePlatform? registeredPlatform;
  String? unregisteredToken;

  @override
  Future<ApiResponse<NotificationResponse>> getNotification(String id) async {
    requestedId = id;
    return ApiResponse(
      success: true,
      message: 'Owned notice',
      data: NotificationResponse(
        id: id,
        type: NotificationType.askAnswered,
        title: 'Reply',
        body: 'Letters',
        createdAt: DateTime.utc(2026, 10, 13),
        data: const {
          'action': {'version': 1, 'type': 'letters'},
        },
      ),
    );
  }

  @override
  Future<void> registerDeviceToken(RegisterDeviceTokenRequest request) async {
    registeredToken = request.token;
    registeredPlatform = request.platform;
  }

  @override
  Future<void> unregisterDeviceToken(
    UnregisterDeviceTokenRequest request,
  ) async {
    unregisteredToken = request.token;
  }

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

  @override
  Future<ApiResponse<NotificationPreferencesResponse>> getPreferences() {
    throw UnimplementedError();
  }

  @override
  Future<ApiResponse<NotificationPreferencesResponse>> updatePreferences(
    UpdateNotificationPreferencesRequest request,
  ) {
    throw UnimplementedError();
  }
}

final class _FailingNotificationApi extends _NotificationApi {
  @override
  Future<void> registerDeviceToken(RegisterDeviceTokenRequest request) =>
      Future<void>.error(
        DioException(requestOptions: RequestOptions(path: '/x')),
      );
}
