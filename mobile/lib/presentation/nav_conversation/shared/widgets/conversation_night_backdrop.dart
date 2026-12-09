import 'package:astara/gen/assets.gen.dart';
import 'package:flutter/material.dart';

/// Night sky shared by the Film question draft and History.
class ConversationNightBackdrop extends StatelessWidget {
  const ConversationNightBackdrop({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: bounds.maxHeight * (746 / 844),
        width: bounds.maxWidth,
        child: const AssetGenImage(
          'assets/images/conversation_night.webp',
        ).image(fit: BoxFit.cover, excludeFromSemantics: true),
      ),
    ),
  );
}
