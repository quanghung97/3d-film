import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/mapper/synastry_letters_group_mapper.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_letter_row.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Renders one local-date heading and its letters, mirroring
/// `ConversationDateGroupSection`.
class SynastryLettersDateGroupSection extends StatelessWidget {
  const SynastryLettersDateGroupSection({
    required this.group,
    required this.partnerNameFor,
    required this.focusedTurnId,
    required this.onOpenLetter,
    required this.rowKeys,
    super.key,
  });

  final SynastryLetterDateGroup group;
  final String? Function(String profileId) partnerNameFor;
  final String? focusedTurnId;
  final ValueChanged<SynastryTurn> onOpenLetter;

  /// Structural (non-test) keys used to scroll a focused row into view.
  final Map<String, GlobalKey> rowKeys;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          group.date.toLongDate(locale),
          style: context.textTheme.body.text5Intrinsic128.semibold.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
        SizedBox(height: 8.h),
        for (final turn in group.turns) ...[
          KeyedSubtree(
            key: rowKeys.putIfAbsent(turn.id, GlobalKey.new),
            child: SynastryLetterRow(
              turn: turn,
              partnerName: partnerNameFor(turn.profileId),
              isFocused: turn.id == focusedTurnId,
              onTap: onOpenLetter,
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ],
    );
  }
}
