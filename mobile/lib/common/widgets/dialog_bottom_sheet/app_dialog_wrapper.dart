import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/gen/assets.gen.dart';

typedef DialogContentBuilder = Widget Function(BuildContext context);
class AppDialogWrapper {
  const AppDialogWrapper._();

  static Future<T?> showOrnamentalDialog<T>({
    required BuildContext context,
    required DialogContentBuilder content,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogCtx) {
        return Material(
          type: MaterialType.transparency,
          child: Center(child: OrnamentalDialog(content: content(dialogCtx))),
        );
      },
    );
  }
}

class OrnamentalDialog extends StatelessWidget {
  const OrnamentalDialog({required this.content, super.key});

  final Widget content;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 353.w,
      height: 450.h,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Assets.images.ornamentalDialogBackground.image(),
            ),
          ),
          content,
          Positioned(
            top: -6.h,
            right: -6.w,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Padding(
                padding: EdgeInsets.all(6.r),
                child: Assets.icons.hexTechClose.svg(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
