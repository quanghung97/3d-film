import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';
import 'package:lifelight/presentation/notification/notification_route_mapper.dart';
import 'package:lifelight/presentation/notification/widgets/notification_detail_sheet.dart';
import 'package:lifelight/presentation/notification/widgets/notification_turn_list.dart';

/// Notification-center route showing the user's in-app notices.
///
/// Figma `529:13090`.
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({this.navigationService, super.key});

  final NotificationNavigationService? navigationService;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<NotificationListBloc, NotificationListState>(
      key: NotificationKey.screen,
      listenWhen: (previous, current) =>
          previous.error != current.error &&
          current.status.isFailure &&
          current.error != null,
      listener: (context, state) {
        AppToast.show(
          message: state.error!.displayError(l10n),
          type: AppToastType.error,
        );
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Assets.images.notificationNoticeBoardBackground.image(
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            //* Ambient Glow Section: two blurred colour spots over the board.
            const Positioned.fill(child: _AmbientGlow()),
            SafeArea(
              child: Column(
                children: [
                  //* Notification Header Section: back navigation above the notice board.
                  SizedBox(
                    height: 128.h,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: 20.w, top: 16.h),
                        child: Semantics(
                          label: l10n.notificationScreenTitle,
                          child: const AppBackButton(),
                        ),
                      ),
                    ),
                  ),
                  //* Notification Letters Section: the paginated notice feed.
                  Expanded(
                    child: NotificationTurnList(
                      onOpenNotification: (id) => _open(context, id),
                      onRefresh: () => _refresh(context),
                      onLoadMore: () => context
                          .read<NotificationListBloc>()
                          .add(const NotificationListEvent.loadMoreRequested()),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<NotificationListBloc>();
    final completed = bloc.stream.firstWhere(
      (state) => !state.status.isLoading,
    );
    bloc.add(const NotificationListEvent.refreshed());
    await completed;
  }

  /// Opens one notice and marks it read. Synastry notifications go directly to
  /// their state-aware destination; other notices show the detail sheet first.
  ///
  /// Dismissing by tapping the barrier or dragging down means "I'm done
  /// reading", not "take me there", so those paths resolve the sheet with no
  /// result and navigate nowhere. Only the close button pops `true`.
  Future<void> _open(BuildContext context, String notificationId) async {
    final bloc = context.read<NotificationListBloc>();
    final notification = bloc.state.notifications
        .where((item) => item.id == notificationId)
        .firstOrNull;
    if (notification == null) return;

    bloc.add(NotificationListEvent.readRequested(notificationId));

    if (_isSynastryNotification(notification)) {
      await _followNotification(context, notification);
      return;
    }

    var isClosing = false;
    final closedDeliberately = await AppBottomSheet.show<bool>(
      context: context,
      builder: (sheetContext) => NotificationDetailSheet(
        notification: notification,
        onClose: () {
          if (isClosing) return;
          final navigator = Navigator.of(sheetContext);
          if (!navigator.canPop()) return;
          isClosing = true;
          navigator.pop(true);
        },
      ),
    );

    if (closedDeliberately != true) return;
    if (!context.mounted) return;
    await _followNotification(context, notification);
  }

  bool _isSynastryNotification(NotificationEntity notification) =>
      notification.type == NotificationType.synastryAnswered ||
      notification.type == NotificationType.synastryFailed;

  Future<void> _followNotification(
    BuildContext context,
    NotificationEntity notification,
  ) async {
    if (!context.mounted) return;
    final service = navigationService;
    if (service == null) {
      NotificationRouteMapper.follow(context, notification);
    } else {
      await service.followNotification(context, notification);
    }
  }
}

/// The two blurred colour spots layered over the notice board (`529:13093`,
/// `529:13094`). The sibling `star` nodes are empty frames in Figma — they have
/// no fill, stroke, or children, so they render nothing and are not built here.
class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ClipRect(
        child: Stack(
          children: [
            _spot(
              left: 60.w,
              top: 120.h,
              size: 180.r,
              color: const Color(0xFFF6C05C),
              opacity: 0.15,
              blur: 80.r,
            ),
            _spot(
              left: 180.w,
              top: 380.h,
              size: 220.r,
              color: const Color(0xFFEC4899),
              opacity: 0.12,
              blur: 100.r,
            ),
          ],
        ),
      ),
    );
  }

  Widget _spot({
    required double left,
    required double top,
    required double size,
    required Color color,
    required double opacity,
    required double blur,
  }) => Positioned(
    left: left,
    top: top,
    child: ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: blur / 2, sigmaY: blur / 2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: opacity),
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
}
