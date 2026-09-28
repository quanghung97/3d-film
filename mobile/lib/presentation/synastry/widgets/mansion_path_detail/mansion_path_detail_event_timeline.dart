import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_period_row.dart';

class MansionPathDetailEventTimeline extends StatelessWidget {
  const MansionPathDetailEventTimeline({
    required this.tag,
    required this.points,
    super.key,
  });

  final SynastryDashaTag tag;
  final List<SynastryDashaPoint> points;

  @override
  Widget build(BuildContext context) {
    final lineColor = context.appColors.border.secondary;

    return Column(
      children: [
        for (final (index, point) in points.indexed)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == points.length - 1 ? 0 : AppSpacing.md,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (index < points.length - 1)
                  Positioned(
                    left: 11.5.r,
                    top: 14.r,
                    bottom: -(AppSpacing.md + 14.r),
                    width: 1.r,
                    child: CustomPaint(
                      key: SynastryKey.readingDashaSheetConnector(tag.name),
                      painter: _DottedVerticalLinePainter(color: lineColor),
                    ),
                  ),
                MansionPathDetailPeriodRow(point: point),
              ],
            ),
          ),
      ],
    );
  }
}

class _DottedVerticalLinePainter extends CustomPainter {
  const _DottedVerticalLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.r;
    var y = 0.0;
    while (y < size.height) {
      final end = y + 2.r > size.height ? size.height : y + 2.r;
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, end),
        paint,
      );
      y += 4.r;
    }
  }

  @override
  bool shouldRepaint(covariant _DottedVerticalLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
