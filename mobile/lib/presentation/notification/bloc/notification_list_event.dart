part of 'notification_list_bloc.dart';

@freezed
sealed class NotificationListEvent with _$NotificationListEvent {
  const factory NotificationListEvent.started() = NotificationListStarted;

  const factory NotificationListEvent.refreshed() = NotificationListRefreshed;

  const factory NotificationListEvent.loadMoreRequested() =
      NotificationListLoadMoreRequested;

  const factory NotificationListEvent.readRequested(String notificationId) =
      NotificationListReadRequested;
}
