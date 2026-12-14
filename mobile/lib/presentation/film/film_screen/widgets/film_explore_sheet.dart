import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_explore_reading_row.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// The Explore category sheet (Figma 3198:25471), populated by the live chart.
class FilmExploreSheet extends StatelessWidget {
  const FilmExploreSheet({
    required this.state,
    required this.action,
    super.key,
  });

  final FilmUiState state;
  final FilmCommand action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.textTheme.body;
    final groups = state.data.objects('groups').toList();
    final selected = state.data.object('reading').text('id');
    final count = groups.fold(
      0,
      (total, group) => total + group.objects('entries').length,
    );
    void close() => action(FilmAction.readings, false);

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: close,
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
                borderRadius: BorderRadius.circular(context.r(21.48)),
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        //* Explore Header Section: Live reading count and fixed close button.
                        Row(
                          spacing: AppSpacing.sm,
                          children: [
                            Expanded(
                              child: Text(
                                '${l10n.filmExploreMenu.toUpperCase()} ($count)',
                                style: typography.text3Intrinsic.medium
                                    .copyWith(color: const Color(0xFFEEEEEE)),
                              ),
                            ),
                            IconButton(
                              key: FilmKey.exploreClose,
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).closeButtonTooltip,
                              onPressed: close,
                              style: IconButton.styleFrom(
                                minimumSize: Size.square(context.r(24)),
                                padding: EdgeInsets.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon:
                                  const SvgGenImage(
                                    'assets/icons/account_dialog_close.svg',
                                  ).svg(
                                    width: context.r(24),
                                    height: context.r(24),
                                    excludeFromSemantics: true,
                                  ),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.xl),
                        //* Explore Categories Section: Individual chart readings by topic.
                        if (groups.isNotEmpty)
                          Flexible(
                            child: ListView(
                              key: FilmKey.exploreList,
                              primary: false,
                              shrinkWrap: true,
                              padding: EdgeInsets.only(bottom: AppSpacing.xl),
                              children: [
                                for (final (index, group)
                                    in groups.indexed) ...[
                                  if (index > 0)
                                    SizedBox(height: AppSpacing.xl),
                                  Text(
                                    group.text('title').toUpperCase(),
                                    key: index == 0
                                        ? FilmKey.exploreFirstGroupTitle
                                        : null,
                                    style: typography.text4Intrinsic.copyWith(
                                      color: context.appColors.text.base.white,
                                    ),
                                  ),
                                  for (final entry in group.objects(
                                    'entries',
                                  )) ...[
                                    SizedBox(height: AppSpacing.lg),
                                    FilmExploreReadingRow(
                                      id: entry.text('id'),
                                      title: entry.text('title'),
                                      description: entry.text('description'),
                                      selected: selected == entry.text('id'),
                                      onTap: () => action(
                                        FilmAction.reading,
                                        entry.text('id'),
                                      ),
                                    ),
                                  ],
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
