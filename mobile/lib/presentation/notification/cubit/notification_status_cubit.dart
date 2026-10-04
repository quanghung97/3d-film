import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/domain/notification/entities/notification_permission_state.dart';
import 'package:lifelight/domain/notification/i_notification_permission_manager.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';

@injectable
class NotificationStatusCubit extends Cubit<NotificationStatusState> {
  NotificationStatusCubit(this._permissionManager, this._notificationRepository)
    : super(const NotificationStatusState());

  final INotificationPermissionManager _permissionManager;
  final INotificationRepository _notificationRepository;
  int _operation = 0;

  Future<void> load() => refresh();

  /// Re-reads the permission and the account preference, e.g. on app resume.
  ///
  /// A background read: it never shows a checking state, and it emits only
  /// when a value actually changed. Finishing also releases a toggle it
  /// superseded.
  Future<void> refresh() async {
    final operation = ++_operation;
    if (state.showSettingsPrompt) {
      emit(state.copyWith(showSettingsPrompt: false));
    }
    try {
      final values = await Future.wait<Object?>([
        _permissionManager.getNotificationPermission(),
        _notificationRepository.getPushNotificationsEnabled(),
      ]);
      final status = values[0]! as NotificationPermissionState;
      final appEnabled = values[1]! as bool;
      if (isClosed || operation != _operation) return;
      emit(
        state.copyWith(
          status: status,
          appEnabled: appEnabled,
          isLoading: false,
          hasLoaded: true,
        ),
      );
    } catch (_) {
      if (isClosed || operation != _operation) return;
      emit(
        state.copyWith(
          status: NotificationPermissionState.unableToDetermine,
          appEnabled: false,
          isLoading: false,
          hasLoaded: true,
        ),
      );
    }
  }

  Future<void> toggle(bool enabled) async {
    if (state.isLoading) return;

    if (!enabled) {
      final operation = ++_operation;
      emit(state.copyWith(isLoading: true, showSettingsPrompt: false));
      try {
        final appEnabled = await _notificationRepository
            .setPushNotificationsEnabled(false);
        if (isClosed || operation != _operation) return;
        emit(state.copyWith(appEnabled: appEnabled, isLoading: false));
      } catch (_) {
        if (isClosed || operation != _operation) return;
        emit(state.copyWith(isLoading: false));
      }
      return;
    }

    final operation = ++_operation;
    emit(state.copyWith(isLoading: true, showSettingsPrompt: false));
    try {
      final status = state.status.isGranted
          ? state.status
          : await _permissionManager.requestNotificationPermission();
      if (isClosed || operation != _operation) return;

      if (!status.isGranted) {
        emit(
          state.copyWith(
            status: status,
            isLoading: false,
            showSettingsPrompt: true,
          ),
        );
        return;
      }

      final appEnabled = await _notificationRepository
          .setPushNotificationsEnabled(true);
      if (isClosed || operation != _operation) return;
      emit(
        state.copyWith(
          status: status,
          appEnabled: appEnabled,
          isLoading: false,
        ),
      );
    } catch (_) {
      if (isClosed || operation != _operation) return;
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> openSettings() async {
    await _permissionManager.openNotificationSettings();
    if (!isClosed) {
      emit(state.copyWith(showSettingsPrompt: false));
    }
  }
}

@immutable
class NotificationStatusState {
  const NotificationStatusState({
    this.status = NotificationPermissionState.notDetermined,
    this.appEnabled = true,
    this.isLoading = false,
    this.showSettingsPrompt = false,
    this.hasLoaded = false,
  });

  final NotificationPermissionState status;
  final bool appEnabled;
  final bool isLoading;
  final bool showSettingsPrompt;

  /// Whether the permission and account preference have been read at least
  /// once; until then the status is unknown rather than off.
  final bool hasLoaded;

  bool get isEnabled => appEnabled && status.isGranted;

  NotificationStatusState copyWith({
    NotificationPermissionState? status,
    bool? appEnabled,
    bool? isLoading,
    bool? showSettingsPrompt,
    bool? hasLoaded,
  }) => NotificationStatusState(
    status: status ?? this.status,
    appEnabled: appEnabled ?? this.appEnabled,
    isLoading: isLoading ?? this.isLoading,
    showSettingsPrompt: showSettingsPrompt ?? this.showSettingsPrompt,
    hasLoaded: hasLoaded ?? this.hasLoaded,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationStatusState &&
          other.status == status &&
          other.appEnabled == appEnabled &&
          other.isLoading == isLoading &&
          other.showSettingsPrompt == showSettingsPrompt &&
          other.hasLoaded == hasLoaded;

  @override
  int get hashCode =>
      Object.hash(status, appEnabled, isLoading, showSettingsPrompt, hasLoaded);
}
