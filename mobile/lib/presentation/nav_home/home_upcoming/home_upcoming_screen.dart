import 'dart:math' as math;
import 'dart:ui';

import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/presentation/nav_home/home_upcoming/widgets/home_upcoming_actions.dart';
import 'package:astara/presentation/nav_home/home_upcoming/widgets/home_upcoming_feed.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// The sidebar Home destination (Figma 3263:22908).
class HomeUpcomingScreen extends StatelessWidget {
  const HomeUpcomingScreen({
    required this.onOpenSidebar,
    required this.onAsk,
    required this.onOpenEvent,
    super.key,
  });

  final VoidCallback onOpenSidebar;
  final VoidCallback onAsk;
  final ValueChanged<TransitEvent> onOpenEvent;

  @override
  Widget build(BuildContext context) {
    final blur = context.r(9);
    final inset = MediaQuery.paddingOf(context).top;
    // Figma positions the toolbar below a 44pt status area. On iOS the
    // leading 8pt toolbar padding can absorb up to 3pt of additional inset.
    final toolbarOffset = defaultTargetPlatform == TargetPlatform.iOS
        ? math.max(0.0, math.min(context.h(3), inset - context.h(44)))
        : 0.0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            //* Horizon Section: The decorative planetary backdrop.
            Positioned(
              left: -context.w(47),
              top: 0,
              width: context.w(485),
              height: context.h(862),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: Image.asset(
                  'assets/images/home_upcoming_horizon.webp',
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Scaffold(
              backgroundColor: Colors.transparent,
              extendBody: true,
              body: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    HomeUpcomingHeader(
                      onOpenSidebar: onOpenSidebar,
                      toolbarOffset: toolbarOffset,
                    ),
                    Expanded(child: HomeUpcomingFeed(onOpenEvent: onOpenEvent)),
                  ],
                ),
              ),
              bottomNavigationBar: HomeUpcomingChatAction(onTap: onAsk),
            ),
          ],
        ),
      ),
    );
  }
}
