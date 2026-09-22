import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/journal_list_screen.dart';

/// In-tab content for Flow G (Q-8: PIN screens never render inline — they are
/// the full-screen pushed `Routes.journalPin`, not tab content).
///
/// The gate is resolved *before* this tab opens, by `HomePageView`: tapping
/// Nhật ký probes the session and only selects the page once it comes back
/// unlocked. So there is nothing to gate here — by the time this builds, the
/// session is good and the list can simply render.
///
/// A session can still re-lock while the user is reading (the sliding
/// 15-minute window). That case belongs to [JournalListScreen], which is the
/// only widget that sees the refusal, and it pushes the PIN route itself.
class JournalShellScreen extends StatelessWidget {
  const JournalShellScreen({required this.goToPreviousPage, super.key});

  /// Leaves the tab when the gate reports a session this screen cannot
  /// recover on its own.
  final VoidCallback goToPreviousPage;

  @override
  Widget build(BuildContext context) {
    return BlocListener<JournalGateBloc, JournalGateState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) {
        // Reached only if the session drops out from under an open tab —
        // `HomePageView` never opens it locked. Leaving beats rendering a
        // journal the user is no longer allowed to read.
        if (state is JournalGateLocked || state is JournalGateNetworkError) {
          goToPreviousPage();
        }
      },
      child: const JournalListScreen(),
    );
  }
}
