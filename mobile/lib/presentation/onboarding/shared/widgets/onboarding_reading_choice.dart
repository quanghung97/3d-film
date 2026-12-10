import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';

/// Shared reading preference choice used by voice and depth steps.
class OnboardingReadingChoice extends StatelessWidget {
  const OnboardingReadingChoice({
    required this.title,
    required this.description,
    required this.selected,
    required this.pro,
    required this.locked,
    required this.onTap,
    this.semanticsLabel,
    this.cardKey,
    this.lockKey,
    this.titleKey,
    this.descriptionKey,
    this.selectionIndicatorKey,
    this.proLabelKey,
    super.key,
  });

  final String? semanticsLabel;
  final Key? cardKey;
  final Key? lockKey;
  final Key? titleKey;
  final Key? descriptionKey;
  final Key? selectionIndicatorKey;
  final Key? proLabelKey;
  final String title;
  final String description;
  final bool selected;
  final bool pro;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final radius = BorderRadius.circular(AppRadius.xs);

    return Semantics(
      container: semanticsLabel != null,
      label: semanticsLabel,
      onTap: semanticsLabel == null ? null : onTap,
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          key: cardKey,
          onTap: onTap,
          borderRadius: radius,
          child: Semantics(
            selected: selected,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: context.h(pro ? 66 : 68)),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: selected
                      ? Border.all(color: AppColors.onboardingSelectedBorder)
                      : null,
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    color: selected
                        ? AppColors.onboardingSelectedFill
                        : colors.bg.unactive.withValues(alpha: 0.1),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(16),
                      vertical: context.h(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      title,
                                      key: titleKey,
                                      style: body.text5Intrinsic128.semibold
                                          .copyWith(
                                            color: colors.text.onOverlay,
                                          ),
                                    ),
                                  ),
                                  if (pro) ...[
                                    SizedBox(width: context.w(12)),
                                    _ProBadge(
                                      key: locked ? lockKey : null,
                                      labelKey: proLabelKey,
                                    ),
                                  ],
                                ],
                              ),
                              SizedBox(height: context.h(4)),
                              Text(
                                description,
                                key: descriptionKey,
                                style: body.text5Mono.copyWith(
                                  color: colors.text.onOverlaySecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selected) ...[
                          SizedBox(width: context.w(12)),
                          SizedBox.square(
                            key: selectionIndicatorKey,
                            dimension: context.r(12),
                            child: Center(
                              child: Assets.icons.iconCheck.svg(
                                width: context.r(9),
                                height: context.r(7),
                                excludeFromSemantics: true,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.onboardingSelectionCheck,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge({this.labelKey, super.key});

  final Key? labelKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.chip.selectedBackground,
        border: Border.all(
          color: colors.border.secondary,
          width: context.r(0.5),
        ),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.w(6),
          vertical: context.h(2),
        ),
        child: Text(
          AppLocalizations.of(context)!.cardSelectPro,
          key: labelKey,
          style: context.textTheme.body.text5Mono.copyWith(
            color: colors.text.accent,
          ),
        ),
      ),
    );
  }
}
