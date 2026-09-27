import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';

part 'notification_list_bloc.freezed.dart';
part 'notification_list_event.dart';
part 'notification_list_state.dart';

/// Loads, paginates, and marks read the in-app notification feed.
@injectable
class NotificationListBloc
    extends Bloc<NotificationListEvent, NotificationListState> {
  NotificationListBloc(this._repository)
    : super(const NotificationListState()) {
    on<NotificationListStarted>(_onFirstPageRequested);
    on<NotificationListRefreshed>(_onFirstPageRequested);
    on<NotificationListLoadMoreRequested>(_onLoadMoreRequested);
    on<NotificationListReadRequested>(_onReadRequested);
  }

  final INotificationRepository _repository;
  var _requestVersion = 0;

  Future<void> _onFirstPageRequested(
    NotificationListEvent event,
    Emitter<NotificationListState> emit,
  ) async {
    if (state.status.isLoading && state.notifications.isEmpty) return;

    final requestVersion = ++_requestVersion;
    emit(
      state.copyWith(
        status: AppBlocStatus.loading,
        error: null,
        isLoadingMore: false,
      ),
    );

    try {
      final page = await _repository.getFeed();
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          notifications: page.notifications,
          page: 1,
          hasNextPage: page.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }

  Future<void> _onLoadMoreRequested(
    NotificationListLoadMoreRequested event,
    Emitter<NotificationListState> emit,
  ) async {
    if (state.status.isLoading || state.isLoadingMore || !state.hasNextPage) {
      return;
    }

    final requestVersion = ++_requestVersion;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true, error: null));

    try {
      final page = await _repository.getFeed(page: nextPage);
      if (emit.isDone || requestVersion != _requestVersion) return;

      final knownIds = state.notifications.map((n) => n.id).toSet();
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          notifications: [
            ...state.notifications,
            ...page.notifications.where((n) => knownIds.add(n.id)),
          ],
          page: nextPage,
          hasNextPage: page.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }

  /// Marks one notification read. The row is only updated locally after the
  /// server confirms, so a failed request leaves it unread rather than
  /// showing a read state the backend never recorded.
  Future<void> _onReadRequested(
    NotificationListReadRequested event,
    Emitter<NotificationListState> emit,
  ) async {
    final target = state.notifications
        .where((n) => n.id == event.notificationId)
        .firstOrNull;
    if (target == null || target.readAt != null) return;

    try {
      await _repository.markRead(event.notificationId);
    } on AppFailure {
      return;
    }
    if (emit.isDone) return;

    emit(
      state.copyWith(
        notifications: [
          for (final notification in state.notifications)
            if (notification.id == event.notificationId)
              notification.copyWith(readAt: DateTime.now().toUtc())
            else
              notification,
        ],
      ),
    );
  }
}
