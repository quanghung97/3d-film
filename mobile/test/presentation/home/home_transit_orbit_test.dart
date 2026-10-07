import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_backdrop.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';

void main() {
  final sun = _section('sun-1', AstrologyPlanet.sun, DateTime(2026, 9, 20));
  final moon = _section('moon-1', AstrologyPlanet.moon, DateTime(2026, 10));
  final mars = _section('mars-1', AstrologyPlanet.mars, DateTime(2026, 10, 12));
  final venus = _section(
    'venus-1',
    AstrologyPlanet.venus,
    DateTime(2026, 11, 27),
  );
  final sections = [sun, moon, mars, venus];

  testWidgets('applies preferred focus when an empty scope receives sections', (
    tester,
  ) async {
    await _pump(tester, sections: const []);
    await _pump(tester, sections: sections, initialIndex: 2);
    expect(find.byKey(HomeKey.transitOrbitViewDetail(mars.id)), findsOneWidget);
  });

  testWidgets('accessibility selection survives a new preferred index', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, sections: sections);
    final node = tester.getSemantics(find.byKey(HomeKey.transitOrbitSemantics));
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        viewId: tester.view.viewId,
        nodeId: node.id,
        type: SemanticsAction.increase,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitOrbitViewDetail(moon.id)), findsOneWidget);
    await _pump(tester, sections: sections, initialIndex: 3);
    expect(find.byKey(HomeKey.transitOrbitViewDetail(moon.id)), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('focuses the initial section between its neighbours', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    expect(find.byKey(HomeKey.transitOrbit), findsOneWidget);
    expect(_text(tester, HomeKey.transitOrbitSectionTitle('moon-1')), 'moon-1');
    expect(
      _text(tester, HomeKey.transitOrbitSectionDescription('moon-1')),
      'moon-1 reading',
    );
    expect(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitAsk('moon-1')), findsOne);

    // The neighbours sit on the orbit, without the focused section's links.
    expect(_text(tester, HomeKey.transitOrbitSectionTitle('sun-1')), 'sun-1');
    expect(_text(tester, HomeKey.transitOrbitSectionTitle('mars-1')), 'mars-1');
    expect(find.byKey(HomeKey.transitOrbitViewDetail('sun-1')), findsNothing);
    expect(find.byKey(HomeKey.transitOrbitViewDetail('mars-1')), findsNothing);
    expect(
      find.byKey(HomeKey.transitOrbitSectionDescription('sun-1')),
      findsNothing,
      reason: 'the previous slot is a compact date-and-title row',
    );

    // Two steps away is off the visible arc.
    expect(find.byKey(HomeKey.transitOrbitSection('venus-1')), findsNothing);

    expect(find.byKey(HomeKey.transitOrbitPlanet('moon')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitPlanet('sun')), findsNothing);
    expect(find.byKey(HomeKey.transitOrbitPlanet('mars')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('labels each section with the month and day it happens', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 3);

    expect(_text(tester, HomeKey.transitOrbitSectionMonth('venus-1')), 'Nov');
    expect(_text(tester, HomeKey.transitOrbitSectionDays('venus-1')), '27');
    expect(_text(tester, HomeKey.transitOrbitSectionMonth('mars-1')), 'Oct');
    expect(_text(tester, HomeKey.transitOrbitSectionDays('mars-1')), '12');
  });

  testWidgets('swiping up focuses the next section and brings in its planet', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('mars-1')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')), findsNothing);
    expect(find.byKey(HomeKey.transitOrbitPlanet('mars')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitPlanet('moon')), findsNothing);
    expect(
      find.byKey(HomeKey.transitOrbitSection('venus-1')),
      findsOne,
      reason: 'the section after Mars rotates into the next slot',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a quick flick moves exactly one section', (tester) async {
    await _pump(tester, sections: sections);

    await tester.fling(
      find.byKey(HomeKey.transitOrbit),
      const Offset(0, -120),
      2000,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')), findsOne);
  });

  testWidgets('swiping down returns to the previous section', (tester) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('sun-1')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitPlanet('sun')), findsOne);
  });

  testWidgets('tapping a neighbouring section focuses it', (tester) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    await tester.tap(find.byKey(HomeKey.transitOrbitSection('mars-1')));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('mars-1')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitPlanet('mars')), findsOne);
  });

  testWidgets('leaves a swipe past the last section to the page scroll', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 3);
    final before = tester.getTopLeft(find.byKey(_belowOrbitKey)).dy;

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('venus-1')), findsOne);
    expect(
      tester.getTopLeft(find.byKey(_belowOrbitKey)).dy,
      lessThan(before),
      reason: 'the page scrolls toward the content under the orbit',
    );
  });

  testWidgets('lets the page scroll back before the orbit turns again', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 3);
    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, -300));
    await tester.pumpAndSettle();

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(
      find.byKey(HomeKey.transitOrbitViewDetail('venus-1')),
      findsOne,
      reason: 'the drag returned the page to the top instead of the orbit',
    );
  });

  testWidgets('stretches past an end and springs back when no page scrolls', (
    tester,
  ) async {
    await _pump(tester, sections: sections, inScrollingPage: false);
    final month = find.byKey(HomeKey.transitOrbitSectionMonth('sun-1'));
    final rest = tester.getTopLeft(month);

    final pull = await tester.startGesture(
      tester.getCenter(find.byKey(HomeKey.transitOrbit)),
    );
    await pull.moveBy(const Offset(0, 40));
    await pull.moveBy(const Offset(0, 160));
    await tester.pump();
    expect(
      tester.getTopLeft(month),
      isNot(rest),
      reason: 'the orbit gives a little under the pull',
    );

    await pull.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(month), rest);
    expect(find.byKey(HomeKey.transitOrbitViewDetail('sun-1')), findsOne);
  });

  testWidgets('keeps the focus when swiping down from the first section', (
    tester,
  ) async {
    await _pump(tester, sections: sections);

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('sun-1')), findsOne);
  });

  testWidgets('reports the focused section from its links', (tester) async {
    final viewed = <String>[];
    final asked = <String>[];
    await _pump(
      tester,
      sections: sections,
      initialIndex: 1,
      onViewDetail: (section) => viewed.add(section.id),
      onAsk: (section) => asked.add(section.id),
    );

    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')));
    await tester.tap(find.byKey(HomeKey.transitOrbitAsk('moon-1')));
    await tester.pump();

    expect(viewed, ['moon-1']);
    expect(asked, ['moon-1']);
  });

  testWidgets('localizes the links and the month', (tester) async {
    await _pump(
      tester,
      sections: sections,
      initialIndex: 1,
      locale: const Locale('vi'),
    );

    expect(
      _text(tester, HomeKey.transitOrbitViewDetail('moon-1')),
      'Xem chi tiết',
    );
    expect(
      _text(tester, HomeKey.transitOrbitAsk('moon-1')),
      'Hỏi về vận trình này',
    );
    expect(
      _text(tester, HomeKey.transitOrbitSectionMonth('moon-1')),
      'Tháng 10',
    );
  });

  testWidgets('keeps the Moon on the untinted night sky', (tester) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    expect(find.byKey(HomeKey.transitOrbitBackdrop), findsOne);
    expect(find.byKey(HomeKey.transitOrbitBackdropTint), findsNothing);
    expect(
      _assetName(tester, HomeKey.transitOrbitPlanet('moon')),
      'assets/images/transit_orbit/planet_moon.webp',
    );
  });

  // Figma frames 2139:15959 (Sun) … 2153:19690 (Ketu): each planet's art
  // and the overlay tint its frame lays over the shared planet sky.
  const navagraha = [
    (AstrologyPlanet.sun, Color(0xFFFFCF67), 0.4),
    (AstrologyPlanet.mars, Color(0xFFE64C02), 0.4),
    (AstrologyPlanet.mercury, Color(0xFF6070B0), 0.5),
    (AstrologyPlanet.jupiter, Color(0xFF6B3715), 0.5),
    (AstrologyPlanet.venus, Color(0xFFB67222), 0.5),
    (AstrologyPlanet.saturn, Color(0xFFDDC5AD), 0.5),
    (AstrologyPlanet.rahu, Color(0xFF2C435B), 0.5),
    (AstrologyPlanet.ketu, Color(0xFF4D1A04), 0.5),
  ];
  for (final (planet, tint, opacity) in navagraha) {
    testWidgets('draws ${planet.name} with its art and backdrop tint', (
      tester,
    ) async {
      await _pump(
        tester,
        sections: [_section('only', planet, DateTime(2026, 10))],
      );

      expect(
        _assetName(tester, HomeKey.transitOrbitPlanet(planet.name)),
        'assets/images/transit_orbit/planet_${planet.name}.webp',
      );
      expect(
        tester
            .widget<ColorFiltered>(find.byKey(HomeKey.transitOrbitBackdropTint))
            .colorFilter,
        ColorFilter.mode(tint.withValues(alpha: opacity), BlendMode.overlay),
      );
    });
  }
}

/// Content below the orbit, standing in for Home's rectification and Life
/// Map sections so the page has somewhere to scroll.
const _belowOrbitKey = ValueKey<String>('test.belowOrbit');

TransitEvent _section(String id, AstrologyPlanet planet, DateTime occursAt) =>
    TransitEvent(
      id: id,
      planet: planet,
      type: TransitEventType.nakshatraChange,
      sign: ZodiacSign.aries,
      nakshatra: 'Ashwini',
      occursAt: occursAt,
      title: id,
      description: '$id reading',
    );

String? _text(WidgetTester tester, Key key) {
  final text = tester.widget<Text>(find.byKey(key));
  return text.data ?? text.textSpan?.toPlainText();
}

String _assetName(WidgetTester tester, Key key) =>
    (tester.widget<Image>(find.byKey(key)).image as AssetImage).assetName;

Future<void> _pump(
  WidgetTester tester, {
  required List<TransitEvent> sections,
  int initialIndex = 0,
  Locale locale = const Locale('en'),
  ValueChanged<TransitEvent>? onViewDetail,
  ValueChanged<TransitEvent>? onAsk,
  bool inScrollingPage = true,
}) async {
  tester.view
    ..physicalSize = const Size(390 * 3, 844 * 3)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final orbit = HomeTransitOrbit(onViewDetail: onViewDetail, onAsk: onAsk);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.vedic,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: HomeTransitOrbitScope(
            sections: sections,
            initialIndex: initialIndex,
            child: Stack(
              children: [
                const Positioned.fill(child: HomeTransitOrbitBackdrop()),
                if (inScrollingPage)
                  LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: constraints.maxHeight, child: orbit),
                          const SizedBox(key: _belowOrbitKey, height: 600),
                        ],
                      ),
                    ),
                  )
                else
                  Positioned.fill(child: orbit),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
