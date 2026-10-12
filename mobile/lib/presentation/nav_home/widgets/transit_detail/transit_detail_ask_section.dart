import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// The suggested questions under “Ask about this transit” (`2278:18489`).
class TransitDetailAskSection extends StatelessWidget {
  const TransitDetailAskSection({
    required this.questions,
    required this.onAsk,
    super.key,
  });

  final List<String> questions;
  final ValueChanged<String>? onAsk;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final suggestions = questions
        .map((question) => question.trim())
        .where((question) => question.isNotEmpty)
        .toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppLocalizations.of(context)!.homeTransitOrbitAsk,
          key: HomeKey.transitOrbitDetailAskTitle,
          textAlign: TextAlign.center,
          style: body.text3Intrinsic.semibold.copyWith(
            color: colors.text.base.white,
          ),
        ),
        for (final suggestion in suggestions) ...[
          SizedBox(height: 16.r),
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Stack(
              children: [
                Positioned.fill(child: AppCardBg.dark()),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: HomeKey.transitOrbitDetailSuggestion(suggestion),
                    onTap: onAsk == null ? null : () => onAsk!(suggestion),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(
                                suggestion,
                                key: HomeKey.transitOrbitDetailSuggestionText(
                                  suggestion,
                                ),
                                style: body.text4Intrinsic.copyWith(
                                  color: colors.text.base.white,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.r),
                            ExcludeSemantics(
                              child: Center(
                                child: Assets.icons.iconArrowUpRight.svg(
                                  width: 14.r,
                                  height: 14.r,
                                  colorFilter: ColorFilter.mode(
                                    colors.text.base.white,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: 24.r),
        Center(
          child: Assets.images.chart.imageChartOrnament.image(
            key: HomeKey.transitOrbitDetailAskOrnament,
            width: 165.r,
            height: 50.r,
            excludeFromSemantics: true,
          ),
        ),
      ],
    );
  }
}
