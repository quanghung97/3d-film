import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/profile_list/synastry_profile_list.dart';

/// Saved profiles and the link to the letters inbox on the overview.
class SynastryOverviewProfileSection extends StatelessWidget {
  const SynastryOverviewProfileSection({
    required this.state,
    required this.onSelect,
    super.key,
  });

  final SynastryWorkflowState state;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SynastryProfileList(state: state, onSelect: onSelect),
        AppButton(
          label: l10n.bottomNavSynastry,
          buttonKey: SynastryKey.lettersButton,
          variant: AppButtonVariant.link,
          onPressed: () => context.push(Routes.synastryLetters),
        ),
      ],
    );
  }
}
