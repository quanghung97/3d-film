import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/ask_conversation_list/keys/ask_conversation_list_key.dart';

/// Figma's sealed-envelope presentation for a turn not yet opened.
class AskSealedLetterCard extends StatelessWidget {
  const AskSealedLetterCard({required this.turn, this.onTap, super.key});

  final AskTurnEntity turn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: onTap != null,
      label: turn.question,
      child: SizedBox(
        height: 130.h,
        width: double.infinity,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: AskConversationListKey.sealedTurnItem(turn.id),
            onTap: onTap,
            child: Assets.images.askLetterSealedEnvelope.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
