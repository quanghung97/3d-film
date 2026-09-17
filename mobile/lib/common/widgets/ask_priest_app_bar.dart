import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// The Ask The Priest header, showing asks left from the app-wide auth state.
///
/// Every Ask surface shares this so the remaining count is read from one
/// server-authoritative snapshot instead of being restated per screen. The
/// count is display only — the send endpoint stays authoritative.
class AskPriestAppBar extends StatelessWidget {
  /// Creates the shared Ask header.
  const AskPriestAppBar({this.trailing, this.onBack, super.key});

  /// Optional action rendered at the trailing edge.
  final Widget? trailing;

  /// Overrides the default back navigation.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Rebuilds only when the quota itself changes, not on every auth emission.
    final quota = context.select(
      (AuthBloc bloc) => bloc.state.paymentState?.conversationQuota,
    );

    return AppBarWrapper(
      title: l10n.askPriestTitle,
      description: quota == null
          ? null
          : l10n.askPriestRemainingToday(quota.remaining, quota.limit),
      trailing: trailing,
      onBack: onBack,
    );
  }
}
