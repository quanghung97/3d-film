import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart' as intl;
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

/// Explains the natal and transit layers and the freshness of transit data.
class Astara3dTransitLegend extends StatelessWidget {
  const Astara3dTransitLegend({
    required this.isLoading,
    required this.result,
    required this.timezone,
    required this.onRetry,
    super.key,
  });

  static const _transitColor = Color(0xff56d9e8);

  final bool isLoading;
  final PlanetTransitResult? result;
  final String timezone;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = context.textTheme;
    final isApproximate =
        result?.status == PlanetTransitResultStatus.approximate;
    final requestFailed =
        result?.unavailableReason ==
        PlanetTransitUnavailableReason.requestFailed;
    final evaluatedAtUtc = result?.evaluatedAtUtc;
    final evaluatedAtTime = evaluatedAtUtc == null
        ? null
        : intl.DateFormat.jm(l10n.localeName).format(
            timezone == 'UTC' ? evaluatedAtUtc : evaluatedAtUtc.toLocal(),
          );
    final evaluatedAtLabel = evaluatedAtTime == null
        ? null
        : '$evaluatedAtTime · $timezone';

    return Container(
      key: Astara3dKey.transitLegend,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width - AppSpacing.lg * 2,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surface.overlay.withValues(alpha: 0.54),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border.subtle.withValues(alpha: 0.28)),
      ),
      child: isLoading
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 14.r,
                      child: CircularProgressIndicator(strokeWidth: 2.r),
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        l10n.threeDTransitLoading,
                        key: Astara3dKey.transitLoading,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: typography.body.text5Intrinsic.copyWith(
                          color: colors.text.base.white,
                        ),
                      ),
                    ),
                  ],
                ),
                if (evaluatedAtLabel != null) ...[
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.threeDTransitEvaluatedAt(evaluatedAtLabel),
                    style: typography.body.text5Intrinsic.copyWith(
                      color: colors.text.base.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            )
          : isApproximate
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _item(
                      context,
                      color: colors.text.yellow.primary,
                      label: l10n.threeDNatal,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    _item(
                      context,
                      color: _transitColor,
                      label: l10n.threeDTransit,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  '≈ ${l10n.threeDTransitApproximate}',
                  style: typography.body.text5Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (evaluatedAtLabel != null)
                  Text(
                    l10n.threeDTransitEvaluatedAt(evaluatedAtLabel),
                    style: typography.body.text5Intrinsic.copyWith(
                      color: colors.text.base.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.threeDTransitUnavailable,
                  key: Astara3dKey.transitUnavailable,
                  style: typography.body.text5Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (requestFailed)
                  TextButton.icon(
                    key: Astara3dKey.retryTransits,
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.journalRetryCta),
                  ),
              ],
            ),
    );
  }

  Widget _item(
    BuildContext context, {
    required Color color,
    required String label,
  }) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 6.r,
        height: 6.r,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      SizedBox(width: AppSpacing.xs),
      Text(
        label,
        style: context.textTheme.body.text5Intrinsic.copyWith(
          color: context.appColors.text.base.white,
        ),
      ),
    ],
  );
}
