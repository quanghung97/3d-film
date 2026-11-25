import 'dart:async';

import 'package:flutter/material.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:flutter/services.dart';
import 'package:astara/core/theme/app_theme_assets.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'package:astara/presentation/nav_home/widgets/transit_detail/transit_detail_backdrop.dart';
import 'package:astara/presentation/nav_home/widgets/transit_detail/transit_detail_body.dart';
import 'package:astara/presentation/nav_home/widgets/transit_detail/transit_detail_planet.dart';
import 'package:astara/presentation/nav_home/widgets/transit_detail/transit_detail_top_bar.dart';

/// One transit's full reading (Figma `2174:28058`), opened from the orbit's
/// "View detail" link.
///
/// Opens over Home with a cross-fade while its planet, date chip, timing and
/// headline fly from the orbit into place (see [TransitOrbitHero]). The reading
/// can be selected, offering to ask The Priest about the passage or to copy it.
class TransitOrbitDetailScreen extends StatelessWidget {
  const TransitOrbitDetailScreen({
    required this.event,
    this.initialTopicId,
    this.onAsk,
    this.onAskAboutSelection,
    this.clock,
    super.key,
  });

  final TransitEvent event;

  /// Topic selected in the Home preview when this detail was opened.
  final String? initialTopicId;

  /// Runs on the suggested question; null disables its action.
  final ValueChanged<String>? onAsk;

  /// Runs with the selected passage on the selection toolbar's "Ask the
  /// Priest".
  final ValueChanged<String>? onAskAboutSelection;

  /// Reads the current time for the countdown; defaults to [DateTime.now].
  final DateTime Function()? clock;

  /// A route that fades the detail in over the orbit, timed so the shared
  /// elements land as it finishes. [eventUpdates] refreshes the opened card
  /// when Home finishes revalidating its cached list.
  static Route<void> route(
    TransitEvent event, {
    Stream<TransitEvent>? eventUpdates,
    AstrologyMode? mode,
    String? initialTopicId,
    ValueChanged<String>? onAsk,
    ValueChanged<String>? onAskAboutSelection,
  }) {
    final popGesture = _TransitOrbitPopGesture();
    late final _TransitOrbitDetailRoute route;
    // ignore: join_return_with_assignment
    route = _TransitOrbitDetailRoute(
      popGesture: popGesture,
      pageBuilder: (context, _, _) => _TransitOrbitInteractivePop(
        route: route,
        child: Theme(
          data: mode == null
              ? Theme.of(context)
              : Theme.of(context).copyWith(
                  extensions: [
                    ...Theme.of(context).extensions.values.where(
                      (extension) => extension is! AppThemeAssets,
                    ),
                    AppThemeAssets.forMode(mode),
                  ],
                ),
          child: StreamBuilder<TransitEvent>(
            stream: eventUpdates,
            initialData: event,
            builder: (context, snapshot) => TransitOrbitDetailScreen(
              event: snapshot.data ?? event,
              initialTopicId: initialTopicId,
              onAsk: onAsk,
              onAskAboutSelection: onAskAboutSelection,
            ),
          ),
        ),
      ),
    );
    return route;
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
    child: Scaffold(
      key: HomeKey.transitOrbitDetail,
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: TransitDetailBackdrop(planet: event.planet)),
          TransitDetailPlanet(event: event),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const TransitDetailTopBar(),
                Expanded(
                  child: TransitDetailBody(
                    event: event,
                    initialTopicId: initialTopicId,
                    clock: clock ?? DateTime.now,
                    onAsk: onAsk,
                    onAskAboutSelection: onAskAboutSelection,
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

class _TransitOrbitDetailRoute extends PageRouteBuilder<void> {
  _TransitOrbitDetailRoute({
    required this.popGesture,
    required super.pageBuilder,
  }) : super(
         settings: RouteSettings(
           name: AnalyticsScreen.transitDetail.screenName,
         ),
         opaque: false,
         transitionDuration: const Duration(milliseconds: 500),
         reverseTransitionDuration: const Duration(milliseconds: 400),
         transitionsBuilder: popGesture.buildTransitions,
       );

  final _TransitOrbitPopGesture popGesture;

  AnimationController? get transitionController => controller;

  @override
  void dispose() {
    popGesture.dispose();
    super.dispose();
  }
}

class _TransitOrbitPopGesture {
  final ValueNotifier<bool> _isActive = ValueNotifier(false);
  final ValueNotifier<double> _direction = ValueNotifier(0);

  void start() => _isActive.value = true;

  void updateDirection(double direction) => _direction.value = direction;

  void finish() {
    _direction.value = 0;
    _isActive.value = false;
  }

  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => AnimatedBuilder(
    animation: Listenable.merge([animation, _isActive, _direction]),
    child: child,
    builder: (context, child) {
      final progress = _isActive.value ? 1 - animation.value : 0.0;
      final opacity = _isActive.value
          ? 1.0
          : Curves.easeInOut.transform(animation.value);

      return Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(
            MediaQuery.sizeOf(context).width * progress * _direction.value,
            0,
          ),
          child: child,
        ),
      );
    },
  );

  void dispose() {
    _isActive.dispose();
    _direction.dispose();
  }
}

class _TransitOrbitInteractivePop extends StatefulWidget {
  const _TransitOrbitInteractivePop({required this.route, required this.child});

  final _TransitOrbitDetailRoute route;
  final Widget child;

  @override
  State<_TransitOrbitInteractivePop> createState() =>
      _TransitOrbitInteractivePopState();
}

class _TransitOrbitInteractivePopState
    extends State<_TransitOrbitInteractivePop> {
  static const _dismissDistance = 0.35;
  static const _dismissVelocity = 700.0;
  static const _cancelDuration = Duration(milliseconds: 250);

  bool _isDragging = false;
  double _dragDistance = 0;

  void _onDragStart(DragStartDetails details) {
    final route = widget.route;
    final navigator = route.navigator;
    if (!route.popGestureEnabled || navigator == null) return;

    _dragDistance = 0;
    _isDragging = true;
    route.popGesture.start();
    navigator.didStartUserGesture();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;

    final route = widget.route;
    final controller = route.transitionController;
    if (controller == null) return;

    _dragDistance += details.delta.dx;
    final width = MediaQuery.sizeOf(context).width;
    final progress = (_dragDistance.abs() / width).clamp(0.0, 0.99);
    route.popGesture.updateDirection(_dragDistance.sign);
    controller.value = 1 - progress;
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;

    final velocity = details.primaryVelocity ?? 0;
    final direction = _dragDistance.sign;
    final isFlingingOut =
        velocity.abs() >= _dismissVelocity &&
        (direction == 0 || velocity.sign == direction);
    final shouldPop =
        _dragDistance.abs() >=
            MediaQuery.sizeOf(context).width * _dismissDistance ||
        isFlingingOut;

    _settleGesture(shouldPop: shouldPop);
  }

  void _onDragCancel() {
    if (!_isDragging) return;
    _isDragging = false;
    _settleGesture(shouldPop: false);
  }

  void _settleGesture({required bool shouldPop}) {
    final route = widget.route;
    final navigator = route.navigator;
    final controller = route.transitionController;
    if (navigator == null || controller == null) return;

    if (shouldPop) {
      navigator.pop();
    } else {
      controller.animateTo(
        1,
        duration: _cancelDuration,
        curve: Curves.easeOutCubic,
      );
    }

    void stopGesture(AnimationStatus status) {
      if (status != AnimationStatus.completed &&
          status != AnimationStatus.dismissed) {
        return;
      }
      controller.removeStatusListener(stopGesture);
      if (!shouldPop) route.popGesture.finish();
      navigator.didStopUserGesture();
    }

    if (controller.isAnimating) {
      controller.addStatusListener(stopGesture);
    } else {
      if (!shouldPop) route.popGesture.finish();
      navigator.didStopUserGesture();
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onHorizontalDragStart: _onDragStart,
    onHorizontalDragUpdate: _onDragUpdate,
    onHorizontalDragEnd: _onDragEnd,
    onHorizontalDragCancel: _onDragCancel,
    child: widget.child,
  );
}
