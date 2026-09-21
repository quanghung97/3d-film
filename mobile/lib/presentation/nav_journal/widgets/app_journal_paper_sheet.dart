import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/gen/assets.gen.dart';

class AppJournalPaperSheet extends StatefulWidget {
  const AppJournalPaperSheet({required this.child, super.key});

  final Widget child;

  @override
  State<AppJournalPaperSheet> createState() => _AppJournalPaperSheetState();
}

class _AppJournalPaperSheetState extends State<AppJournalPaperSheet> {
  Size? _paperSize;

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final currentSize = Size(constraints.maxWidth, constraints.maxHeight);

        // Capture/update the real paper size only when keyboard is closed.
        if (!keyboardVisible) {
          _paperSize = currentSize;
        }

        final paperSize = _paperSize ?? currentSize;

        return Stack(
          children: [
            // Fixed paper background.
            Positioned(
              top: 0,
              left: 0,
              width: paperSize.width,
              height: paperSize.height,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Assets.images.imageJournalPaperSheet.image(
                  width: paperSize.width,
                  height: paperSize.height,
                  fit: BoxFit.fill,
                ),
              ),
            ),

            // Resizable editor content.
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.fromLTRB(40.w, 64.h, 40.w, 40.h),
                child: widget.child,
              ),
            ),
          ],
        );
      },
    );
  }
}
