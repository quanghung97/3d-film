import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// The Explore category sheet (Figma 3198:25471), populated by the live chart.
class FilmExploreSheet extends StatelessWidget {
  const FilmExploreSheet({
    required this.state,
    required this.action,
    required this.onTools,
    super.key,
  });

  final FilmUiState state;
  final FilmCommand action;
  final VoidCallback onTools;

  @override
  Widget build(BuildContext context) {
    final labels = state.labels;
    final l10n = AppLocalizations.of(context)!;
    final typography = context.textTheme.body;
    final groups = state.data.objects('groups').toList();
    final selected = state.data.object('reading').text('id');
    final showOverviewFilm = state.data.flag('overviewFilm');
    final count = groups.fold(
      0,
      (total, group) => total + group.objects('entries').length,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: () => action(FilmAction.readings, false),
          excludeFromSemantics: true,
          child: const ColoredBox(color: Color(0xA6000000)),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: LayoutBuilder(
            builder: (context, constraints) => ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.w(560),
                maxHeight:
                    (constraints.maxHeight -
                            MediaQuery.paddingOf(context).top -
                            AppSpacing.md)
                        .clamp(0.0, context.h(786)),
              ),
              child: Material(
                key: FilmKey.exploreSheet,
                color: const Color(0xFF161616),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(context.r(21.5)),
                ),
                clipBehavior: Clip.antiAlias,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xl,
                      AppSpacing.xl,
                      0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        //* Explore Header Section: Live category count and dismiss.
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${l10n.filmExploreMenu.toUpperCase()} ($count)',
                                style: typography.text3Intrinsic.medium
                                    .copyWith(color: const Color(0xFFEEEEEE)),
                              ),
                            ),
                            FilmControl(
                              header: true,
                              bare: true,
                              icon: Icons.tune,
                              controlKey: FilmKey.exploreTools,
                              tooltip: labels.text('controls'),
                              onTap: onTools,
                            ),
                            FilmControl(
                              header: true,
                              bare: true,
                              icon: Icons.close,
                              tooltip: labels.text('close'),
                              onTap: () => action(FilmAction.readings, false),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: groups.isEmpty && !showOverviewFilm
                              ? AppSpacing.xl
                              : AppSpacing.lg,
                        ),
                        //* Explore Categories Section: Chart readings grouped by the Film engine.
                        if (groups.isNotEmpty || showOverviewFilm)
                          Flexible(
                            child: ListView(
                              key: FilmKey.exploreList,
                              primary: false,
                              shrinkWrap: true,
                              padding: EdgeInsets.only(bottom: AppSpacing.xl),
                              children: [
                                if (showOverviewFilm)
                                  FilmControl(
                                    controlKey: FilmKey.exploreOverviewFilm,
                                    label: labels.text('overviewFilm'),
                                    onTap: state.playStatus.canStart
                                        ? () => action(FilmAction.playOverview)
                                        : null,
                                  ),
                                if (showOverviewFilm && groups.isNotEmpty)
                                  SizedBox(height: AppSpacing.xl),
                                for (final (index, group)
                                    in groups.indexed) ...[
                                  Text(
                                    group.text('title').toUpperCase(),
                                    key: index == 0
                                        ? FilmKey.exploreFirstGroupTitle
                                        : null,
                                    style: typography.text4Intrinsic.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.sm),
                                  for (final entry in group.objects('entries'))
                                    InkWell(
                                      key: FilmKey.readingEntry(
                                        entry.text('id'),
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                      onTap: () => action(
                                        FilmAction.reading,
                                        entry.text('id'),
                                      ),
                                      child: Ink(
                                        padding: EdgeInsets.all(AppSpacing.sm),
                                        decoration: BoxDecoration(
                                          color: selected == entry.text('id')
                                              ? const Color(0xFF303030)
                                              : null,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.sm,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    entry.text('title'),
                                                    style: typography
                                                        .text4Intrinsic
                                                        .copyWith(
                                                          color: const Color(
                                                            0xFFE1E1E1,
                                                          ),
                                                        ),
                                                  ),
                                                  if (entry
                                                      .text('description')
                                                      .isNotEmpty) ...[
                                                    SizedBox(
                                                      height: context.h(3),
                                                    ),
                                                    Text(
                                                      entry.text('description'),
                                                      maxLines: 3,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: typography
                                                          .text5Mono
                                                          .copyWith(
                                                            color: const Color(
                                                              0xCCFFFFFF,
                                                            ),
                                                          ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            if (selected == entry.text('id'))
                                              Icon(
                                                Icons.check,
                                                size: context.r(16),
                                                color: Colors.white,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  if (index < groups.length - 1)
                                    SizedBox(height: AppSpacing.xl),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
