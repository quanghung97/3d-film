import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_ask/cubit/conversation_ask_cubit.dart';

import '../../../../support/conversation_location_test_doubles.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';

void main() {
  test('entry refreshes unread and resolves permission once', () async {
    final repository = _Repository();
    final location = FakeLocationManager();
    final cubit = ConversationAskCubit(repository, location);
    addTearDown(cubit.close);

    await cubit.entered();
    location.checkedPermission = LocationPermissionState.whileInUse;
    await cubit.entered();

    expect(repository.requests, hasLength(2));
    expect(cubit.state.hasUnreadReply, isTrue);
    expect(cubit.state.permission, LocationPermissionState.whileInUse);
    expect(location.ensurePermissionCalls, 1);
  });

  test(
    'latest unread response wins when requests finish out of order',
    () async {
      final repository = _Repository()..controlled = true;
      final cubit = ConversationAskCubit(repository, FakeLocationManager());
      addTearDown(cubit.close);

      final first = cubit.refreshUnread();
      final second = cubit.refreshUnread();
      repository.requests[1].complete(true);
      await second;
      repository.requests[0].complete(false);
      await first;

      expect(cubit.state.hasUnreadReply, isTrue);
    },
  );

  test('typed unread failure preserves the last known badge', () async {
    final repository = _Repository();
    final cubit = ConversationAskCubit(repository, FakeLocationManager());
    addTearDown(cubit.close);
    await cubit.refreshUnread();
    repository.failure = const AppFailure(AppFailureReason.network);

    await cubit.refreshUnread();

    expect(cubit.state.hasUnreadReply, isTrue);
  });

  test('close and expired session discard pending unread responses', () async {
    for (final close in [false, true]) {
      var current = true;
      final repository = _Repository()..controlled = true;
      final cubit = ConversationAskCubit(
        repository,
        FakeLocationManager(),
        isSessionCurrent: () => current,
      );
      final pending = cubit.refreshUnread();
      current = false;
      if (close) await cubit.close();
      repository.requests.single.complete(true);
      await pending;
      expect(cubit.state.hasUnreadReply, isFalse);
      if (!close) await cubit.close();
    }
  });

  test('overlapping native permission requests coalesce', () async {
    final location = FakeLocationManager()
      ..pendingPermission = Completer<LocationPermissionState>();
    final cubit = ConversationAskCubit(_Repository(), location);
    addTearDown(cubit.close);

    final first = cubit.requestPermission();
    final second = cubit.requestPermission(retry: true);
    expect(location.ensurePermissionCalls, 1);
    expect(cubit.state.isRequestingLocation, isTrue);
    location.pendingPermission!.complete(LocationPermissionState.denied);
    await Future.wait([first, second]);
    await cubit.entered();

    expect(location.ensurePermissionCalls, 1);
    expect(cubit.state.permission, LocationPermissionState.denied);
    expect(cubit.state.isRequestingLocation, isFalse);
  });

  test(
    'permission refresh after Settings checks without another prompt',
    () async {
      final location = FakeLocationManager()
        ..checkedPermission = LocationPermissionState.deniedForever;
      final cubit = ConversationAskCubit(_Repository(), location);
      addTearDown(cubit.close);
      await cubit.entered();
      await cubit.openSettings();
      location.checkedPermission = LocationPermissionState.whileInUse;

      await cubit.refreshPermission();

      expect(location.openSettingsCalls, 1);
      expect(location.ensurePermissionCalls, 0);
      expect(cubit.state.permission?.isGranted, isTrue);
    },
  );

  test(
    'inactive entry does not prompt after its permission check finishes',
    () async {
      var active = true;
      final location = _PendingCheckLocation();
      final cubit = ConversationAskCubit(_Repository(), location);
      addTearDown(cubit.close);
      final pending = cubit.entered(canPrompt: () => active);
      active = false;
      location.check.complete(LocationPermissionState.denied);
      await pending;
      expect(location.prompts, 0);
      expect(cubit.state.isRequestingLocation, isFalse);
    },
  );

  test('explicit permission retry can prompt after automatic denial', () async {
    final location = FakeLocationManager(null, LocationPermissionState.denied);
    final cubit = ConversationAskCubit(_Repository(), location);
    addTearDown(cubit.close);
    await cubit.entered();
    location.permission = LocationPermissionState.whileInUse;

    await cubit.requestPermission(retry: true);

    expect(location.ensurePermissionCalls, 2);
    expect(cubit.state.permission?.isGranted, isTrue);
  });

  test('close ignores an outstanding native permission result', () async {
    final location = FakeLocationManager()
      ..pendingPermission = Completer<LocationPermissionState>();
    final cubit = ConversationAskCubit(_Repository(), location);
    final pending = cubit.requestPermission();
    await cubit.close();
    location.pendingPermission!.complete(LocationPermissionState.whileInUse);
    await pending;
    expect(cubit.state.permission, isNull);
  });

  test(
    'expired session cannot prompt after an outstanding permission check',
    () async {
      var current = true;
      final location = _PendingCheckLocation();
      final cubit = ConversationAskCubit(
        _Repository(),
        location,
        isSessionCurrent: () => current,
      );
      addTearDown(cubit.close);
      final pending = cubit.entered();
      current = false;
      location.check.complete(LocationPermissionState.denied);
      await pending;
      expect(location.prompts, 0);
    },
  );
}

final class _Repository implements IConversationRepository {
  bool controlled = false;
  AppFailure? failure;
  final requests = <Completer<bool>>[];

  @override
  Future<bool> hasUnreadReplies() {
    final request = Completer<bool>();
    requests.add(request);
    if (failure case final error?) return Future.error(error);
    if (!controlled) request.complete(true);
    return request.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _PendingCheckLocation implements ILocationManager {
  final check = Completer<LocationPermissionState>();
  int prompts = 0;

  @override
  Future<LocationPermissionState> checkLocationPermission() => check.future;

  @override
  Future<LocationPermissionState> ensureLocationPermission() async {
    prompts++;
    return LocationPermissionState.denied;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
