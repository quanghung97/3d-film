import 'package:flutter/material.dart';

/// Shared elements that fly between a section on the Home orbit and its
/// detail screen: the planet, date chip, timing badge/countdown, headline and
/// reading.
abstract final class TransitOrbitHero {
  static Object planet(String sectionId) => ('transitOrbit.planet', sectionId);

  static Object date(String sectionId) => ('transitOrbit.date', sectionId);

  static Object countdown(String sectionId) =>
      ('transitOrbit.countdown', sectionId);

  static Object title(String sectionId) => ('transitOrbit.title', sectionId);

  static Object description(String sectionId) =>
      ('transitOrbit.description', sectionId);

  /// Morphs shared content that is styled or wrapped differently at each end:
  /// each end is scaled into the flying rect and cross-faded, so text and
  /// decoration move together without reflowing mid-flight.
  static Widget morphShuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    // `animation` runs toward the detail on a push and back on a pop, so
    // the destination end shows in step with it either way.
    final toOpacity = direction == HeroFlightDirection.push
        ? animation
        : ReverseAnimation(animation);

    Widget end(BuildContext heroContext) => FittedBox(
      child: SizedBox.fromSize(
        size: (heroContext.findRenderObject()! as RenderBox).size,
        child: (heroContext.widget as Hero).child,
      ),
    );

    // Transparent Material keeps flying text off the debug underline style.
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: ReverseAnimation(toOpacity),
            child: end(fromHeroContext),
          ),
          FadeTransition(opacity: toOpacity, child: end(toHeroContext)),
        ],
      ),
    );
  }
}
