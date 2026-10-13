import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/notification/models/requests/register_device_token_request.dart';
import 'package:lifelight/data/notification/models/requests/update_notification_preferences_request.dart';
import 'package:lifelight/data/notification/models/requests/unregister_device_token_request.dart';
import 'package:lifelight/data/notification/models/responses/notification_badge_response.dart';
import 'package:lifelight/data/notification/models/responses/notification_preferences_response.dart';
import 'package:lifelight/data/notification/models/responses/notification_response.dart';
import 'package:retrofit/retrofit.dart';

part 'notification_api.g.dart';

@RestApi()
@injectable
abstract class NotificationApi {
  @factoryMethod
  factory NotificationApi(@Named(DioScope.main) Dio dio) = _NotificationApi;

  @GET('/notifications/badge')
  Future<ApiResponse<NotificationBadgeResponse>> getBadge();

  @GET('/notifications/preferences')
  Future<ApiResponse<NotificationPreferencesResponse>> getPreferences();

  @PATCH('/notifications/preferences')
  Future<ApiResponse<NotificationPreferencesResponse>> updatePreferences(
    @Body() UpdateNotificationPreferencesRequest request,
  );

  @GET('/notifications')
  Future<ApiResponse<List<NotificationResponse>>> getNotifications({
    @Query('page') required int page,
    @Query('limit') required int limit,
  });

  @GET('/notifications/{id}')
  Future<ApiResponse<NotificationResponse>> getNotification(
    @Path('id') String id,
  );

  @PATCH('/notifications/{id}/read')
  Future<void> markRead(@Path('id') String id);

  @POST('/notifications/device-tokens')
  Future<void> registerDeviceToken(@Body() RegisterDeviceTokenRequest request);

  @DELETE('/notifications/device-tokens')
  Future<void> unregisterDeviceToken(
    @Body() UnregisterDeviceTokenRequest request,
  );
}
