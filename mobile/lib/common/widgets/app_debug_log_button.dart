import 'package:astara/common/widgets/keys/app_debug_log_button_key.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Draggable "LOG" button that opens the Chucker network inspector.
///
/// Must be placed in a [Stack]. Like an AssistiveTouch puck, it can be dragged
/// anywhere inside the safe area and snaps to the nearest horizontal edge on
/// release. Renders nothing unless [enabled], which the app sets from the
/// `SHOW_CHUCKER` compile-time define.
class AppDebugLogButton extends StatefulWidget {
  const AppDebugLogButton({
    required this.enabled,
    required this.onPressed,
    super.key,
  });

  /// Whether the inspector entry point is available in this build.
  final bool enabled;

  /// Opens the inspector.
  final VoidCallback onPressed;

  @override
  State<AppDebugLogButton> createState() => _AppDebugLogButtonState();
}

class _AppDebugLogButtonState extends State<AppDebugLogButton> {
  Offset? _position;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();

    final media = MediaQuery.of(context);
    final screen = media.size;
    final padding = media.padding;
    final size = context.r(40);
    final white = context.appColors.text.base.white;
    Offset clamp(Offset value) => Offset(
      value.dx.clamp(0, screen.width - size),
      value.dy.clamp(padding.top, screen.height - padding.bottom - size),
    );
    // Default resting spot: right edge, lower third.
    final position = clamp(
      _position ?? Offset(screen.width - size, screen.height * 0.6),
    );

    return Positioned(
      left: position.dx,
      top: position.dy,
      child: GestureDetector(
        key: AppDebugLogButtonKey.button,
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onPanStart: (_) => setState(() => _dragging = true),
        // Read the latest state position: an update and the release can
        // arrive in the same frame, before this closure is rebuilt.
        onPanUpdate: (details) => setState(
          () => _position = clamp((_position ?? position) + details.delta),
        ),
        onPanEnd: (_) => setState(() {
          final current = _position ?? position;
          final snapLeft = current.dx + size / 2 < screen.width / 2;
          _dragging = false;
          _position = Offset(snapLeft ? 0 : screen.width - size, current.dy);
        }),
        child: Opacity(
          opacity: _dragging ? 0.95 : 0.7,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.appColors.bg.scaffold,
              shape: BoxShape.circle,
              border: Border.all(color: white.withValues(alpha: 0.24)),
            ),
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: Text(
                  'LOG',
                  style: context.textTheme.body.text5Mono.copyWith(
                    color: white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
