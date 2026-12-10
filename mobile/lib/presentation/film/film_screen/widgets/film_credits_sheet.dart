import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/shared/utils/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class FilmCreditsSheet extends StatelessWidget {
  const FilmCreditsSheet({required this.entries, super.key});
  final List<FilmUiData> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.textTheme.body;
    final colors = context.appColors.text.base;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.w(560),
          maxHeight: MediaQuery.sizeOf(context).height * .7,
        ),
        child: Material(
          color: const Color(0xFF161616),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            minimum: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.filmImageInformation,
                        key: FilmKey.creditsTitle,
                        style: text.text3Intrinsic.medium.copyWith(
                          color: colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      key: FilmKey.creditsClose,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: () => Navigator.of(context).pop(),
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
                if (entries.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.md),
                  Flexible(
                    child: ListView.separated(
                      key: FilmKey.creditsList,
                      primary: false,
                      shrinkWrap: true,
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => Divider(
                        height: AppSpacing.md,
                        color: colors.white.withValues(alpha: 0.16),
                      ),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final source = entry.text('sourceUrl');
                        final license = entry.text('license');
                        final licenseUrl = entry.text('licenseUrl');
                        final description = [
                          entry.text('creator'),
                          license,
                          entry.text('note'),
                        ].where((part) => part.isNotEmpty).join(' · ');
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            entry.text('title'),
                            style: text.text4Intrinsic.copyWith(
                              color: colors.white,
                            ),
                          ),
                          subtitle: description.isEmpty
                              ? null
                              : Text(
                                  description,
                                  style: text.text5Mono.copyWith(
                                    color: colors.whiteSecondary,
                                  ),
                                ),
                          onTap: source.isEmpty
                              ? null
                              : () => AppUtils.openUrl(source),
                          trailing: licenseUrl.isEmpty
                              ? null
                              : SizedBox.square(
                                  dimension: context.r(32),
                                  child: FilmControl(
                                    header: true,
                                    bare: true,
                                    icon: Icons.open_in_new,
                                    tooltip: license.isEmpty
                                        ? l10n.filmImageInformation
                                        : license,
                                    onTap: () => AppUtils.openUrl(licenseUrl),
                                  ),
                                ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
