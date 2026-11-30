import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Rect;

import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_scene.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_celestial_camera.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_zodiac_glyph_geometry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thermion_dart/thermion_dart.dart';

void main() {
  test('procedural zodiac glyphs remain the default source', () {
    expect(Astara3dZodiacGlyphAssetSource.source, 'procedural');
    expect(Astara3dZodiacGlyphAssetSource.useGlbExperiment, isFalse);
  });

  test('fits an imported glyph inside the inner-wall label bounds', () {
    // Aries POSITION bounds from the centered GLB's first mesh accessor.
    const localWidth = 0.20794677734375;
    const localHeight = 0.17828369140625;
    final scale = Astara3dZodiacGlyphAssetSource.fitScaleForBounds(
      localWidth: localWidth,
      localHeight: localHeight,
    );

    expect(
      localWidth * scale,
      lessThanOrEqualTo(Astara3dZodiacGlyphGeometry.interiorGlyphWidth),
    );
    expect(
      localHeight * scale,
      lessThanOrEqualTo(Astara3dZodiacGlyphGeometry.interiorGlyphHeight),
    );
  });

  test('maps experimental GLB glyphs by canonical node name', () {
    final childNames = Astara3dZodiacGlyphAssetSource.nodeNames.reversed
        .toList();

    expect(Astara3dZodiacGlyphAssetSource.childIndicesBySign(childNames), {
      for (
        var signIndex = 0;
        signIndex < Astara3dZodiacGlyphAssetSource.nodeNames.length;
        signIndex++
      )
        signIndex:
            Astara3dZodiacGlyphAssetSource.nodeNames.length - signIndex - 1,
    });
  });

  test('rejects incomplete or duplicate experimental GLB glyph nodes', () {
    expect(
      () => Astara3dZodiacGlyphAssetSource.childIndicesBySign(
        Astara3dZodiacGlyphAssetSource.nodeNames.take(11).toList(),
      ),
      throwsA(isA<StateError>()),
    );
    expect(
      () => Astara3dZodiacGlyphAssetSource.childIndicesBySign([
        ...Astara3dZodiacGlyphAssetSource.nodeNames.take(11),
        'Zodiac_Aries',
      ]),
      throwsA(isA<StateError>()),
    );
  });

  Astara3dTimelineCue cue(String id, Astara3dCueKind kind) =>
      Astara3dTimelineCue(
        id: id,
        kind: kind,
        startMilliseconds: 0,
        durationMilliseconds: 900,
        caption: id,
      );

  test(
    'Nakshatra focus handoff reveals incoming art before hiding outgoing',
    () async {
      final events = <String>[];
      final preparation = Completer<void>();
      final handoff = Astara3dSceneFocus.runNakshatraFocusHandoff(
        isCurrent: () => true,
        prepareIncoming: () async {
          events.add('prepare');
          await preparation.future;
          return true;
        },
        revealIncoming: () async {
          events.add('reveal');
        },
        hideOutgoing: () async {
          events.add('hide');
        },
      );

      expect(events, ['prepare']);
      preparation.complete();

      expect(await handoff, isTrue);
      expect(events, ['prepare', 'reveal', 'hide']);
    },
  );

  test(
    'Nakshatra handoff retires outgoing focus when the sector rim is fallback',
    () async {
      final events = <String>[];
      var sectorRimVisible = false;
      final handoff = Astara3dSceneFocus.runNakshatraFocusHandoff(
        isCurrent: () => true,
        prepareIncoming: () async {
          events.add('show-krittika-sector-rim');
          sectorRimVisible = true;
          return false;
        },
        revealIncoming: () async {
          events.add('show-krittika-constellation');
        },
        hideOutgoing: () async {
          expect(sectorRimVisible, isTrue);
          events.add('hide-aries');
        },
      );

      expect(await handoff, isTrue);
      expect(events, ['show-krittika-sector-rim', 'hide-aries']);
    },
  );

  test('Nakshatra handoff does not commit a stale prepared target', () async {
    final events = <String>[];
    final preparation = Completer<void>();
    var selectedTargetId = 'nakshatra-2';
    final handoff = Astara3dSceneFocus.runNakshatraFocusHandoff(
      isCurrent: () => selectedTargetId == 'nakshatra-2',
      prepareIncoming: () async {
        events.add('prepare-krittika');
        await preparation.future;
        return true;
      },
      revealIncoming: () async {
        events.add('reveal-krittika');
      },
      hideOutgoing: () async {
        events.add('hide-aries');
      },
    );

    selectedTargetId = 'nakshatra-4';
    preparation.complete();

    expect(await handoff, isFalse);
    expect(events, ['prepare-krittika']);
  });

  test(
    'Nakshatra handoff does not clear outgoing focus after cancellation',
    () async {
      final events = <String>[];
      final revealStarted = Completer<void>();
      final reveal = Completer<void>();
      var selectedTargetId = 'nakshatra-2';
      final handoff = Astara3dSceneFocus.runNakshatraFocusHandoff(
        isCurrent: () => selectedTargetId == 'nakshatra-2',
        prepareIncoming: () async {
          events.add('prepare-krittika');
          return true;
        },
        revealIncoming: () async {
          events.add('reveal-krittika');
          revealStarted.complete();
          await reveal.future;
        },
        hideOutgoing: () async {
          events.add('hide-aries');
        },
      );

      await revealStarted.future;
      selectedTargetId = 'sign-aries';
      reveal.complete();

      expect(await handoff, isFalse);
      expect(events, ['prepare-krittika', 'reveal-krittika']);
    },
  );

  test('Nakshatra focus reveal stages its halo, core and point glows', () {
    final beforeReveal = Astara3dSceneFocus.nakshatraFocusRevealOpacities(
      Duration.zero,
    );
    final halfwayHalo = Astara3dSceneFocus.nakshatraFocusRevealOpacities(
      const Duration(milliseconds: 80),
    );
    final halfwayCore = Astara3dSceneFocus.nakshatraFocusRevealOpacities(
      const Duration(milliseconds: 200),
    );
    final halfwayPoints = Astara3dSceneFocus.nakshatraFocusRevealOpacities(
      const Duration(milliseconds: 320),
    );
    final complete = Astara3dSceneFocus.nakshatraFocusRevealOpacities(
      const Duration(milliseconds: 420),
    );

    expect(beforeReveal.halo, 0);
    expect(beforeReveal.core, 0);
    expect(beforeReveal.pointGlows, 0);
    expect(halfwayHalo.halo, closeTo(0.5, 0.001));
    expect(halfwayHalo.core, 0);
    expect(halfwayHalo.pointGlows, 0);
    expect(halfwayCore.halo, 1);
    expect(halfwayCore.core, closeTo(0.5, 0.001));
    expect(halfwayCore.pointGlows, 0);
    expect(halfwayPoints.halo, 1);
    expect(halfwayPoints.core, 1);
    expect(halfwayPoints.pointGlows, closeTo(0.5, 0.001));
    expect(complete.halo, 1);
    expect(complete.core, 1);
    expect(complete.pointGlows, 1);
  });

  test(
    'Nakshatra focus reveal cancels when its target changes in the same index',
    () {
      expect(
        Astara3dSceneFocus.matchesNakshatraFocus(
          expectedTargetId: 'planet-sun',
          expectedIndex: 2,
          selectedTargetId: 'planet-moon',
          selectedIndex: 2,
        ),
        isFalse,
      );
      expect(
        Astara3dSceneFocus.matchesNakshatraFocus(
          expectedTargetId: 'planet-sun',
          expectedIndex: 2,
          selectedTargetId: 'planet-sun',
          selectedIndex: 2,
        ),
        isTrue,
      );
    },
  );

  test('focus geometry colors apply the reveal opacity to each layer', () {
    final core = Astara3dNakshatraGeometry.createCameraFacingFocusCore(2);
    final coreColors = core.colors;
    Astara3dNakshatraGeometry.writeCameraFacingFocusCoreOpacity(
      coreColors,
      0.5,
    );
    expect([
      for (var offset = 3; offset < coreColors.length; offset += 4)
        coreColors[offset],
    ], everyElement(closeTo(0.5, 0.001)));

    final halo =
        Astara3dNakshatraGeometry.constellationCameraFacingFocusHaloColors(
          2,
          0,
          revealOpacity: 0.5,
        );
    final points = Astara3dNakshatraGeometry.cameraFacingPointGlowColors(
      2,
      0,
      revealOpacity: 0.25,
    );
    expect([
      for (var offset = 3; offset < halo.length; offset += 4) halo[offset],
    ], everyElement(lessThanOrEqualTo(0.41)));
    expect([
      for (var offset = 3; offset < points.length; offset += 4) points[offset],
    ], everyElement(closeTo(0.25, 0.001)));
  });

  test('shows the Earth hero only during its opening cue', () {
    final openingCues = [
      cue('opening-galaxy', Astara3dCueKind.opening),
      cue('opening-solar-system', Astara3dCueKind.opening),
      cue('opening-birth-clock', Astara3dCueKind.opening),
      cue('opening-earth', Astara3dCueKind.opening),
      cue('opening-zodiac', Astara3dCueKind.opening),
    ];

    final states = openingCues.map(Astara3dSceneVisibility.forCue).toList();

    expect(states.take(3).map((state) => state.heroEarth), everyElement(false));
    expect(states[3].heroEarth, isTrue);
    expect(states[4].heroEarth, isFalse);
    expect(states[1].planets, isTrue);
    expect(states[4].zodiac, isTrue);
    expect(states.take(3).every((state) => !state.chartDetails), isTrue);
  });

  test('overview and exploration hide the intro Earth', () {
    final overview = Astara3dSceneVisibility.forCue(
      cue('overview', Astara3dCueKind.overview),
    );
    final exploration = Astara3dSceneVisibility.forCue(null);

    expect(overview.heroEarth, isFalse);
    expect(exploration.heroEarth, isFalse);
    expect(overview.planets, isTrue);
    expect(overview.zodiac, isTrue);
    expect(overview.chartDetails, isTrue);
  });

  test('overview keeps its data-bearing flat bands visible', () {
    expect(
      Astara3dSceneFocus.showFlatBandDials(
        isExploring: true,
        selectedTargetId: null,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.showFlatBandDials(
        isExploring: false,
        selectedTargetId: null,
      ),
      isTrue,
    );
    final overview = Astara3dSceneVisibility.forCue(null);
    final interiorFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
    );
    final filmFocus = Astara3dSceneVisibility.forCue(
      cue('aspect-focus', Astara3dCueKind.aspect),
    );

    expect(overview.planarGuides, isTrue);
    expect(interiorFocus.planarGuides, isFalse);
    expect(filmFocus.planarGuides, isTrue);
  });

  test('flat zodiac disc is visible in overview and hides near the center', () {
    expect(
      Astara3dSceneFocus.showFlatZodiacDisk(
        planarGuides: true,
        isExploring: true,
        selectedTargetId: null,
        cameraDistance: 12,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.showFlatZodiacDisk(
        planarGuides: true,
        isExploring: true,
        selectedTargetId: null,
        cameraDistance: 0.25,
      ),
      isFalse,
    );
    expect(
      Astara3dSceneFocus.showFlatZodiacDisk(
        planarGuides: true,
        isExploring: true,
        selectedTargetId: 'sign-aries',
        cameraDistance: 12,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.showFlatZodiacDisk(
        planarGuides: false,
        isExploring: true,
        selectedTargetId: 'planet-sun',
        cameraDistance: 12,
      ),
      isFalse,
    );
    expect(
      Astara3dSceneFocus.showFlatZodiacDisk(
        planarGuides: true,
        isExploring: false,
        selectedTargetId: null,
        cameraDistance: 12,
      ),
      isFalse,
    );
  });

  test('curved zodiac wall stays out of the planar Explore views', () {
    expect(
      Astara3dSceneFocus.showCurvedZodiacWall(
        isExploring: true,
        hasInteriorFocus: false,
        cameraDistance: 12,
      ),
      isFalse,
    );
    expect(
      Astara3dSceneFocus.showCurvedZodiacWall(
        isExploring: true,
        hasInteriorFocus: true,
        cameraDistance: 12,
      ),
      isFalse,
    );
    expect(
      Astara3dSceneFocus.showCurvedZodiacWall(
        isExploring: true,
        hasInteriorFocus: false,
        cameraDistance: 0.25,
      ),
      isFalse,
    );
    expect(
      Astara3dSceneFocus.showCurvedZodiacWall(
        isExploring: false,
        hasInteriorFocus: false,
        cameraDistance: 12,
      ),
      isTrue,
    );
  });

  test('curved zodiac wall opacity preserves its reveal when visible', () {
    expect(
      Astara3dSceneFocus.zodiacSectorMaterialOpacity(
        baseOpacity: 0.08,
        reveal: 0.5,
        curvedWallVisible: false,
      ),
      0,
    );
    expect(
      Astara3dSceneFocus.zodiacSectorMaterialOpacity(
        baseOpacity: 0.08,
        reveal: 0.5,
        curvedWallVisible: true,
      ),
      closeTo(0.04, 0.0001),
    );
  });

  test('geometric Nakshatra tap ids are canonical and bounded', () {
    const registeredTargetIds = {'planet-sun', 'sign-aries'};

    expect(
      Astara3dSceneFocus.acceptsTapTarget(
        'planet-sun',
        registeredTargetIds: registeredTargetIds,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.acceptsTapTarget(
        'nakshatra-0',
        registeredTargetIds: registeredTargetIds,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.acceptsTapTarget(
        'nakshatra-26',
        registeredTargetIds: registeredTargetIds,
      ),
      isTrue,
    );
    for (final targetId in [
      'nakshatra-27',
      'nakshatra--1',
      'nakshatra-01',
      'nakshatra-any',
      'planet-any',
    ]) {
      expect(
        Astara3dSceneFocus.acceptsTapTarget(
          targetId,
          registeredTargetIds: registeredTargetIds,
        ),
        isFalse,
        reason: '$targetId is not a registered scene target',
      );
    }
    expect(
      Astara3dSceneFocus.acceptsTapTarget(
        null,
        registeredTargetIds: registeredTargetIds,
      ),
      isFalse,
    );
  });

  test('overview shows the Nakshatra map and its data-bearing dial', () {
    final flatBandDialsVisible = Astara3dSceneFocus.showFlatBandDials(
      isExploring: true,
      selectedTargetId: null,
    );

    expect(flatBandDialsVisible, isTrue);
    expect(
      Astara3dSceneFocus.showsGlobalNakshatraMap(
        zodiacVisible: true,
        selectedNakshatraIndex: null,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.showsGlobalNakshatraMap(
        zodiacVisible: false,
        selectedNakshatraIndex: null,
      ),
      isFalse,
    );
  });

  test('the same spatial constellation map stays visible during focus', () {
    expect(
      Astara3dSceneFocus.showsGlobalNakshatraMap(
        zodiacVisible: true,
        selectedNakshatraIndex: null,
        signFocusIndex: 0,
        planarVedicMap: true,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.showsGlobalNakshatraMap(
        zodiacVisible: true,
        selectedNakshatraIndex: 2,
        planarVedicMap: true,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.showsGlobalNakshatraMap(
        zodiacVisible: false,
        selectedNakshatraIndex: null,
        planarVedicMap: true,
      ),
      isFalse,
    );
  });

  test('natal orbit guides hide when the camera reaches the chart center', () {
    expect(
      Astara3dSceneFocus.showNatalOrbits(
        planarGuides: true,
        cameraDistance: 0.25,
      ),
      isFalse,
    );
    expect(
      Astara3dSceneFocus.showNatalOrbits(
        planarGuides: true,
        cameraDistance: 15,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.showNatalOrbits(
        planarGuides: false,
        cameraDistance: 15,
      ),
      isFalse,
    );
  });

  test('sign bounds follow the curved zodiac band from 0 to 15 degrees', () {
    final points = Astara3dSceneFocus.zodiacBandOutline(0);
    expect(points.length, greaterThanOrEqualTo(4));
    final elevations = points.map(
      (point) =>
          math.atan2(
            point.y,
            math.sqrt(point.x * point.x + point.z * point.z),
          ) *
          180 /
          math.pi,
    );
    expect(elevations.reduce(math.min), closeTo(0, 0.001));
    expect(elevations.reduce(math.max), closeTo(15, 0.001));
  });

  test(
    'planet framing looks between its longitude and its own sign center',
    () {
      expect(
        Astara3dSceneFocus.planetSignLookLongitude(25),
        closeTo(20, 0.001),
      );
      expect(
        Astara3dSceneFocus.planetSignLookLongitude(359),
        closeTo(352, 0.001),
      );
      expect(Astara3dSceneFocus.planetSignLookLongitude(1), closeTo(8, 0.001));
    },
  );

  test('sign-focus Nakshatra diagrams stay above the zodiac band', () {
    const band = Rect.fromLTRB(0, 300, 400, 500);
    expect(
      Astara3dSceneFocus.diagramFitsAboveZodiac(
        diagramBounds: const Rect.fromLTRB(20, 240, 380, 285),
        zodiacBounds: band,
        gap: 8,
      ),
      isTrue,
    );
    expect(
      Astara3dSceneFocus.diagramFitsAboveZodiac(
        diagramBounds: const Rect.fromLTRB(20, 510, 380, 550),
        zodiacBounds: band,
        gap: 8,
      ),
      isFalse,
    );
  });

  test('sign focus keeps only its own inner-wall zodiac glyph', () {
    final overview = Astara3dSceneVisibility.forCue(null);
    final signFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
      signFocusIndex: 0,
    );
    final planetFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
    );
    final nakshatraFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
      hasNakshatraFocus: true,
    );

    expect(overview.interiorZodiacGlyphs, isTrue);
    expect(signFocus.interiorZodiacGlyphs, isTrue);
    expect(signFocus.interiorZodiacGlyphSignIndex, 0);
    expect(planetFocus.interiorZodiacGlyphs, isTrue);
    expect(planetFocus.interiorZodiacGlyphSignIndex, isNull);
    expect(nakshatraFocus.interiorZodiacGlyphs, isFalse);
    expect(nakshatraFocus.interiorZodiacGlyphSignIndex, isNull);
    expect(nakshatraFocus.zodiac, isTrue);
    expect(nakshatraFocus.nodeAccretionRings, isTrue);
  });

  test('sign focus retains soft planet glows with the planet bodies', () {
    final overview = Astara3dSceneVisibility.forCue(null);
    final signFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
      signFocusIndex: 0,
    );
    final planetFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
    );

    expect(overview.transitPlanetGlows, isTrue);
    expect(signFocus.transitPlanetGlows, isTrue);
    expect(overview.chartPlanetGlows, isTrue);
    expect(signFocus.chartPlanetGlows, isTrue);
    expect(signFocus.planets, isTrue);
    expect(overview.transitPlanetIndicators, isTrue);
    expect(signFocus.transitPlanetIndicators, isFalse);
    expect(overview.saturnModelRings, isTrue);
    expect(signFocus.saturnModelRings, isFalse);
    expect(overview.nodeAccretionRings, isTrue);
    expect(signFocus.nodeAccretionRings, isFalse);
    expect(planetFocus.transitPlanetGlows, isTrue);
    expect(planetFocus.chartPlanetGlows, isTrue);
    expect(planetFocus.transitPlanetIndicators, isTrue);
    expect(planetFocus.saturnModelRings, isTrue);
    expect(planetFocus.nodeAccretionRings, isTrue);
  });

  test('sign focus suppresses cropped constellation leader ribbons', () {
    final overview = Astara3dSceneVisibility.forCue(null);
    final signFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
      signFocusIndex: 0,
    );

    expect(overview.signFocusLeaderLinks, isTrue);
    expect(signFocus.signFocusLeaderLinks, isFalse);
    expect(signFocus.interiorZodiacGlyphSignIndex, 0);
  });

  test(
    'Western sign focus uses generic glyph visibility, not Vedic overlays',
    () {
      final westernFocus = Astara3dSceneFocus.resolveSignFocus(
        chartMode: AstrologyMode.western,
        isExploring: true,
        selectedTargetId: 'sign-aries',
      );
      final vedicFocus = Astara3dSceneFocus.resolveSignFocus(
        chartMode: AstrologyMode.vedic,
        isExploring: true,
        selectedTargetId: 'sign-aries',
      );
      final westernVisibility = Astara3dSceneVisibility.forCue(
        null,
        hasInteriorFocus: westernFocus.signFocusIndex != null,
        signFocusIndex: westernFocus.signFocusIndex,
      );
      final vedicVisibility = Astara3dSceneVisibility.forCue(
        null,
        hasInteriorFocus: vedicFocus.signFocusIndex != null,
        signFocusIndex: vedicFocus.signFocusIndex,
      );

      expect(westernFocus.signFocusIndex, 0);
      expect(westernFocus.vedicSignIndex, isNull);
      expect(vedicFocus.signFocusIndex, 0);
      expect(vedicFocus.vedicSignIndex, 0);
      expect(
        Astara3dSceneFocus.showsGlobalNakshatraMap(
          zodiacVisible: true,
          selectedNakshatraIndex: null,
          signFocusIndex: westernFocus.signFocusIndex,
        ),
        isFalse,
      );
      expect(westernVisibility.interiorZodiacGlyphSignIndex, 0);
      expect(westernVisibility.chartPlanetGlows, isTrue);
      expect(westernVisibility.signFocusLeaderLinks, isFalse);
      expect(westernVisibility.planets, isTrue);
      expect(westernVisibility.transitPlanetIndicators, isFalse);
      expect(vedicVisibility.transitPlanetIndicators, isFalse);
      expect(westernVisibility.nodeAccretionRings, isFalse);
      expect(vedicVisibility.nodeAccretionRings, isFalse);
      expect(vedicVisibility.planets, isTrue);
      expect(westernVisibility.saturnModelRings, isFalse);
      expect(vedicVisibility.saturnModelRings, isFalse);
    },
  );

  test('transit orbit accent is hidden for focused views', () {
    final overview = Astara3dSceneVisibility.forCue(null);
    final signFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
      signFocusIndex: 0,
    );
    final nakshatraFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
      hasNakshatraFocus: true,
    );
    final planetFocus = Astara3dSceneVisibility.forCue(
      null,
      hasInteriorFocus: true,
      isPlanetFocus: true,
    );

    expect(overview.transitOrbit, isTrue);
    expect(signFocus.transitOrbit, isFalse);
    expect(nakshatraFocus.transitOrbit, isFalse);
    expect(planetFocus.transitOrbit, isFalse);
  });

  test(
    'interior views keep the zodiac fainter than the transparent overview',
    () {
      final overview = Astara3dSceneFocus.zodiacSectorOpacity(
        sectorIndex: 2,
        focusedSectorIndex: null,
        isPlanetFocus: false,
      );
      expect(overview, lessThan(0.3));
      expect(
        Astara3dSceneFocus.zodiacSectorOpacity(
          sectorIndex: 2,
          focusedSectorIndex: null,
          isPlanetFocus: false,
          isInteriorFocus: true,
        ),
        lessThan(overview),
      );
      expect(
        Astara3dSceneFocus.zodiacSectorOpacity(
          sectorIndex: 2,
          focusedSectorIndex: 2,
          isPlanetFocus: true,
        ),
        lessThan(overview),
      );
      expect(
        Astara3dSceneFocus.zodiacSectorOpacity(
          sectorIndex: 2,
          focusedSectorIndex: 2,
          isPlanetFocus: false,
        ),
        lessThan(overview),
      );
      expect(
        Astara3dSceneFocus.zodiacSectorOpacity(
          sectorIndex: 3,
          focusedSectorIndex: 2,
          isPlanetFocus: true,
        ),
        lessThan(overview),
      );
    },
  );

  test(
    'Nakshatra selection uses a thin inner-edge trim on one exact sector',
    () {
      const index = 2;
      const sectorCount = 27;
      final geometry = Astara3dSceneFocus.nakshatraSelectionRimGeometry(index);
      const innerRadius =
          Astara3dCelestialCamera.nakshatraInnerRadius +
          Astara3dSceneFocus.nakshatraSelectionRimInnerInset;
      const outerRadius =
          innerRadius + Astara3dSceneFocus.nakshatraSelectionRimWidth;
      const boundaryRibOuterRadius =
          Astara3dCelestialCamera.nakshatraOuterRadius -
          Astara3dSceneFocus.nakshatraSelectionRimInnerInset;
      final angles = <double>{};
      final arcRadii = <double>[];
      var maxRadius = 0.0;
      var minY = double.infinity;
      var maxY = -double.infinity;

      const sectorSpan = math.pi * 2 / sectorCount;
      const startAngle = index * sectorSpan;
      const endAngle = (index + 1) * sectorSpan;
      const ribHalfAngle =
          Astara3dSceneFocus.nakshatraSelectionRimWidth /
          (innerRadius + boundaryRibOuterRadius);

      for (var vertex = 0; vertex < geometry.vertices.length; vertex += 3) {
        final x = geometry.vertices[vertex];
        final y = geometry.vertices[vertex + 1];
        final z = geometry.vertices[vertex + 2];
        final radius = math.sqrt(x * x + z * z);
        maxRadius = math.max(maxRadius, radius);
        minY = math.min(minY, y);
        maxY = math.max(maxY, y);
        var angle = math.atan2(x, -z);
        if (angle < 0) angle += math.pi * 2;
        angles.add(angle);

        var sectorProgress = angle - startAngle;
        if (sectorProgress < 0) sectorProgress += math.pi * 2;
        if (sectorProgress > ribHalfAngle &&
            sectorProgress < sectorSpan - ribHalfAngle) {
          arcRadii.add(radius);
        }
      }

      expect(arcRadii, isNotEmpty);
      var minArcRadius = double.infinity;
      var maxArcRadius = 0.0;
      for (final radius in arcRadii) {
        minArcRadius = math.min(minArcRadius, radius);
        maxArcRadius = math.max(maxArcRadius, radius);
      }
      expect(minArcRadius, closeTo(innerRadius, 0.001));
      expect(maxArcRadius, closeTo(outerRadius, 0.001));
      expect(maxArcRadius - minArcRadius, closeTo(0.02, 0.001));
      expect(maxRadius, closeTo(boundaryRibOuterRadius, 0.001));
      expect(maxRadius, greaterThan(maxArcRadius));
      expect(maxY - minY, lessThan(0.001));
      expect(
        angles.any((angle) => _angleDistance(angle, startAngle) < 0.001),
        isTrue,
      );
      expect(
        angles.any((angle) => _angleDistance(angle, endAngle) < 0.001),
        isTrue,
      );
    },
  );

  test('Nakshatra rim tint is visible but restrained', () {
    expect(
      Astara3dSceneFocus.nakshatraSelectionRimHeightOffset,
      closeTo(0.012, 0.001),
    );
    expect(Astara3dSceneFocus.nakshatraSelectionOpacity, closeTo(0.78, 0.001));
  });

  test('unpositioned cue targets resolve to overview, not a stale focus', () {
    final position = Astara3dSceneFocus.positionForTarget(
      'planet-${AstrologyPlanet.venus.wireValue.toLowerCase()}',
      const {},
    );

    expect(position.x, 0);
    expect(position.y, 0);
    expect(position.z, 0);
  });

  test('celestial band picking resolves interior and exterior surfaces', () {
    final interiorHit = Astara3dSceneFocus.celestialBandHit(
      origin: Vector3(0, 1, 0),
      direction: Vector3(0, 0, -1),
      innerRadius: 4,
      outerRadius: 5.2,
      centerHeight: 1,
      thickness: 0.2,
      sectorCount: 12,
    );
    final exteriorHit = Astara3dSceneFocus.celestialBandHit(
      origin: Vector3(0, 1, -8),
      direction: Vector3(0, 0, 1),
      innerRadius: 4,
      outerRadius: 5.2,
      centerHeight: 1,
      thickness: 0.2,
      sectorCount: 12,
    );

    expect(interiorHit?.index, 0);
    expect(interiorHit?.distance, closeTo(4, 0.001));
    expect(exteriorHit?.index, 0);
    expect(exteriorHit?.distance, closeTo(2.8, 0.001));
  });

  test('celestial band picking ignores rays above the solid volume', () {
    final hit = Astara3dSceneFocus.celestialBandHit(
      origin: Vector3(0, 2, 0),
      direction: Vector3(0, 0, -1),
      innerRadius: 4,
      outerRadius: 5.2,
      centerHeight: 1,
      thickness: 0.2,
      sectorCount: 12,
    );

    expect(hit, isNull);
  });

  test(
    'nakshatra focus mesh stays on the map plane with its tangent aligned',
    () {
      final transform = Astara3dSceneFocus.nakshatraFocusTransform(
        center: Vector3(7.3, 1.2, 0),
        longitudeDegrees: 90,
        scale: 0.8,
      );

      expect(transform.getTranslation().x, closeTo(7.3, 0.001));
      expect(transform.getTranslation().y, closeTo(1.2, 0.001));
      expect(transform.getTranslation().z, closeTo(0, 0.001));
      expect(transform[0], closeTo(0, 0.001));
      expect(transform[2], closeTo(0.8, 0.001));
      final center = transform.transform3(Vector3.zero());
      final normal = transform.transform3(Vector3(0, 0, 1)) - center;
      expect(normal.y, closeTo(0.8, 0.001));
      expect(normal.x, closeTo(0, 0.001));
      expect(normal.z, closeTo(0, 0.001));
    },
  );

  test('transit planet stays on the foreground camera sightline', () {
    const planetRadius = 3.64;
    const planetHeight = 0.2;
    const eyeRadius = 0.25;
    final focusRadius = Astara3dCelestialCamera.nakshatraOuterRadius + 0.6;
    final pose = Astara3dSceneFocus.planetForegroundCameraPose(
      longitudeDegrees: 0,
      planetRadius: planetRadius,
      planetHeight: planetHeight,
    );
    final planetFraction =
        (planetRadius - eyeRadius) / (focusRadius - eyeRadius);
    final planetRayHeight =
        pose.position.y + (pose.focus.y - pose.position.y) * planetFraction;

    expect(planetRayHeight, closeTo(planetHeight, 0.001));
    expect(
      pose.focus.y,
      greaterThan(Astara3dCelestialCamera.constellationBackgroundHeight + 0.2),
    );
  });
}

double _angleDistance(double left, double right) {
  final difference = (left - right).abs();
  return math.min(difference, math.pi * 2 - difference);
}
