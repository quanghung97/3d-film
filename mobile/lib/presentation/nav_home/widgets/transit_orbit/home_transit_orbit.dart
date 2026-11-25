import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/display/transit_event_display.dart';
import 'package:astara/core/theme/app_theme_assets.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_drag_recognizer.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_layout.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_section_view.dart';

/// Home's transits as an orbital timeline (Figma `2174:27972`): the focused
/// transit's planet sits inside a ring, with the previous transit above it
/// and the next one below.
///
/// Swiping up or down turns the orbit — sections travel along the ring into
/// and out of focus while the planet swings away and the next one rises in.
/// Reads its sections and turn from the enclosing [HomeTransitOrbitScope].
class HomeTransitOrbit extends StatefulWidget {
  const HomeTransitOrbit({
    this.isVisible = true,
    this.onViewDetail,
    this.onViewDetailTopic,
    this.onAsk,
    this.onAskTopic,
    super.key,
  });

  /// Whether Home is the selected tab in its retained PageView.
  final bool isVisible;
  final ValueChanged<TransitEvent>? onViewDetail;
  final void Function(TransitEvent, String?)? onViewDetailTopic;
  final ValueChanged<TransitEvent>? onAsk;
  final void Function(TransitEvent, String?)? onAskTopic;

  @override
  State<HomeTransitOrbit> createState() => _HomeTransitOrbitState();
}

class _HomeTransitOrbitState extends State<HomeTransitOrbit> {
  bool _openingRahu = false;

  void _openDetail(TransitEvent event, String? topicId) {
    final topicCallback = widget.onViewDetailTopic;
    if (topicCallback != null) {
      topicCallback(event, topicId);
    } else {
      widget.onViewDetail?.call(event);
    }
  }

  Future<void> _viewDetail(TransitEvent event, String? topicId) async {
    if (widget.onViewDetail == null && widget.onViewDetailTopic == null) {
      return;
    }
    if (event.planet != AstrologyPlanet.rahu ||
        MediaQuery.disableAnimationsOf(context)) {
      _openDetail(event, topicId);
      return;
    }
    if (_openingRahu) return;
    _openingRahu = true;
    final route = ModalRoute.of(context);
    final scope = HomeTransitOrbitScope.of(context);
    try {
      await scope.ensureRahuReady();
      if (!mounted ||
          (route != null && !route.isCurrent) ||
          !scope.sections.any((section) => section.id == event.id)) {
        return;
      }
      _openDetail(event, topicId);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'Home Rahu detail',
          context: ErrorDescription('preparing the curved Rahu flight'),
        ),
      );
      if (mounted && (route == null || route.isCurrent)) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.somethingWentWrong,
              key: HomeKey.transitRahuPreparationError,
            ),
          ),
        );
      }
    } finally {
      _openingRahu = false;
    }
  }

  void _ask(TransitEvent event, String? topicId) {
    final topicCallback = widget.onAskTopic;
    if (topicCallback != null) {
      topicCallback(event, topicId);
    } else {
      widget.onAsk?.call(event);
    }
  }

  /// Scrolling within this distance of the page top still counts as the top,
  /// so a page that settled a fraction of a pixel away does not lock the
  /// orbit.
  static const _pageTopTolerance = 1.0;

  /// Whether the orbit should claim a vertical drag. Inside a scrolling
  /// page it takes only drags it can use — at the page top and toward a
  /// section that exists — and leaves the rest to scroll the page. With no
  /// page to scroll it takes them all, so a pull past either end stretches
  /// and springs back instead of doing nothing.
  static bool _claimsDrag(
    BuildContext context,
    HomeTransitOrbitScopeState scope, {
    required bool forward,
  }) {
    final page = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (page == null) return true;
    return page.pixels <= page.minScrollExtent + _pageTopTolerance &&
        scope.canTurn(forward: forward);
  }

  @override
  Widget build(BuildContext context) {
    final scope = HomeTransitOrbitScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final sectionExtent = TransitOrbitLayout.sectionExtent.r;

    return RawGestureDetector(
      key: HomeKey.transitOrbit,
      behavior: HitTestBehavior.opaque,
      gestures: {
        TransitOrbitDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<
              TransitOrbitDragGestureRecognizer
            >(
              () => TransitOrbitDragGestureRecognizer(debugOwner: this),
              (recognizer) => recognizer
                ..canDrag = (({required bool forward}) =>
                    _claimsDrag(context, scope, forward: forward))
                ..onStart = ((_) => scope.dragStarted())
                ..onUpdate = ((details) => scope.dragUpdated(
                  -(details.primaryDelta ?? 0) / sectionExtent,
                ))
                ..onEnd = ((details) => scope.dragEnded(
                  -(details.primaryVelocity ?? 0) / sectionExtent,
                )),
            ),
      },
      child: AnimatedBuilder(
        animation: scope.position,
        builder: (context, _) {
          final sections = scope.sections;
          final focused = scope.focusedIndex;
          final canTurnForward = scope.canTurn(forward: true);
          final canTurnBack = scope.canTurn(forward: false);
          final mode = context.appThemeAssets.mode;
          // Screen readers turn the orbit like a slider: swipe up or down.
          return Semantics(
            key: HomeKey.transitOrbitSemantics,
            label: l10n.homeTransitOrbitLabel,
            value: sections.isEmpty
                ? null
                : sections[focused].headline(l10n, mode),
            increasedValue: canTurnForward
                ? sections[focused + 1].headline(l10n, mode)
                : null,
            decreasedValue: canTurnBack
                ? sections[focused - 1].headline(l10n, mode)
                : null,
            onIncrease: canTurnForward ? () => scope.focus(focused + 1) : null,
            onDecrease: canTurnBack ? () => scope.focus(focused - 1) : null,
            child: _OrbitFrame(
              sections: sections,
              position: scope.position.value,
              isVisible: widget.isVisible,
              onFocus: scope.focus,
              onViewDetail:
                  widget.onViewDetail == null &&
                      widget.onViewDetailTopic == null
                  ? null
                  : _viewDetail,
              onAsk: widget.onAsk == null && widget.onAskTopic == null
                  ? null
                  : _ask,
            ),
          );
        },
      ),
    );
  }
}

/// One frame of the orbit at [position]: ring, planet, then each visible
/// section's dot and text, all placed around the orbit center.
class _OrbitFrame extends StatelessWidget {
  const _OrbitFrame({
    required this.sections,
    required this.position,
    required this.isVisible,
    required this.onFocus,
    required this.onViewDetail,
    required this.onAsk,
  });

  final List<TransitEvent> sections;
  final double position;
  final bool isVisible;
  final ValueChanged<int> onFocus;
  final void Function(TransitEvent, String?)? onViewDetail;
  final void Function(TransitEvent, String?)? onAsk;

  @override
  Widget build(BuildContext context) {
    final scale = 1.r;
    final center = TransitOrbitLayout.center * scale;
    final dotRadius = TransitOrbitLayout.dotSize.r / 2;

    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: TransitOrbitRingPainter(
            center: center,
            radius: TransitOrbitLayout.ringRadius * scale,
            strokeWidth: TransitOrbitLayout.ringStrokeWidth,
          ),
        ),
        ..._planetLayers(center, scale),
        for (final (index, section) in sections.indexed)
          if ((index - position).abs() < TransitOrbitLayout.visibleExtent) ...[
            _dot(index - position, center, scale, dotRadius),
            Positioned(
              left:
                  center.dx +
                  TransitOrbitLayout.anchorFor(index - position).dx * scale,
              top:
                  center.dy +
                  TransitOrbitLayout.anchorFor(index - position).dy * scale,
              // Keep every timing tag on the focused column's existing margin.
              right: 11.r,
              child: TransitOrbitSectionView(
                section: section,
                offset: index - position,
                isVisible: isVisible,
                onFocus: () => onFocus(index),
                onViewDetailTopic: onViewDetail,
                onAskTopic: onAsk,
              ),
            ),
          ],
      ],
    );
  }

  Widget _dot(double offset, Offset center, double scale, double radius) {
    final dot = center + TransitOrbitLayout.dotFor(offset) * scale;
    return Positioned(
      left: dot.dx - radius,
      top: dot.dy - radius,
      child: Opacity(
        opacity: TransitOrbitLayout.markerOpacity(offset),
        child: Container(
          width: radius * 2,
          height: radius * 2,
          // Unbound in Figma (`Ellipse 8`/`9`/`10`): a plain white fill.
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  /// The planet of the focused section, or — mid-turn between two
  /// planets — the outgoing one rotating out under the incoming one.
  Iterable<Widget> _planetLayers(Offset center, double scale) sync* {
    if (sections.isEmpty) return;
    final last = sections.length - 1;
    final turned = position.clamp(0.0, last.toDouble());
    final from = turned.floor();
    final to = math.min(from + 1, last);
    final progress = turned - from;
    final fromPlanet = sections[from].planet;
    final toPlanet = sections[to].planet;

    if (progress == 0 || fromPlanet == toPlanet) {
      yield _PlanetLayer(
        sectionId: sections[from].id,
        planet: fromPlanet,
        motion: TransitOrbitPlanetMotion.within(progress),
        center: center,
        scale: scale,
      );
      return;
    }
    for (final (index, offset) in [(from, from - turned), (to, to - turned)]) {
      final motion = TransitOrbitPlanetMotion.at(offset);
      if (motion.opacity <= 0) continue;
      yield _PlanetLayer(
        sectionId: sections[index].id,
        planet: sections[index].planet,
        motion: motion,
        center: center,
        scale: scale,
      );
    }
  }
}

/// A planet's artwork at its Figma bounds, turned and faded by [motion].
class _PlanetLayer extends StatelessWidget {
  const _PlanetLayer({
    required this.sectionId,
    required this.planet,
    required this.motion,
    required this.center,
    required this.scale,
  });

  /// The section the planet belongs to; its detail is where it flies.
  final String sectionId;
  final AstrologyPlanet planet;
  final TransitOrbitPlanetMotion motion;
  final Offset center;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final art = planet.orbitArt;
    if (art == null) return const SizedBox.shrink();
    final bounds = art.bounds;

    return Positioned(
      left: center.dx + bounds.left * scale,
      top: center.dy + bounds.top * scale,
      width: bounds.width * scale,
      height: bounds.height * scale,
      child: IgnorePointer(
        child: Opacity(
          opacity: motion.opacity,
          child: Transform.rotate(
            angle: motion.turns * 2 * math.pi,
            // Recorded once; turning and fading only recomposite it.
            child: Hero(
              tag: TransitOrbitHero.planet(sectionId),
              transitionOnUserGestures: true,
              child: RepaintBoundary(
                child: art.image.image(
                  key: HomeKey.transitOrbitPlanet(planet.name),
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The orbit ring: a 1px white stroke at half opacity, drawn inside its
/// radius (`Ellipse 7`, unbound in Figma). The loading skeleton draws the
/// same ring, so it stays put when the transits arrive.
class TransitOrbitRingPainter extends CustomPainter {
  const TransitOrbitRingPainter({
    required this.center,
    required this.radius,
    required this.strokeWidth,
  });

  final Offset center;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      center,
      radius - strokeWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = Colors.white.withValues(
          alpha: TransitOrbitLayout.ringOpacity,
        ),
    );
  }

  @override
  bool shouldRepaint(TransitOrbitRingPainter oldDelegate) =>
      center != oldDelegate.center ||
      radius != oldDelegate.radius ||
      strokeWidth != oldDelegate.strokeWidth;
}
