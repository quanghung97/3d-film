import 'package:astara/common/display/transit_event_display.dart';
import 'package:astara/common/widgets/shimmer/app_text_shimmer.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_theme_assets.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Dated, scrollable event cards (Figma 3263:22942).
class HomeUpcomingFeed extends StatelessWidget {
  const HomeUpcomingFeed({required this.onOpenEvent, super.key});

  final ValueChanged<TransitEvent> onOpenEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context);
    final body = context.textTheme.body;
    final separatorColor = colors.stroke.strokeColor3.withValues(alpha: 0.2);
    final white = colors.text.base.white;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x4D000000),
        border: Border.all(color: separatorColor),
      ),
      child: BlocBuilder<HomeUpcomingTransitsCubit, HomeUpcomingTransitsState>(
        builder: (context, state) {
          final events = switch (state) {
            HomeUpcomingTransitsSuccess(:final transits) => transits,
            _ => const <TransitEvent>[],
          };
          return ListView.separated(
            key: HomeKey.upcomingList,
            padding: EdgeInsets.fromLTRB(
              context.w(24),
              context.h(24),
              context.w(24),
              MediaQuery.paddingOf(context).bottom + context.h(12),
            ),
            itemCount: events.isEmpty ? 2 : events.length + 1,
            separatorBuilder: (_, i) => i == 0
                ? SizedBox(height: AppSpacing.md)
                : Padding(
                    padding: EdgeInsets.symmetric(vertical: context.h(12)),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: separatorColor)),
                      ),
                      child: const SizedBox(height: 0),
                    ),
                  ),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Wrap(
                  key: HomeKey.upcomingToday,
                  spacing: context.w(10),
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        // Resolved white Today fill at 15% in Figma.
                        color: white.withValues(alpha: 0.15),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.w(6),
                          vertical: context.h(4),
                        ),
                        child: Text(
                          l10n.askLetterListToday.toUpperCase(),
                          style: body.text5Mono.medium.copyWith(color: white),
                        ),
                      ),
                    ),
                    Text(
                      '· ${DateTime.now().toLocalizedEventDateTime(locale: locale)}',
                      style: body.text4Mono.medium.copyWith(color: white),
                    ),
                  ],
                );
              }
              return switch (state) {
                HomeUpcomingTransitsInitial() ||
                HomeUpcomingTransitsLoading() => _LoadingRows(
                  key: HomeKey.upcomingLoading,
                  separatorColor: separatorColor,
                ),
                HomeUpcomingTransitsEmpty() => _FeedStatus(
                  message: l10n.homeUpcomingTransitsEmpty,
                ),
                HomeUpcomingTransitsFailure() => _FeedStatus(
                  message: l10n.homeUpcomingTransitsLoadFailed,
                  onRetry: context.read<HomeUpcomingTransitsCubit>().refresh,
                ),
                HomeUpcomingTransitsSuccess() => _EventRow(
                  event: events[i - 1],
                  onOpenEvent: onOpenEvent,
                ),
              };
            },
          );
        },
      ),
    );
  }
}

/// Placeholder rows with the same padding, date line and two-line title as
/// [_EventRow], separated like the loaded feed.
class _LoadingRows extends StatelessWidget {
  const _LoadingRows({required this.separatorColor, super.key});

  final Color separatorColor;

  @override
  Widget build(BuildContext context) {
    final body = context.textTheme.body;
    return Column(
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: context.h(12)),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: separatorColor)),
                ),
                child: const SizedBox(width: double.infinity),
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.w(12),
              vertical: context.h(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextShimmer(
                  text: '00 Thg 00, 0000, 00:00',
                  style: body.text5Mono,
                ),
                SizedBox(height: context.h(10)),
                AppLinesShimmer(
                  widthFactors: const [1, 0.65],
                  lineHeight: (body.text3Intrinsic.fontSize ?? 14) * 1.4,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.onOpenEvent});

  final TransitEvent event;
  final ValueChanged<TransitEvent> onOpenEvent;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context)!;
    final mode = context.appThemeAssets.mode;
    final title = event.masterTitle?.trim();
    final body = context.textTheme.body;
    final text = context.appColors.text.base;
    final badgeGap = context.w(10);
    final badgeHeight = context.h(28);
    final badgePadding = EdgeInsets.symmetric(
      horizontal: context.w(8),
      vertical: context.h(4),
    );
    final date = Text(
      event.occursAt.toLocalizedEventDateTime(locale: locale),
      style: body.text5Mono.copyWith(color: text.whiteSecondary),
    );
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: HomeKey.upcomingEvent(event.id),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: () => onOpenEvent(event),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(12),
            vertical: context.h(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (event.timing == UpcomingTransitTiming.future)
                LayoutBuilder(
                  builder: (context, constraints) => Row(
                    children: [
                      Expanded(child: date),
                      SizedBox(width: badgeGap),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: badgeHeight,
                          maxWidth: constraints.maxWidth / 2,
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: text.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                          ),
                          child: Align(
                            widthFactor: 1,
                            heightFactor: 1,
                            child: Padding(
                              padding: badgePadding,
                              child: Text(
                                l10n.homeUpcomingEventBadge,
                                key: HomeKey.upcomingEventBadge(event.id),
                                textAlign: TextAlign.center,
                                style: body.text5Intrinsic128.copyWith(
                                  color: text.whiteSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                date,
              SizedBox(height: context.h(10)),
              Text(
                title != null && title.isNotEmpty
                    ? title
                    : event.headline(l10n, mode),
                style: body.text3Intrinsic.copyWith(color: text.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedStatus extends StatelessWidget {
  const _FeedStatus({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final retry = onRetry;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Text(
            message,
            key: HomeKey.upcomingStatus,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text3Intrinsic.copyWith(
              color: colors.text.base.whiteSecondary,
            ),
          ),
          if (retry != null)
            TextButton(
              key: HomeKey.upcomingRetry,
              onPressed: retry,
              style: TextButton.styleFrom(
                foregroundColor: colors.text.yellow.primary,
              ),
              child: Text(AppLocalizations.of(context)!.tryAgain),
            ),
        ],
      ),
    );
  }
}
