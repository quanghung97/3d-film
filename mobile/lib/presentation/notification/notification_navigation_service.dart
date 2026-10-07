import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';

import 'notification_route_mapper.dart';

/// Resolves notification destinations that depend on server-side state.
///
/// A push contains only a Synastry turn identifier. The identifier is not
/// enough to choose between the sealed envelope and the full reading, so this
/// service reads the turn status before navigating. It also owns a short-lived
/// in-flight guard: one notification event must create at most one route while
/// its destination is being resolved.
@lazySingleton
class NotificationNavigationService {
  NotificationNavigationService(this._synastryRepository);

  final ISynastryRepository _synastryRepository;
  final Set<String> _activeKeys = <String>{};

  /// Follows an in-app notification after its detail sheet is closed.
  Future<void> followNotification(
    BuildContext context,
    NotificationEntity notification,
  ) => _follow(
    context,
    type: notification.type,
    data: notification.data,
    key:
        _turnKey(notification.type, notification.data) ??
        'notification:${notification.id}',
    fallbackLocation: NotificationRouteMapper.locationFor(notification),
  );

  /// Follows a tapped FCM payload after the app navigator is mounted.
  Future<void> followPushData(BuildContext context, Map<String, dynamic> data) {
    final rawType = data[NotificationRouteMapper.typeKey];
    final type = NotificationType.fromWireValue(
      rawType is String ? rawType : null,
    );
    return _follow(
      context,
      type: type,
      data: data,
      key: _turnKey(type, data) ?? _pushKey(data, type),
      fallbackLocation: NotificationRouteMapper.locationForPushData(data),
    );
  }

  Future<void> _follow(
    BuildContext context, {
    required NotificationType type,
    required Map<String, dynamic>? data,
    required String key,
    required String? fallbackLocation,
  }) async {
    if (!_activeKeys.add(key)) return;

    try {
      if (type == NotificationType.synastryAnswered) {
        final turnId = NotificationRouteMapper.synastryTurnIdFor(data);
        if (turnId == null) return;

        final turn = await _getTurn(turnId);
        if (!context.mounted) return;
        if (turn == null) {
          await _push(context, fallbackLocation);
          return;
        }

        switch (turn.status) {
          case SynastryTurnStatus.answeredSealed:
            await _push(
              context,
              Routes.synastryResultPath(turn.id),
              extra: SynastrySealedEnvelopeArgs(
                relationshipIntent: turn.relationshipIntent,
              ),
            );
          case SynastryTurnStatus.answeredOpened:
            final opened = await _openTurn(turn.id);
            if (!context.mounted) return;
            if (opened == null) {
              await _push(context, fallbackLocation);
            } else if (opened.status == SynastryTurnStatus.answeredSealed) {
              await _push(
                context,
                Routes.synastryResultPath(opened.id),
                extra: SynastrySealedEnvelopeArgs(
                  relationshipIntent: opened.relationshipIntent,
                ),
              );
            } else if (opened.status == SynastryTurnStatus.answeredOpened ||
                opened.status == SynastryTurnStatus.answeredLocked) {
              await _push(
                context,
                Routes.synastryReading,
                extra: SynastryReadingArgs(turn: opened),
              );
            } else {
              await _push(context, fallbackLocation);
            }
          case SynastryTurnStatus.answeredLocked:
            await _push(
              context,
              Routes.synastryReading,
              extra: SynastryReadingArgs(turn: turn),
            );
          case SynastryTurnStatus.pending:
          case SynastryTurnStatus.failed:
            await _push(context, fallbackLocation);
        }
        return;
      }

      await _push(context, fallbackLocation);
    } finally {
      _activeKeys.remove(key);
    }
  }

  Future<SynastryTurn?> _getTurn(String turnId) async {
    try {
      return await _synastryRepository.getTurn(turnId);
    } on Exception catch (error, stackTrace) {
      appTalker.error(
        'Failed to resolve Synastry notification destination',
        error,
        stackTrace,
      );
      return null;
    }
  }

  Future<SynastryTurn?> _openTurn(String turnId) async {
    try {
      return await _synastryRepository.openTurn(turnId);
    } on Exception catch (error, stackTrace) {
      appTalker.error(
        'Failed to load opened Synastry reading',
        error,
        stackTrace,
      );
      return null;
    }
  }

  Future<void> _push(
    BuildContext context,
    String? location, {
    Object? extra,
  }) async {
    if (location == null || !context.mounted) return;

    final router = GoRouter.of(context);
    if (_isCurrentTarget(router, location, extra)) return;
    // Not awaited: the push future completes only when that route is popped,
    // and the envelope never is — opening it replaces it with the reading,
    // which drops the future unresolved and would hold the turn's guard (and
    // so block every later tap on its notice) for the rest of the session.
    unawaited(router.push(location, extra: extra));
  }

  bool _isCurrentTarget(GoRouter router, String location, Object? extra) {
    if (router.state.uri.toString() != location) return false;
    if (location != Routes.synastryReading) return true;

    final currentExtra = router.state.extra;
    return currentExtra is SynastryReadingArgs &&
        extra is SynastryReadingArgs &&
        currentExtra.turn.id == extra.turn.id;
  }

  String? _turnKey(NotificationType type, Map<String, dynamic>? data) {
    if (type != NotificationType.synastryAnswered &&
        type != NotificationType.synastryFailed) {
      return null;
    }
    final turnId = NotificationRouteMapper.synastryTurnIdFor(data);
    return turnId == null ? null : 'synastry:$turnId';
  }

  String _pushKey(Map<String, dynamic> data, NotificationType type) {
    final notificationId = data['notificationId'];
    if (notificationId is String && notificationId.isNotEmpty) {
      return 'notification:$notificationId';
    }

    final turnId = NotificationRouteMapper.synastryTurnIdFor(data);
    if (turnId != null) return 'push:${type.wireValue}:$turnId';
    return 'push:${type.wireValue ?? type.name}';
  }
}
