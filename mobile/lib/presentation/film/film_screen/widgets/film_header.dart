import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:flutter/material.dart';

/// Film branding and menu actions (Figma 3249:7945).
class FilmHeader extends StatelessWidget {
  const FilmHeader({
    required this.state,
    required this.onOpenSidebar,
    required this.onOpenMenu,
    required this.onExplore,
    super.key,
  });
  final FilmUiState? state;
  final VoidCallback? onOpenSidebar;
  final VoidCallback? onOpenMenu;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final focused = state?.focused ?? false;
    final style = context.textTheme.body.text5Mono.medium.copyWith(
      color: const Color(0xCCFFFFFF),
    );
    final material = MaterialLocalizations.of(context);
    return Padding(
      key: FilmKey.header,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (onOpenSidebar != null && !focused)
                FilmControl(
                  header: true,
                  bare: true,
                  controlKey: HomeKey.openSidebar,
                  icon: Icons.menu,
                  tooltip: material.openAppDrawerTooltip,
                  onTap: onOpenSidebar,
                ),
              const Spacer(),
              FilmControl(
                header: true,
                controlKey: focused ? FilmKey.exitFocus : FilmKey.tools,
                icon: focused ? Icons.fullscreen_exit : Icons.settings_outlined,
                tooltip: focused
                    ? state?.labels.text('filmControls')
                    : l10n.filmSettingsTitle,
                onTap: onOpenMenu,
              ),
              if (!focused) ...[
                SizedBox(width: AppSpacing.sm),
                FilmControl(
                  header: true,
                  controlKey: FilmKey.allReadings,
                  icon: Icons.grid_view_rounded,
                  tooltip: l10n.filmExploreMenu,
                  onTap: onExplore,
                ),
              ],
            ],
          ),
          if (!focused) ...[
            SizedBox(height: AppSpacing.sm),
            Text('ASTARA FILM', style: style),
            if (state case final FilmUiState current)
              Text(
                (current.view == FilmView.sky ||
                            current.view == FilmView.upcoming
                        ? 'Sidereal · Lahiri'
                        : [
                            current.data.text('chartMode'),
                            current.data.text('referenceDate'),
                          ].where((value) => value.isNotEmpty).join(' · '))
                    .toUpperCase(),
                style: style,
              ),
          ],
        ],
      ),
    );
  }
}
