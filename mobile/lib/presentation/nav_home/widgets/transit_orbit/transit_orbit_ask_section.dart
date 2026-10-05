import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// The suggested question under “Ask about this transit” (`2278:18489`).
class TransitOrbitAskSection extends StatelessWidget {
  const TransitOrbitAskSection({
    required this.question,
    required this.onAsk,
    super.key,
  });

  final String? question;
  final VoidCallback? onAsk;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final suggestion = question?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Assets.images.chart.imageChartOrnament.image(
            width: 165.r,
            height: 50.r,
            excludeFromSemantics: true,
          ),
        ),
        SizedBox(height: 24.r),
        Text(
          AppLocalizations.of(context)!.homeTransitOrbitAsk,
          key: HomeKey.transitOrbitDetailAskTitle,
          textAlign: TextAlign.center,
          style: body.text3Intrinsic.semibold.copyWith(
            color: colors.text.base.white,
          ),
        ),
        if (suggestion != null && suggestion.isNotEmpty) ...[
          SizedBox(height: 24.r),
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: HomeKey.transitOrbitDetailAsk,
              onTap: onAsk,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colors.stroke.strokeColor3),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: 16.r),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          suggestion,
                          key: HomeKey.transitOrbitDetailAskQuestion,
                          style: body.text4Intrinsic.copyWith(
                            color: colors.text.base.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.r),
                      ExcludeSemantics(
                        child: Assets.icons.iconArrowUpRight.svg(
                          width: 16.r,
                          height: 16.r,
                          colorFilter: ColorFilter.mode(
                            colors.text.base.white,
                            BlendMode.srcIn,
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
      ],
    );
  }
}
