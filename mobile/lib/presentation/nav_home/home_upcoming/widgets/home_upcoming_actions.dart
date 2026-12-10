import 'dart:math' as math;

import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Upcoming Events app bar (Figma 3263:22922).
class HomeUpcomingHeader extends StatelessWidget {
  const HomeUpcomingHeader({
    required this.onOpenSidebar,
    required this.toolbarOffset,
    super.key,
  });

  final VoidCallback onOpenSidebar;
  final double toolbarOffset;

  @override
  Widget build(BuildContext context) {
    final white = context.appColors.text.base.white;
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        context.w(22),
        context.h(8) - toolbarOffset,
        context.w(30),
        context.h(4),
      ),
      child: Row(
        children: [
          IconButton(
            key: HomeKey.openSidebar,
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            onPressed: onOpenSidebar,
            constraints: BoxConstraints(
              minWidth: context.w(48),
              minHeight: context.h(48),
            ),
            icon: const SvgGenImage('assets/icons/home_upcoming_menu.svg').svg(
              width: context.r(16),
              height: context.r(16),
              colorFilter: ColorFilter.mode(white, BlendMode.srcIn),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              l10n.homeUpcomingTitle.toUpperCase(),
              key: HomeKey.upcomingHeading,
              textAlign: TextAlign.end,
              style: context.textTheme.body.text4Mono.copyWith(color: white),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fixed bottom action (Figma 3322:7645).
class HomeUpcomingChatAction extends StatelessWidget {
  const HomeUpcomingChatAction({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gold = context.appColors.text.yellow.primary;
    final radius = BorderRadius.circular(AppRadius.full);
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    // The 34pt iOS safe area includes space above its home indicator.
    final reserved = defaultTargetPlatform == TargetPlatform.iOS
        ? bottom - context.h(16)
        : bottom;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0xFF1C1C1C)],
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.w(24),
            context.h(32),
            context.w(24),
            math.max(context.h(24), reserved),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: const Color(0x52E18C3A),
                  blurRadius: context.r(16),
                  offset: Offset(-context.w(4), context.h(4)),
                ),
                BoxShadow(
                  color: const Color(0x8C000000),
                  blurRadius: context.r(20),
                  offset: Offset(0, context.h(8)),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: HomeKey.upcomingAsk,
                onTap: onTap,
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: context.h(52)),
                  child: Ink(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: const LinearGradient(
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                        colors: [
                          Color(0xFF645037),
                          Color(0xFF362E24),
                          Color(0xFF08090D),
                        ],
                        stops: [0, 0.55, 1],
                      ),
                      border: Border.all(color: gold.withValues(alpha: 0.55)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: Center(
                        heightFactor: 1,
                        child: Text(
                          AppLocalizations.of(context)!.homeChatWithPriest,
                          textAlign: TextAlign.center,
                          style: context.textTheme.body.text3Intrinsic.copyWith(
                            color: gold,
                          ),
                        ),
                      ),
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
