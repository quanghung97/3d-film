import 'dart:ui';

import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/presentation/nav_home/home_upcoming/widgets/home_upcoming_actions.dart';
import 'package:astara/presentation/nav_home/home_upcoming/widgets/home_upcoming_feed.dart';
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            //* Horizon Section: The decorative planetary backdrop.
            ClipRect(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: Image.asset(
                  'assets/images/home_upcoming_horizon.webp',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  //* Header Section: Opens the sidebar and labels the feed.
                  HomeUpcomingHeader(onOpenSidebar: onOpenSidebar),
                  //* Feed Section: Shows the user's transit cards.
                  Expanded(child: HomeUpcomingFeed(onOpenEvent: onOpenEvent)),
                  //* Chat Action Section: Opens the existing Ask destination.
                  HomeUpcomingChatAction(onTap: onAsk),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
