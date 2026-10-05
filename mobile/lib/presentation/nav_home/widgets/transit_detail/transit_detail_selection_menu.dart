import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_selection_toolbar.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// Holds the selection toolbar 12px under the selection, as Figma does, or
/// above it when the screen has no room below; centred on the selection and
/// clear of the screen edges. It follows [link], so the toolbar scrolls with
/// the selected words.
class TransitDetailSelectionMenu extends StatelessWidget {
  const TransitDetailSelectionMenu({
    required this.link,
    required this.readingOrigin,
    required this.anchors,
    required this.actions,
    super.key,
  });

  final LayerLink link;

  /// The followed reading's top-left on screen, which the anchors are
  /// measured against.
  final Offset readingOrigin;
  final TextSelectionToolbarAnchors anchors;
  final List<AppSelectionToolbarAction> actions;

  static const _gap = 12.0;
  static const _screenPadding = 16.0;
  static const _toolbarHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final screen = MediaQuery.sizeOf(context);
    final gap = _gap.r;
    final selectionTop = anchors.primaryAnchor.dy;
    final selectionBottom =
        (anchors.secondaryAnchor ?? anchors.primaryAnchor).dy;
    final fitsBelow =
        selectionBottom + gap + _toolbarHeight.r <=
        screen.height - padding.bottom - _screenPadding;
    final halfWidth = math.min(
      AppSelectionToolbar.widthOf(context, actions) / 2,
      screen.width / 2 - _screenPadding,
    );
    final centre = anchors.primaryAnchor.dx.clamp(
      _screenPadding + halfWidth,
      screen.width - _screenPadding - halfWidth,
    );
    final anchor = fitsBelow
        ? Offset(centre, selectionBottom + gap)
        : Offset(centre, selectionTop - gap);

    return Stack(
      children: [
        CompositedTransformFollower(
          link: link,
          showWhenUnlinked: false,
          offset: anchor - readingOrigin,
          followerAnchor: fitsBelow
              ? Alignment.topCenter
              : Alignment.bottomCenter,
          child: AppSelectionToolbar(
            key: HomeKey.transitOrbitDetailSelectionToolbar,
            actions: actions,
          ),
        ),
      ],
    );
  }
}
