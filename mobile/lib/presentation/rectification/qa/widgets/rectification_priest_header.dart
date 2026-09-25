import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Screen E3's `center-profile` (Figma `303:1443`): The Priest's avatar,
/// name, and status subtitle, shown above the conversation.
class RectificationPriestHeader extends StatelessWidget {
  const RectificationPriestHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        children: [
          //* Avatar Section: 40x40 gold ring (Figma `303:1444`) wrapping a
          //* 36x36 dark circle (`303:1445`) with the 20x20 zodiac glyph
          //* (`303:1446`).
          Container(
            key: RectificationKey.qaPriestAvatar,
            width: 40.r,
            height: 40.r,
            padding: EdgeInsets.all(2.r),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.border.strong, width: 1.r),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.text.darkBlue.primary,
              ),
              child: Center(
                child: Assets.icons.iconZodiacAquarius.svg(
                  width: 20.r,
                  height: 20.r,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.xs),
          //* Identity Section: name (Figma `303:1448`) over the status
          //* subtitle (`303:1449`).
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.rectificationQaPriestName,
                  key: RectificationKey.qaPriestName,
                  style: body.text4.bold.copyWith(
                    color: colors.text.darkBlue.primary,
                  ),
                ),
                Text(
                  l10n.rectificationQaPriestSubtitle,
                  key: RectificationKey.qaPriestSubtitle,
                  style: body.text4.copyWith(color: colors.text.muted),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
