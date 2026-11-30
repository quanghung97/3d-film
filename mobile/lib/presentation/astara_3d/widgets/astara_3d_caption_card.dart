import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

/// Readable subtitle shared by film cues and selected scene entities.
class Astara3dCaptionCard extends StatelessWidget {
  const Astara3dCaptionCard({
    required this.caption,
    this.compact = false,
    super.key,
  });

  /// Current cue or selected chart entity label.
  final String caption;

  /// Keeps the immersive scene caption to a short, low-profile overlay.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final colors = context.appColors;
    return SizedBox(
      width: double.infinity,
      child: Text(
        caption,
        key: Astara3dKey.caption,
        textAlign: compact ? TextAlign.start : TextAlign.center,
        maxLines: compact ? 2 : 3,
        overflow: TextOverflow.ellipsis,
        style:
            (compact
                    ? context.textTheme.body.text4Intrinsic
                    : context.textTheme.body.text3Intrinsic)
                .copyWith(
                  color: colors.text.base.white,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.9),
                      blurRadius: 10.r,
                      offset: Offset(0, 1.r),
                    ),
                  ],
                ),
      ),
    );
  }
}
