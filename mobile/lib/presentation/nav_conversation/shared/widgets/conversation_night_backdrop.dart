import 'package:astara/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Night sky shared by the Ask screen, Film drafts and History.
class ConversationNightBackdrop extends StatelessWidget {
  const ConversationNightBackdrop({this.showAskStar = false, super.key});

  final bool showAskStar;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Stack(
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: bounds.maxHeight * (746 / 844),
            width: bounds.maxWidth,
            child: const AssetGenImage(
              'assets/images/conversation_night.webp',
            ).image(fit: BoxFit.cover, excludeFromSemantics: true),
          ),
        ),
        if (showAskStar)
          Positioned(
            right: context.w(66),
            top: context.h(220),
            child:
                const AssetGenImage(
                  'assets/images/conversation_ask_star.png',
                ).image(
                  width: context.r(4),
                  height: context.r(4),
                  excludeFromSemantics: true,
                ),
          ),
      ],
    ),
  );
}
