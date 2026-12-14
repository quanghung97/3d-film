import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// An individual reading in Explore (Figma 3198:25507 and 3198:25514).
class FilmExploreReadingRow extends StatelessWidget {
  const FilmExploreReadingRow({
    required this.id,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String id;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.textTheme.body;
    final radius = BorderRadius.circular(AppRadius.sm);
    return Semantics(
      selected: selected,
      child: InkWell(
        key: FilmKey.readingEntry(id),
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: selected ? AppSpacing.sm : 0,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.bg.unactive.withValues(alpha: 0.1) : null,
            borderRadius: radius,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: typography.text4Intrinsic.copyWith(
                        color: const Color(0xFFE1E1E1),
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      SizedBox(height: context.h(3)),
                      Text(
                        description,
                        style: typography.text5Mono.copyWith(
                          color: colors.text.base.whiteSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                const SvgGenImage('assets/icons/film_explore_check.svg').svg(
                  width: context.r(12),
                  height: context.r(12),
                  excludeFromSemantics: true,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
