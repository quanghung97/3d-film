import 'package:injectable/injectable.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/notification/apis/notification_api.dart';
import 'package:lifelight/data/notification/models/requests/register_device_token_request.dart';
import 'package:lifelight/data/notification/models/requests/update_notification_preferences_request.dart';
import 'package:lifelight/data/notification/models/requests/unregister_device_token_request.dart';
import 'package:lifelight/data/notification/models/responses/notification_response.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';

@LazySingleton(as: INotificationRepository)
class NotificationRepositoryImpl implements INotificationRepository {
  NotificationRepositoryImpl(this._api);

  final NotificationApi _api;

  @override
  Future<int> getUnreadCount() async => guardFailure(() async {
    return (await _api.getBadge()).requireData().unreadCount;
  });

  @override
  Future<NotificationEntity> getNotification(String notificationId) async =>
      guardFailure(
        () async => (await _api.getNotification(
          notificationId,
        )).requireData().toEntity(),
      );

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) async => guardFailure(() async {
    final response = await _api.getNotifications(page: page, limit: limit);
    return NotificationPageEntity(
      notifications: response
          .requireData()
          .map((notification) => notification.toEntity())
          .toList(growable: false),
      hasNextPage: response.meta?.hasNextPage ?? false,
    );
  });

  @override
  Future<void> markRead(String notificationId) async => guardFailure(() async {
    await _api.markRead(notificationId);
  });

  @override
  Future<bool> getPushNotificationsEnabled() async => guardFailure(() async {
    return (await _api.getPreferences())
        .requireData()
        .pushNotificationsEnabled;
  });

  @override
  Future<bool> setPushNotificationsEnabled(bool enabled) async => guardFailure(() async {
    return (await _api.updatePreferences(
      UpdateNotificationPreferencesRequest(pushNotificationsEnabled: enabled),
    )).requireData().pushNotificationsEnabled;
  });

  @override
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  }) async => guardFailure(() async {
    await _api.registerDeviceToken(
      RegisterDeviceTokenRequest(token: token, platform: platform),
    );
  });

  @override
  Future<void> unregisterDeviceToken(String token) async => guardFailure(() async {
    await _api.unregisterDeviceToken(
      UnregisterDeviceTokenRequest(token: token),
    );
  });
}
