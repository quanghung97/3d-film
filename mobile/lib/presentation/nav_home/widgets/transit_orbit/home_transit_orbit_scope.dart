import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_detail/transit_detail_rahu_art.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_layout.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

/// Owns where the Home transit orbit is turned to, for every widget that
/// follows it — the orbit itself and the backdrop behind the whole screen,
/// which live in different parts of the tree.
///
/// [position] is fractional while turning: `1.5` is halfway from the second
/// section to the third.
class HomeTransitOrbitScope extends StatefulWidget {
  const HomeTransitOrbitScope({
    required this.sections,
    required this.child,
    this.initialIndex = 0,
    this.loadRahuResources = RahuSphereResources.load,
    super.key,
  });

  final List<TransitEvent> sections;

  /// Preferred section on arrival and refresh, until the reader turns the orbit.
  final int initialIndex;
  final Widget child;

  @visibleForTesting
  final Future<RahuSphereResources> Function(ImageConfiguration)
  loadRahuResources;

  static HomeTransitOrbitScopeState of(BuildContext context) {
    final scope = context.findAncestorStateOfType<HomeTransitOrbitScopeState>();
    assert(scope != null, 'No HomeTransitOrbitScope above this context.');
    return scope!;
  }

  @override
  State<HomeTransitOrbitScope> createState() => HomeTransitOrbitScopeState();
}

class HomeTransitOrbitScopeState extends State<HomeTransitOrbitScope>
    with SingleTickerProviderStateMixin {
  /// Critically damped: settles in about half a second without bouncing
  /// past the section.
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 100,
  );

  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: widget.initialIndex.clamp(0, _lastIndex).toDouble(),
  )..addListener(_precacheNeighbours);

  /// The section a drag started from; a drag turns at most one section.
  int _dragOrigin = 0;

  /// Where the finger has turned the orbit to, before the resistance past
  /// either end is applied.
  double _dragTurn = 0;
  int? _precachedAround;
  bool _hasManualFocus = false;
  Future<void>? _rahuPreparation;
  RahuSphereResources? _rahuResources;
  Object? _rahuPreparationError;
  StackTrace? _rahuPreparationStack;

  RahuSphereResources? get rahuResources => _rahuResources;

  /// Prewarming records errors; an explicit tap surfaces them and can retry.
  Future<void> _prepareRahu() => _rahuPreparation ??= () async {
    try {
      final resources = await widget.loadRahuResources(
        createLocalImageConfiguration(context),
      );
      if (!mounted) {
        resources.dispose();
        return;
      }
      _rahuResources = resources;
      _rahuPreparationError = null;
      _rahuPreparationStack = null;
    } catch (error, stack) {
      _rahuPreparationError = error;
      _rahuPreparationStack = stack;
    }
  }();

  Future<void> ensureRahuReady() async {
    if (_rahuPreparationError != null) {
      _rahuPreparation = null;
      _rahuPreparationError = null;
      _rahuPreparationStack = null;
    }
    await _prepareRahu();
    final error = _rahuPreparationError;
    if (error != null) {
      Error.throwWithStackTrace(error, _rahuPreparationStack!);
    }
  }

  /// Fractional section index the orbit is turned to.
  Animation<double> get position => _position;

  List<TransitEvent> get sections => widget.sections;

  int get focusedIndex => _position.value.round().clamp(0, _lastIndex);

  int get _lastIndex => math.max(0, widget.sections.length - 1);

  /// Whether a drag may turn the orbit toward later sections ([forward]) or
  /// earlier ones; at either end the drag belongs to the page instead.
  bool canTurn({required bool forward}) =>
      forward ? focusedIndex < _lastIndex : focusedIndex > 0;

  /// Turns the orbit until [index] is in focus.
  void focus(int index) {
    _hasManualFocus = true;
    _settle(index.clamp(0, _lastIndex), velocity: 0);
  }

  void dragStarted() {
    _hasManualFocus = true;
    _position.stop();
    _dragOrigin = focusedIndex;
    _dragTurn = _position.value;
  }

  /// Turns by [sections] under the finger; only the part past either end
  /// is damped, so the orbit resists rather than stops.
  void dragUpdated(double sections) {
    _dragTurn += sections;
    final inRange = _dragTurn.clamp(0.0, _lastIndex.toDouble());
    _position.value = inRange + (_dragTurn - inRange) * 0.3;
  }

  /// Settles on the nearest section, or the next one along on a flick, with
  /// the release [velocity] in sections per second.
  void dragEnded(double velocity) {
    final target = velocity.abs() > TransitOrbitLayout.flickVelocity
        ? _dragOrigin + velocity.sign.toInt()
        : _position.value.round();
    _settle(
      target.clamp(_dragOrigin - 1, _dragOrigin + 1).clamp(0, _lastIndex),
      velocity: velocity,
    );
  }

  void _settle(int index, {required double velocity}) {
    _position.animateWith(
      SpringSimulation(
        _spring,
        _position.value,
        index.toDouble(),
        velocity,
        snapToEnd: true,
      ),
    );
  }

  /// Decodes the neighbouring planets ahead of time so one never pops in
  /// half-way through a turn.
  void _precacheNeighbours() {
    if (!mounted) return;
    final index = focusedIndex;
    if (_rahuPreparation == null &&
        widget.sections.indexed.any(
          (entry) =>
              (entry.$1 - _position.value).abs() <
                  TransitOrbitLayout.visibleExtent &&
              entry.$2.planet == AstrologyPlanet.rahu,
        )) {
      unawaited(_prepareRahu());
    }
    if (_precachedAround == index) return;
    _precachedAround = index;
    for (final neighbour in [index - 1, index + 1]) {
      if (neighbour < 0 || neighbour > _lastIndex) continue;
      final art = widget.sections[neighbour].planet.orbitArt;
      if (art != null) precacheImage(art.image.provider(), context);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precachedAround = null;
    _precacheNeighbours();
  }

  /// Keeps the reader on the section they were looking at when the sections
  /// change underneath — a refreshed list — by turning with it to wherever
  /// it now sits. If it is gone, the orbit stays where it was, within the
  /// new list.
  @override
  void didUpdateWidget(HomeTransitOrbitScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    _precachedAround = null;
    _precacheNeighbours();
    if (!_hasManualFocus && widget.sections.isNotEmpty) {
      _position.value = widget.initialIndex.clamp(0, _lastIndex).toDouble();
      return;
    }
    final previous = oldWidget.sections;
    if (previous.isNotEmpty) {
      final focused = _position.value.round().clamp(0, previous.length - 1);
      final now = widget.sections.indexWhere(
        (section) => section.id == previous[focused].id,
      );
      if (now >= 0 && now != focused) {
        // Shifted as a whole, so a drag in progress carries on; a settling
        // turn, stopped by the jump, settles again from its new place.
        final settling = _position.isAnimating;
        final shift = (now - focused).toDouble();
        _dragOrigin += now - focused;
        _dragTurn += shift;
        _position.value += shift;
        if (settling) {
          _settle(_position.value.round().clamp(0, _lastIndex), velocity: 0);
        }
        return;
      }
    }
    if (_position.value > _lastIndex) {
      _position.value = _lastIndex.toDouble();
    }
  }

  @override
  void dispose() {
    _position.dispose();
    _rahuResources?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
