import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/notification/models/responses/notification_badge_response.dart';
import 'package:retrofit/retrofit.dart';

part 'notification_api.g.dart';

@RestApi()
@injectable
abstract class NotificationApi {
  @factoryMethod
  factory NotificationApi(@Named(DioScope.main) Dio dio) = _NotificationApi;

  @GET('/notifications/badge')
  Future<ApiResponse<NotificationBadgeResponse>> getBadge();
}
