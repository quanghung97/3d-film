import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';

/// The passage a question quotes, at the top of its bubble (Figma
/// `Frame 1000004556`): one italic line in `tx-secondary` with a chevron,
/// unfolding to the whole passage on tap.
class ConversationMessageQuote extends StatefulWidget {
  const ConversationMessageQuote({
    required this.messageId,
    required this.quote,
    super.key,
  });

  /// The quoting message's render id, for its keys.
  final String messageId;
  final String quote;

  @override
  State<ConversationMessageQuote> createState() =>
      _ConversationMessageQuoteState();
}

class _ConversationMessageQuoteState extends State<ConversationMessageQuote> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return Semantics(
      button: true,
      expanded: _expanded,
      label: l10n.conversationDetailQuoteSemantics(widget.quote),
      excludeSemantics: true,
      child: GestureDetector(
        key: ConversationDetailKey.messageQuoteToggle(widget.messageId),
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _expanded = !_expanded),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '“${widget.quote}”',
                key: ConversationDetailKey.messageQuote(widget.messageId),
                maxLines: _expanded ? null : 1,
                overflow: _expanded ? null : TextOverflow.ellipsis,
                style: context.textTheme.body.text5Normal140.copyWith(
                  fontStyle: FontStyle.italic,
                  color: colors.text.muted,
                ),
              ),
            ),
            SizedBox(width: 4.r),
            AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 150),
              // The chevron is unbound in Figma: a plain black stroke.
              child: Icon(
                Icons.keyboard_arrow_down,
                size: 16.r,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
