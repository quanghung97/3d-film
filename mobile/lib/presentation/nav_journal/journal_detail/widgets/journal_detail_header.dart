import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

class JournalDetailHeader extends StatefulWidget {
  const JournalDetailHeader({
    required this.title,
    required this.onDeletePressed,
    super.key,
  });

  final String title;
  final VoidCallback onDeletePressed;

  @override
  State<JournalDetailHeader> createState() => _JournalDetailHeaderState();
}

class _JournalDetailHeaderState extends State<JournalDetailHeader>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlayEntry;

  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      reverseDuration: const Duration(milliseconds: 100),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(begin: 0.94, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
  }

  void _showMenu() {
    if (_overlayEntry != null) {
      _hideMenu();
      return;
    }

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _hideMenu,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: Offset(0, 8.h),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  alignment: Alignment.topRight,
                  child: Material(
                    color: Colors.transparent,
                    child: _JournalDetailPopupMenu(
                      deleteLabel: AppLocalizations.of(
                        context,
                      )!.deleteJournalLabel,
                      onDeletePressed: () async {
                        await _hideMenu();
                        widget.onDeletePressed();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    _animationController.forward(from: 0);
  }

  Future<void> _hideMenu() async {
    if (_overlayEntry == null) return;

    await _animationController.reverse();

    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _overlayEntry = null;

    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBarWrapper(
      title: widget.title,
      padding: EdgeInsets.zero,
      needCenterTitle: false,
      trailing: CompositedTransformTarget(
        link: _layerLink,
        child: GestureDetector(
          key: NavJournalKey.detailMoreButton,
          behavior: HitTestBehavior.opaque,
          onTap: _showMenu,
          child: Padding(
            padding: EdgeInsets.all(8.r),
            child: Assets.icons.iconJournalMoreHorizontal.svg(width: 16.r),
          ),
        ),
      ),
    );
  }
}

class _JournalDetailPopupMenu extends StatelessWidget {
  const _JournalDetailPopupMenu({
    required this.deleteLabel,
    required this.onDeletePressed,
  });

  final String deleteLabel;
  final VoidCallback onDeletePressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.cardBgColor,
        borderRadius: BorderRadius.circular(4.r),
        boxShadow: [
          BoxShadow(
            blurRadius: 3.r,
            offset: Offset(0, 1.h),
            spreadRadius: 1.r,
            color: Colors.black.withValues(alpha: 0.15),
          ),
          BoxShadow(
            blurRadius: 2.r,
            offset: Offset(0, 1.h),
            color: Colors.black.withValues(alpha: 0.3),
          ),
        ],
      ),
      child: InkWell(
        key: NavJournalKey.detailDeleteMenuItem,
        borderRadius: BorderRadius.circular(12.r),
        onTap: onDeletePressed,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Text(
            deleteLabel,
            style: context.textTheme.body.text4.copyWith(
              color: context.appColors.text.darkBlue.primary,
            ),
          ),
        ),
      ),
    );
  }
}
