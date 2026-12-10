import 'package:astara/common/widgets/app_dialog_bg.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:astara/shared/utils/app_utils.dart';
import 'package:flutter/material.dart';

class FilmCreditsSheet extends StatelessWidget {
  const FilmCreditsSheet({required this.entries, super.key});
  final List<FilmUiData> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Stack(
      children: [
        const Positioned.fill(child: AppDialogBg(isSynastry: true)),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .6,
          ),
          child: SafeArea(
            top: false,
            child: ListView(
              key: FilmKey.creditsList,
              primary: false,
              shrinkWrap: true,
              padding: EdgeInsets.all(AppSpacing.xl),
              children: [
                Text(
                  l10n.filmImageInformation,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                for (final entry in entries)
                  ListTile(
                    title: Text(entry.text('title')),
                    subtitle: Text(
                      [
                        entry.text('creator'),
                        entry.text('license'),
                        entry.text('note'),
                      ].where((part) => part.isNotEmpty).join(' · '),
                    ),
                    onTap: () => AppUtils.openUrl(entry.text('sourceUrl')),
                    trailing: IconButton(
                      tooltip: entry.text('license'),
                      onPressed: () =>
                          AppUtils.openUrl(entry.text('licenseUrl')),
                      icon: const Icon(Icons.open_in_new),
                    ),
                  ),
                TextButton(
                  key: FilmKey.creditsClose,
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.filmVoiceClose),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
