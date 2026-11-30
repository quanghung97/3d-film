import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/app_back_button.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

/// Back navigation and compact mode controls over the full-screen scene.
class Astara3dFullscreenToolbar extends StatelessWidget {
  // These fills and the violet outline follow the source interactive styles.
  static const _pillBackground = Color(0xff080c1e);
  static const _accent = Color(0xff9085e9);

  const Astara3dFullscreenToolbar({
    required this.selectedMode,
    required this.onModeChanged,
    required this.onBack,
    required this.onShowCredits,
    this.exploreActions,
    super.key,
  });

  final int selectedMode;
  final ValueChanged<int> onModeChanged;
  final VoidCallback onBack;
  final VoidCallback onShowCredits;
  final Widget? exploreActions;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    return SafeArea(
      bottom: false,
      child: DecoratedBox(
        key: Astara3dKey.toolbarBackdrop,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.bg.scaffold.withValues(alpha: 0.84),
              colors.bg.scaffold.withValues(alpha: 0.44),
              colors.bg.scaffold.withValues(alpha: 0),
            ],
            stops: const [0, 0.62, 1],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Tooltip(
                message: l10n.notificationDetailClose,
                child: Material(
                  color: _pillBackground.withValues(alpha: 0.62),
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: colors.text.base.white.withValues(alpha: 0.22),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: Astara3dKey.back,
                    customBorder: const StadiumBorder(),
                    onTap: onBack,
                    child: const SizedBox.square(
                      // Keep the back target at its 48 logical pixel minimum.
                      dimension: 48,
                      child: Center(
                        child: ExcludeSemantics(
                          child: IgnorePointer(child: AppBackButton()),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              if (selectedMode == 0)
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.threeDExperience,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.body.text2.semibold.copyWith(
                        color: colors.text.base.white,
                      ),
                    ),
                  ),
                )
              else
                Semantics(
                  header: true,
                  label: l10n.threeDExperience,
                  child: const SizedBox.shrink(),
                ),
              SizedBox(width: AppSpacing.xs),
              _modeButton(
                context,
                colors: colors,
                label: l10n.threeDFilm,
                icon: Icons.movie_outlined,
                key: Astara3dKey.filmMode,
                selected: selectedMode == 0,
                onTap: () => onModeChanged(0),
              ),
              _modeButton(
                context,
                colors: colors,
                label: l10n.threeDExplore,
                icon: Icons.explore_outlined,
                key: Astara3dKey.exploreMode,
                selected: selectedMode == 1,
                onTap: () => onModeChanged(1),
              ),
              IconButton(
                key: Astara3dKey.assetCreditsButton,
                tooltip: l10n.threeDAssetCredits,
                onPressed: onShowCredits,
                style: IconButton.styleFrom(
                  foregroundColor: colors.text.base.white,
                  backgroundColor: _pillBackground.withValues(alpha: 0.62),
                  side: BorderSide(
                    color: colors.text.base.white.withValues(alpha: 0.22),
                  ),
                  shape: const StadiumBorder(),
                  // Keep the icon's touch target at 48 logical pixels.
                  minimumSize: const Size.square(48),
                  padding: EdgeInsets.zero,
                ),
                icon: Icon(Icons.info_outline, size: 20.r),
              ),
              if (exploreActions != null) ...[
                SizedBox(width: AppSpacing.xs),
                exploreActions!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeButton(
    BuildContext context, {
    required AppColors colors,
    required String label,
    required IconData icon,
    required Key key,
    required bool selected,
    required VoidCallback onTap,
  }) => Semantics(
    key: key,
    button: true,
    selected: selected,
    label: label,
    onTap: onTap,
    child: Tooltip(
      message: label,
      child: Material(
        color: selected
            ? const Color(0xff28225a).withValues(alpha: 0.84)
            : _pillBackground.withValues(alpha: 0.62),
        shape: StadiumBorder(
          side: BorderSide(
            color: selected
                ? _accent.withValues(alpha: 0.9)
                : colors.text.base.white.withValues(alpha: 0.22),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox.square(
            // Keep each mode target at 48 logical pixels on compact screens.
            dimension: 48,
            child: Center(
              child: ExcludeSemantics(
                child: Icon(icon, size: 20.r, color: colors.text.base.white),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
