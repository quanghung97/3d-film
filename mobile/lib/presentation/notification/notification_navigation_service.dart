import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:astara/common/widgets/markdown/streaming_error.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/notification/entities/notification_action.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/conversation_list_arrival.dart';
import 'package:astara/presentation/nav_home/transit_conversation_navigation.dart';
import 'package:astara/presentation/nav_home/transit_orbit_detail_screen.dart';
import 'package:astara/presentation/notification/keys/notification_key.dart';

import 'notification_route_mapper.dart';

/// One resolver for owned push resources and the actions already in the feed.
@lazySingleton
class NotificationNavigationService {
  NotificationNavigationService(this._notificationRepository);

  final INotificationRepository _notificationRepository;
  final Set<String> _activeKeys = <String>{};
  int _sessionVersion = 0;
  String? _detailEventId;
  Future<bool> Function(String, bool Function())? _homeNavigation;

  /// Home owns its tab controllers; notification callers only send a destination.
  VoidCallback bindHomeNavigation(
    Future<bool> Function(String, bool Function()) navigate,
  ) {
    _homeNavigation = navigate;
    return () {
      if (identical(_homeNavigation, navigate)) _homeNavigation = null;
    };
  }

  /// Invalidates pending resource lookups after logout or an account switch.
  void resetSession() {
    _sessionVersion++;
    _activeKeys.clear();
    _detailEventId = null;
    _homeNavigation = null;
  }

  Future<void> followNotification(
    BuildContext context,
    NotificationEntity notification,
  ) => _resolve(
    context,
    notification.id,
    // Synastry status is projected at read time; a retained feed can be stale.
    initial: notification.type == NotificationType.synastryAnswered
        ? null
        : notification,
  );

  Future<void> followPushData(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    final id = data['notificationId'];
    // Older pushes carry only type/turnId, so resolve their destination from
    // the payload itself.
    if (id == null) {
      final location = NotificationRouteMapper.locationForPushData(data);
      await _navigate(context, location);
      return;
    }
    if (id is! String || id.trim().isEmpty) return;
    await _resolve(context, id);
  }

  Future<void> _resolve(
    BuildContext context,
    String id, {
    NotificationEntity? initial,
  }) async {
    final key = 'notification:$id';
    if (!_activeKeys.add(key)) return;
    final sessionVersion = _sessionVersion;
    var notification = initial;
    try {
      while (context.mounted && sessionVersion == _sessionVersion) {
        try {
          notification ??= await _notificationRepository.getNotification(id);
          if (!context.mounted || sessionVersion != _sessionVersion) return;
          if (notification.id != id) {
            throw const AppFailure(AppFailureReason.resourceNotFound);
          }
          await _follow(context, notification);
          return;
        } on Exception {
          if (!context.mounted || sessionVersion != _sessionVersion) return;
          if (!await _showRetry(context)) return;
          notification = null;
        }
      }
    } finally {
      if (sessionVersion == _sessionVersion) _activeKeys.remove(key);
    }
  }

  Future<void> _follow(
    BuildContext context,
    NotificationEntity notification,
  ) async {
    if (!context.mounted) return;
    final action = notification.action;
    if (notification.type == NotificationType.synastryAnswered &&
        (action == null ||
            action.type == NotificationActionType.synastryLetters)) {
      final location = NotificationRouteMapper.locationFor(notification);
      if (location == null) return;
      if (location.startsWith('${Routes.synastryReading}/open/')) {
        await context.push<void>(location);
      } else {
        await _navigate(context, location);
      }
      return;
    }
    if (action != null) {
      if (action.version != 1) return;
      switch (action.type) {
        case NotificationActionType.askPrefill:
          final question = action.question;
          if (question == null || question.trim().isEmpty) return;
          await _navigate(
            context,
            Routes.conversationDraft,
            extra: ConversationDraftArgs(question: question, mode: action.mode),
          );
          return;
        case NotificationActionType.transitDetail:
          final event = action.transitSnapshot;
          if (event == null || event.planet == AstrologyPlanet.unknown) {
            throw const AppFailure(AppFailureReason.resourceNotFound);
          }
          if (_detailEventId == event.id) return;
          _detailEventId = event.id;
          unawaited(
            Navigator.of(context)
                .push(
                  TransitOrbitDetailScreen.route(
                    event,
                    mode: action.mode,
                    onAsk: (question) => openTransitConversationDraft(
                      context,
                      event,
                      question: question,
                      mode: action.mode,
                    ),
                    onAskAboutSelection: (selection) =>
                        openTransitConversationDraft(
                          context,
                          event,
                          quote: selection,
                          mode: action.mode,
                        ),
                  ),
                )
                .whenComplete(() {
                  if (_detailEventId == event.id) _detailEventId = null;
                }),
          );
          return;
        case NotificationActionType.letters:
        case NotificationActionType.synastryLetters:
        case NotificationActionType.paywall:
        case NotificationActionType.home:
        case NotificationActionType.calendar:
        case NotificationActionType.unknown:
          break;
      }
    }
    if (!context.mounted) return;
    await _navigate(context, NotificationRouteMapper.locationFor(notification));
  }

  Future<void> _navigate(
    BuildContext context,
    String? location, {
    Object? extra,
  }) async {
    if (!context.mounted || location == null || location == Routes.home) return;
    final sessionVersion = _sessionVersion;
    final homeNavigation = _homeNavigation;
    if ((location == Routes.conversationList ||
            location == Routes.birthChart ||
            location == Routes.calendarTab ||
            location == Routes.journalTab) &&
        homeNavigation != null &&
        await homeNavigation(
          location,
          () => sessionVersion == _sessionVersion,
        )) {
      return;
    }
    if (!context.mounted || sessionVersion != _sessionVersion) return;
    final router = GoRouter.of(context);
    if (location == Routes.conversationList) {
      // Without a retained Home, open the same history that the Ask clock uses.
      router.go(Routes.conversationHistory, extra: ConversationListArrival());
      return;
    }
    if (router.state.uri.toString() == location) {
      if (location != Routes.conversationDraft ||
          router.state.extra is ConversationDraftArgs &&
              extra is ConversationDraftArgs &&
              (router.state.extra! as ConversationDraftArgs).question ==
                  extra.question &&
              (router.state.extra! as ConversationDraftArgs).mode ==
                  extra.mode) {
        return;
      }
    }
    if (router.state.uri.path == Routes.notifications &&
        (location == Routes.journalTab ||
            location == Routes.birthChart ||
            location == Routes.calendarTab ||
            Routes.isConversationDetailPath(location))) {
      // Notifications is outside the shell; push would add a second ShellRoute
      // page with the same key.
      router.go(location, extra: extra);
      return;
    }
    unawaited(router.push(location, extra: extra));
  }

  Future<bool> _showRetry(BuildContext context) async =>
      await AppBottomSheet.show<bool>(
        context: context,
        builder: (sheetContext) {
          final colors = sheetContext.appColors;
          return Theme(
            data: Theme.of(sheetContext).copyWith(
              extensions: [
                ...Theme.of(sheetContext).extensions.values,
                colors.copyWith(
                  text: colors.text.copyWith(onPrimary: colors.text.primary),
                ),
              ],
            ),
            child: Material(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: StreamingErrorWidget(
                    surface: StreamingErrorSurface.light,
                    errorKey: NotificationKey.actionError,
                    retryKey: NotificationKey.actionRetry,
                    onRetry: () => Navigator.of(sheetContext).pop(true),
                  ),
                ),
              ),
            ),
          );
        },
      ) ??
      false;
}
