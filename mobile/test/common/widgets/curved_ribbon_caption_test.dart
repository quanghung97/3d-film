import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/curved_ribbon_caption.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// One measured column of the ribbon's cream writing panel: `x` is the
/// fraction of the ribbon's width, `top`/`bottom` are the panel's opaque
/// span at that column, as fractions of the ribbon's height.
typedef _PanelSample = ({double x, double top, double bottom});

/// Ground truth panel geometry, extracted directly from each ribbon
/// asset's own pixels — not a curve fit. For every sampled column: pixels
/// are opaque, bright (max channel >=145) and low-saturation cream; gaps of
/// up to 3px (the panel's dotted engraving texture) are bridged so they
/// don't fragment the run, then the largest surviving contiguous run
/// (>=40px) is kept. Verified against raw RGBA dumps and 10x crops at
/// several columns (e.g. x=71 on the home asset has 1-2px brightness dips
/// from the dot texture at y=71 and y=95 that fragment an *unbridged* run
/// into pieces — the bug a smooth fit or an unbridged run-length shares
/// with production geometry if both are derived the same way, which is
/// exactly why this table is real per-column pixel data instead of a fit).
///
/// A fitted parabola evaluated at this table's own x values would not
/// reproduce it exactly (the true panel isn't a perfect parabola), so this
/// table can catch what a fitted band — production's or the test's own —
/// would silently agree with.
const _homePanel = <_PanelSample>[
  (x: 0.1180, top: 0.2679, bottom: 0.5670),
  (x: 0.1373, top: 0.2679, bottom: 0.5625),
  (x: 0.1567, top: 0.2679, bottom: 0.5536),
  (x: 0.1781, top: 0.2634, bottom: 0.5446),
  (x: 0.1974, top: 0.2545, bottom: 0.5357),
  (x: 0.2167, top: 0.2455, bottom: 0.5268),
  (x: 0.2382, top: 0.2321, bottom: 0.5089),
  (x: 0.2575, top: 0.2188, bottom: 0.4955),
  (x: 0.2768, top: 0.2054, bottom: 0.4821),
  (x: 0.2983, top: 0.1920, bottom: 0.4688),
  (x: 0.3176, top: 0.1786, bottom: 0.4554),
  (x: 0.3369, top: 0.1652, bottom: 0.4420),
  (x: 0.3584, top: 0.1562, bottom: 0.4330),
  (x: 0.3777, top: 0.1473, bottom: 0.4241),
  (x: 0.3970, top: 0.1429, bottom: 0.4152),
  (x: 0.4185, top: 0.1339, bottom: 0.4107),
  (x: 0.4378, top: 0.1295, bottom: 0.4062),
  (x: 0.4571, top: 0.1295, bottom: 0.4018),
  (x: 0.4785, top: 0.1250, bottom: 0.4018),
  (x: 0.4979, top: 0.1250, bottom: 0.4018),
  (x: 0.5172, top: 0.1295, bottom: 0.4018),
  (x: 0.5386, top: 0.1295, bottom: 0.4018),
  (x: 0.5579, top: 0.1339, bottom: 0.4062),
  (x: 0.5773, top: 0.1384, bottom: 0.4152),
  (x: 0.5987, top: 0.1473, bottom: 0.4196),
  (x: 0.6180, top: 0.1518, bottom: 0.4286),
  (x: 0.6373, top: 0.1607, bottom: 0.4375),
  (x: 0.6588, top: 0.1741, bottom: 0.4509),
  (x: 0.6781, top: 0.1830, bottom: 0.4598),
  (x: 0.6974, top: 0.1964, bottom: 0.4732),
  (x: 0.7189, top: 0.2143, bottom: 0.4911),
  (x: 0.7382, top: 0.2232, bottom: 0.5045),
  (x: 0.7575, top: 0.2366, bottom: 0.5179),
  (x: 0.7790, top: 0.2500, bottom: 0.5312),
  (x: 0.7983, top: 0.2589, bottom: 0.5446),
  (x: 0.8176, top: 0.2679, bottom: 0.5491),
  (x: 0.8391, top: 0.2679, bottom: 0.5580),
  (x: 0.8584, top: 0.2679, bottom: 0.5625),
];

const _notificationPanel = <_PanelSample>[
  (x: 0.1187, top: 0.2649, bottom: 0.5685),
  (x: 0.1388, top: 0.2679, bottom: 0.4821),
  (x: 0.1588, top: 0.2679, bottom: 0.5536),
  (x: 0.1788, top: 0.2649, bottom: 0.5476),
  (x: 0.1989, top: 0.2560, bottom: 0.5357),
  (x: 0.2189, top: 0.2440, bottom: 0.5268),
  (x: 0.2389, top: 0.2321, bottom: 0.5119),
  (x: 0.2589, top: 0.2202, bottom: 0.4970),
  (x: 0.2790, top: 0.2054, bottom: 0.4851),
  (x: 0.2990, top: 0.1905, bottom: 0.4673),
  (x: 0.3190, top: 0.1786, bottom: 0.4583),
  (x: 0.3391, top: 0.1667, bottom: 0.4435),
  (x: 0.3591, top: 0.1548, bottom: 0.4345),
  (x: 0.3791, top: 0.1458, bottom: 0.4256),
  (x: 0.3991, top: 0.1399, bottom: 0.4167),
  (x: 0.4192, top: 0.1369, bottom: 0.4107),
  (x: 0.4392, top: 0.1310, bottom: 0.4077),
  (x: 0.4592, top: 0.1280, bottom: 0.4018),
  (x: 0.4793, top: 0.1280, bottom: 0.4018),
  (x: 0.4993, top: 0.1280, bottom: 0.4018),
  (x: 0.5193, top: 0.1280, bottom: 0.4018),
  (x: 0.5393, top: 0.1310, bottom: 0.4048),
  (x: 0.5594, top: 0.1339, bottom: 0.4077),
  (x: 0.5794, top: 0.1369, bottom: 0.4167),
  (x: 0.5994, top: 0.1458, bottom: 0.4226),
  (x: 0.6195, top: 0.1548, bottom: 0.4315),
  (x: 0.6395, top: 0.1637, bottom: 0.4405),
  (x: 0.6595, top: 0.1726, bottom: 0.4494),
  (x: 0.6795, top: 0.1845, bottom: 0.4643),
  (x: 0.6996, top: 0.1964, bottom: 0.4762),
  (x: 0.7196, top: 0.2143, bottom: 0.4911),
  (x: 0.7396, top: 0.2262, bottom: 0.5089),
  (x: 0.7597, top: 0.2411, bottom: 0.5208),
  (x: 0.7797, top: 0.2500, bottom: 0.5327),
  (x: 0.7997, top: 0.2619, bottom: 0.5446),
  (x: 0.8197, top: 0.2679, bottom: 0.5536),
  (x: 0.8398, top: 0.2679, bottom: 0.5595),
  (x: 0.8598, top: 0.2679, bottom: 0.5655),
];

/// Linearly interpolates the measured panel band at [xFraction] from
/// [table]; the two ribbon tables are dense enough (~2% of width apart)
/// that this stays faithful to the real, non-parabolic panel outline.
({double top, double bottom}) _panelBandAt(
  List<_PanelSample> table,
  double xFraction,
) {
  for (var i = 1; i < table.length; i++) {
    final prev = table[i - 1];
    final next = table[i];
    if (xFraction <= next.x) {
      final t = (xFraction - prev.x) / (next.x - prev.x);
      return (
        top: prev.top + (next.top - prev.top) * t,
        bottom: prev.bottom + (next.bottom - prev.bottom) * t,
      );
    }
  }
  final last = table.last;
  return (top: last.top, bottom: last.bottom);
}

const _homeRibbonSize = Size(466, 224);
const _notificationRibbonSize = Size(699, 336);

const _longVietnameseCaption = 'Chuyển động hôm nay của bầu trời và vũ trụ';
const _shortVietnameseCaption = 'Tiên Điền';

/// Real production caption (home ribbon, vi locale): 19 characters incl. 4
/// stacked-diacritic clusters (ổ, ậ, ậ.. ) — the user's reported symptom
/// ("dùng tiếng Việt thì độ cong chưa ổn") uses this exact string.
const _homeVietnameseCaption = 'Tổng quan vận trình';

/// Double-stacked diacritics (circumflex/breve + tone mark together) —
/// the tallest ink Vietnamese Latin text produces in this style.
const _doubleStackedCaption = 'Ặ Ẩ Ỗ Ự Ỹ';

/// Asserts every glyph *ink box* (not the padded line box) of [placements]
/// stays inside [table]'s measured panel for a ribbon of [size].
void _expectInkInsidePanel(
  List<RibbonCaptionGlyphPlacement> placements,
  List<_PanelSample> table,
  Size size,
) {
  for (final placement in placements) {
    final xFraction = placement.center.dx / size.width;
    final halfHeightFraction = placement.size.height / 2 / size.height;
    final band = _panelBandAt(table, xFraction);

    expect(
      placement.center.dy / size.height - halfHeightFraction,
      greaterThanOrEqualTo(band.top),
      reason: "'${placement.grapheme}' ink top above the measured panel",
    );
    expect(
      placement.center.dy / size.height + halfHeightFraction,
      lessThanOrEqualTo(band.bottom),
      reason: "'${placement.grapheme}' ink bottom below the measured panel",
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const style = TextStyle(fontFamily: 'Roboto', fontSize: 16);

  final ribbons = [
    (size: _homeRibbonSize, table: _homePanel),
    (size: _notificationRibbonSize, table: _notificationPanel),
  ];

  for (final ribbon in ribbons) {
    final size = ribbon.size;
    testWidgets('keeps every glyph box of a long caption inside the measured '
        'writing panel on a ${size.width.toInt()}x${size.height.toInt()} '
        'ribbon', (tester) async {
      final placements = computeRibbonCaptionPlacements(
        caption: _longVietnameseCaption,
        style: style,
        textDirection: TextDirection.ltr,
        size: size,
      );

      expect(placements, isNotEmpty);
      for (final placement in placements) {
        final xFraction = placement.center.dx / size.width;
        final halfHeightFraction = placement.size.height / 2 / size.height;
        final glyphTopFraction =
            placement.center.dy / size.height - halfHeightFraction;
        final glyphBottomFraction =
            placement.center.dy / size.height + halfHeightFraction;

        expect(
          xFraction,
          inInclusiveRange(_homePanel.first.x, _homePanel.last.x),
          reason:
              "'${placement.grapheme}' painted outside the panel's "
              'measured horizontal span',
        );
        final band = _panelBandAt(ribbon.table, xFraction);
        expect(
          glyphTopFraction,
          greaterThanOrEqualTo(band.top),
          reason:
              "'${placement.grapheme}' top edge painted above the "
              'measured panel at x=$xFraction',
        );
        expect(
          glyphBottomFraction,
          lessThanOrEqualTo(band.bottom),
          reason:
              "'${placement.grapheme}' bottom edge painted below the "
              'measured panel at x=$xFraction',
        );
      }
    });
  }

  testWidgets('rides the midpoint higher than the ends (arc bows upward)', (
    tester,
  ) async {
    final placements = computeRibbonCaptionPlacements(
      caption: _longVietnameseCaption,
      style: style,
      textDirection: TextDirection.ltr,
      size: _homeRibbonSize,
    );

    expect(placements.length, greaterThan(2));
    final first = placements.first;
    final last = placements.last;
    final middle = placements[placements.length ~/ 2];

    // Smaller dy is higher on the canvas.
    expect(middle.center.dy, lessThan(first.center.dy));
    expect(middle.center.dy, lessThan(last.center.dy));
  });

  testWidgets('orders glyphs left to right without overlap', (tester) async {
    final placements = computeRibbonCaptionPlacements(
      caption: _longVietnameseCaption,
      style: style,
      textDirection: TextDirection.ltr,
      size: _homeRibbonSize,
    );

    expect(placements.length, greaterThan(2));
    for (var i = 1; i < placements.length; i++) {
      final previous = placements[i - 1];
      final current = placements[i];
      expect(
        current.center.dx,
        greaterThan(previous.center.dx),
        reason:
            'glyph ${current.grapheme} did not advance past the '
            'previous glyph ${previous.grapheme}',
      );
      // Non-overlap: consecutive glyph boxes shouldn't overlap by more than
      // half either glyph's width.
      final minAdvance = (previous.size.width + current.size.width) / 2 * 0.5;
      expect(
        current.center.dx - previous.center.dx,
        greaterThanOrEqualTo(minAdvance),
      );
    }
  });

  testWidgets('scales a very long caption down and keeps it in the panel', (
    tester,
  ) async {
    const veryLongCaption =
        'Chuyển động hôm nay của bầu trời và vũ trụ quanh chúng ta mỗi ngày';
    final placements = computeRibbonCaptionPlacements(
      caption: veryLongCaption,
      style: style,
      textDirection: TextDirection.ltr,
      size: _homeRibbonSize,
    );

    expect(placements, isNotEmpty);
    expect(placements.first.scale, lessThan(1.0));
    for (final placement in placements) {
      final xFraction = placement.center.dx / _homeRibbonSize.width;
      final halfHeightFraction =
          placement.size.height / 2 / _homeRibbonSize.height;
      final band = _panelBandAt(_homePanel, xFraction);
      expect(
        placement.center.dy / _homeRibbonSize.height - halfHeightFraction,
        greaterThanOrEqualTo(band.top),
      );
      expect(
        placement.center.dy / _homeRibbonSize.height + halfHeightFraction,
        lessThanOrEqualTo(band.bottom),
      );
    }
  });

  testWidgets('keeps Vietnamese diacritic clusters as single graphemes', (
    tester,
  ) async {
    final placements = computeRibbonCaptionPlacements(
      caption: _shortVietnameseCaption,
      style: style,
      textDirection: TextDirection.ltr,
      size: _homeRibbonSize,
    );

    expect(placements.length, _shortVietnameseCaption.characters.length);
    expect(placements.map((p) => p.grapheme).join(), _shortVietnameseCaption);
  });

  testWidgets(
    'uses the glyph ink extent, not the padded line box, for size.height',
    (tester) async {
      // Matches the notification ribbon's real style
      // (AppBodyTypography.text3Intrinsic: height = 20.48 / 16), which pads
      // the line box with leading beyond the font's own ascent + descent.
      const paddedStyle = TextStyle(fontSize: 16, height: 20.48 / 16);
      final placements = computeRibbonCaptionPlacements(
        caption: _homeVietnameseCaption,
        style: paddedStyle,
        textDirection: TextDirection.ltr,
        size: _homeRibbonSize,
      );

      expect(placements, isNotEmpty);
      for (final placement in placements) {
        // The ink extent (ascent + descent) and the padded line box
        // disagree for this style — proof `size` isn't just echoing the
        // line box back.
        expect(placement.inkHeight, isNot(placement.painter.height));
        expect(
          placement.size.height,
          moreOrLessEquals(placement.inkHeight * placement.scale),
        );
        expect(
          placement.size.height,
          isNot(moreOrLessEquals(placement.painter.height * placement.scale)),
        );
      }
    },
  );

  for (final ribbon in ribbons) {
    final size = ribbon.size;
    testWidgets(
      'keeps "Tổng quan vận trình" (real vi caption) inside the measured '
      'panel on a ${size.width.toInt()}x${size.height.toInt()} ribbon',
      (tester) async {
        final placements = computeRibbonCaptionPlacements(
          caption: _homeVietnameseCaption,
          style: style,
          textDirection: TextDirection.ltr,
          size: size,
        );

        expect(
          placements.length,
          _homeVietnameseCaption.characters.length,
          reason:
              'placement count must match grapheme clusters, not '
              'String.length (${_homeVietnameseCaption.length} UTF-16 '
              'units)',
        );
        _expectInkInsidePanel(placements, ribbon.table, size);
      },
    );

    testWidgets(
      'keeps double-stacked diacritics ("Ặ Ẩ Ỗ Ự Ỹ") intact and inside the '
      'measured panel on a ${size.width.toInt()}x${size.height.toInt()} '
      'ribbon',
      (tester) async {
        final placements = computeRibbonCaptionPlacements(
          caption: _doubleStackedCaption,
          style: style,
          textDirection: TextDirection.ltr,
          size: size,
        );

        expect(placements.length, _doubleStackedCaption.characters.length);
        expect(placements.map((p) => p.grapheme).join(), _doubleStackedCaption);
        _expectInkInsidePanel(placements, ribbon.table, size);
      },
    );
  }

  testWidgets('measures the whole run for scale, so kerning between adjacent '
      'graphemes never makes a Vietnamese caption render smaller than a '
      'naive per-grapheme measurement would', (tester) async {
    final placements = computeRibbonCaptionPlacements(
      caption: _homeVietnameseCaption,
      style: style,
      textDirection: TextDirection.ltr,
      size: _homeRibbonSize,
    );
    expect(placements, isNotEmpty);

    // Reproduce the old (naive) measurement: lay out every grapheme in
    // isolation and sum the widths, dropping any kerning the font would
    // apply between adjacent characters when shaped together.
    var naiveWidth = 0.0;
    for (final grapheme in _homeVietnameseCaption.characters) {
      final painter = TextPainter(
        text: TextSpan(text: grapheme, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      naiveWidth += painter.width;
    }
    final left = _homeRibbonSize.width * RibbonCaptionGeometry.sideInset;
    final right = _homeRibbonSize.width * (1 - RibbonCaptionGeometry.sideInset);
    final edgeY = _homeRibbonSize.height * RibbonCaptionGeometry.edgeY;
    final centerY = _homeRibbonSize.height * RibbonCaptionGeometry.centerY;
    final path = Path()
      ..moveTo(left, edgeY)
      ..quadraticBezierTo(
        _homeRibbonSize.width / 2,
        centerY * 2 - edgeY,
        right,
        edgeY,
      );
    final arcLength = path.computeMetrics().first.length;
    final naiveScale = math.min(1.0, arcLength / naiveWidth);

    // Note: the bundled test font applies no kerning between any of
    // these pairs, so `naiveWidth` and the whole-run width happen to be
    // numerically equal here and this holds with equality rather than a
    // strict improvement. The production fonts (Lora/Manjari) do carry
    // kerning tables, where the whole-run measurement is strictly
    // smaller; this assertion is the invariant that must hold either
    // way, matching what was asked for (>=, not >).
    expect(placements.first.scale, greaterThanOrEqualTo(naiveScale));
  });

  testWidgets('paints nothing and does not throw for an empty caption', (
    tester,
  ) async {
    expect(
      computeRibbonCaptionPlacements(
        caption: '',
        style: style,
        textDirection: TextDirection.ltr,
        size: _homeRibbonSize,
      ),
      isEmpty,
    );
    expect(
      computeRibbonCaptionPlacements(
        caption: '   ',
        style: style,
        textDirection: TextDirection.ltr,
        size: _homeRibbonSize,
      ),
      isEmpty,
    );
  });

  testWidgets('renders inside a CurvedRibbonCaption widget without throwing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CurvedRibbonCaption(
              caption: _longVietnameseCaption,
              ribbon: Assets.images.imageTransitOverviewBanner,
              width: 233,
              height: 112,
              style: style,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
