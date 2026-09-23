import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';

/// Owns the Home header's unread notification indicator for its route lifetime.
@injectable
class NotificationBadgeCubit extends Cubit<bool> {
  NotificationBadgeCubit(this._notificationRepository) : super(false);

  final INotificationRepository _notificationRepository;
  // var _requestVersion = 0;

  Future<void> load() async {
    // TODO: Temporarily disabled loading of unread notifications.
    return;

    // final requestVersion = ++_requestVersion;
    // try {
    //   final unreadCount = await _notificationRepository.getUnreadCount();
    //   if (isClosed || requestVersion != _requestVersion) return;
    //   emit(unreadCount > 0);
    // } on ApiException {
    //   if (isClosed || requestVersion != _requestVersion) return;
    //   emit(false);
    // }
  }
}
