import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// N-5 — the parchment frame the write/edit and detail screens write their
/// title + body onto (Figma `352:11140` `Frame 40`, 358x502/571, inset
/// `Frame 39` at 48,219). Stretches to whatever bounded space the caller
/// gives it and pads [child] onto the paper by the design's fixed 32/51 dp
/// inset (48,219 measured from the sheet's own 16,168 origin).
class AppJournalPaperSheet extends StatelessWidget {
  const AppJournalPaperSheet({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Assets.images.imageJournalPaperSheet.image(fit: BoxFit.cover),
          Padding(
            padding: EdgeInsets.fromLTRB(32.w, 51.h, 32.w, 32.h),
            child: child,
          ),
        ],
      ),
    );
  }
}
