import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/constants/app_constants.dart';

class AppPinIndicator extends StatefulWidget {
  const AppPinIndicator({
    required this.value,
    this.length = AppConstants.pinSetupMaxLength,
    this.hasError = false,
    super.key,
  });

  final String value;
  final int length;
  final bool hasError;

  @override
  State<AppPinIndicator> createState() => _AppPinIndicatorState();
}

class _AppPinIndicatorState extends State<AppPinIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _shakeAnimation = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween(begin: 0, end: -8), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
        TweenSequenceItem(tween: Tween(begin: 8, end: -6), weight: 2),
        TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 2),
        TweenSequenceItem(tween: Tween(begin: 6, end: -3), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -3, end: 0), weight: 1),
      ],
    ).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant AppPinIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.hasError && widget.hasError) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: child,
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(widget.length, (index) {
          final isFilled = index < widget.value.length;

          return Container(
            height: 64.h,
            padding: EdgeInsets.symmetric(horizontal: 8.w), //* TOTAL = 16.w
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              reverseDuration: const Duration(milliseconds: 120),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.55,
                      end: 1,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _PinDot(
                key: ValueKey('${index}_${isFilled}_${widget.hasError}'),
                isFilled: isFilled,
                hasError: widget.hasError,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _PinDot extends StatelessWidget {
  const _PinDot({required this.isFilled, required this.hasError, super.key});

  final bool isFilled;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final dotSize = 16.r;

    if (hasError) {
      return Container(
        width: dotSize,
        height: dotSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isFilled ? const Color(0xFFFF7A7A) : Colors.transparent,
          border: Border.all(color: const Color(0xFFFF7A7A), width: 1.5.r),
        ),
      );
    }

    if (isFilled) {
      return Container(
        width: dotSize,
        height: dotSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFD4AF37),
          boxShadow: [
            BoxShadow(color: const Color(0xFFD4AF37), blurRadius: 8.r),
          ],
        ),
      );
    }

    return CustomPaint(
      size: Size.square(dotSize),
      painter: _GradientCircleBorderPainter(strokeWidth: 1.5.r),
    );
  }
}

class _GradientCircleBorderPainter extends CustomPainter {
  const _GradientCircleBorderPainter({required this.strokeWidth});

  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    const gradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [Color(0xFFEFE1BB), Color(0xFFEDD4AE)],
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = gradient.createShader(rect);

    final center = Offset(size.width / 2, size.height / 2);

    final radius = (size.width - strokeWidth) / 2;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientCircleBorderPainter oldDelegate) {
    return oldDelegate.strokeWidth != strokeWidth;
  }
}
