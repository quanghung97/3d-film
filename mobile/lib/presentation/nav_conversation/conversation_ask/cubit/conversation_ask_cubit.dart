import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';

@immutable
class ConversationAskState {
  const ConversationAskState({
    this.hasUnreadReply = false,
    this.permission,
    this.isRequestingLocation = false,
  });

  final bool hasUnreadReply;
  final LocationPermissionState? permission;
  final bool isRequestingLocation;

  ConversationAskState copyWith({
    bool? hasUnreadReply,
    LocationPermissionState? permission,
    bool? isRequestingLocation,
  }) => ConversationAskState(
    hasUnreadReply: hasUnreadReply ?? this.hasUnreadReply,
    permission: permission ?? this.permission,
    isRequestingLocation: isRequestingLocation ?? this.isRequestingLocation,
  );

  @override
  bool operator ==(Object other) =>
      other is ConversationAskState &&
      other.hasUnreadReply == hasUnreadReply &&
      other.permission == permission &&
      other.isRequestingLocation == isRequestingLocation;

  @override
  int get hashCode =>
      Object.hash(hasUnreadReply, permission, isRequestingLocation);
}

/// Owns the Ask landing's unread probe and foreground-permission gate.
class ConversationAskCubit extends Cubit<ConversationAskState> {
  ConversationAskCubit(
    this._repository,
    this._locationManager, {
    this.isSessionCurrent,
  }) : super(const ConversationAskState());

  final IConversationRepository _repository;
  final ILocationManager _locationManager;
  final bool Function()? isSessionCurrent;
  bool get isCurrent => !isClosed && (isSessionCurrent?.call() ?? true);

  int _unreadRequest = 0;
  int _permissionCheck = 0;
  bool _permissionAsked = false;
  Future<void>? _permissionRequest;

  /// Checks every entry, but only prompts automatically once in this lifetime.
  Future<void> entered({bool Function()? canPrompt}) async {
    if (!isCurrent) return;
    await Future.wait([refreshUnread(), _resolvePermission(canPrompt)]);
  }

  Future<void> _resolvePermission(bool Function()? canPrompt) async {
    await refreshPermission();
    if (!isCurrent || canPrompt?.call() == false) return;
    if (state.permission == LocationPermissionState.denied) {
      await requestPermission();
    }
  }

  Future<void> refreshUnread() async {
    if (!isCurrent) return;
    final request = ++_unreadRequest;
    try {
      final unread = await _repository.hasUnreadReplies();
      if (!isCurrent || request != _unreadRequest) return;
      emit(state.copyWith(hasUnreadReply: unread));
    } on AppFailure {
      // A failed probe is not evidence that an unread reply was read.
    }
  }

  /// Reads OS state on resume/return without triggering another native prompt.
  Future<void> refreshPermission() async {
    if (!isCurrent) return;
    if (_permissionRequest case final pending?) return pending;
    final check = ++_permissionCheck;
    LocationPermissionState permission;
    try {
      permission = await _locationManager.checkLocationPermission();
    } on Object {
      permission = LocationPermissionState.unableToDetermine;
    }
    if (!isCurrent || check != _permissionCheck) return;
    emit(state.copyWith(permission: permission));
  }

  Future<void> requestPermission({bool retry = false}) {
    if (!isCurrent) return Future.value();
    if (_permissionRequest case final pending?) return pending;
    if (_permissionAsked && !retry) return Future.value();
    _permissionAsked = true;
    ++_permissionCheck;
    emit(state.copyWith(isRequestingLocation: true));
    final pending = _requestPermission().whenComplete(() {
      _permissionRequest = null;
    });
    _permissionRequest = pending;
    return pending;
  }

  Future<void> _requestPermission() async {
    LocationPermissionState permission;
    try {
      permission = await _locationManager.ensureLocationPermission();
    } on Object {
      permission = LocationPermissionState.unableToDetermine;
    }
    if (!isCurrent) return;
    emit(state.copyWith(permission: permission, isRequestingLocation: false));
  }

  Future<void> openSettings() async {
    if (!isCurrent) return;
    await _locationManager.openLocationSettings();
  }
}
