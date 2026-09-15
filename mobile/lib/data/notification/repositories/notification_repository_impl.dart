import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/notification/apis/notification_api.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';

@LazySingleton(as: INotificationRepository)
class NotificationRepositoryImpl implements INotificationRepository {
  NotificationRepositoryImpl(this._api);

  final NotificationApi _api;

  @override
  Future<int> getUnreadCount() async {
    try {
      return (await _api.getBadge()).requireData().unreadCount;
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }
}
