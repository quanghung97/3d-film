part of 'notification_list_bloc.dart';

@freezed
abstract class NotificationListState with _$NotificationListState {
  const factory NotificationListState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    @Default(<NotificationEntity>[]) List<NotificationEntity> notifications,
    @Default(1) int page,
    @Default(false) bool hasNextPage,
    @Default(false) bool isLoadingMore,
    ApiException? error,
  }) = _NotificationListState;
}
