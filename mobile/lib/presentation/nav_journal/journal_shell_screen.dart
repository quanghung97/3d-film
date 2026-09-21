import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/journal_list_screen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// In-tab shell for Flow G (Q-8: PIN screens never render inline — they are
/// the full-screen pushed `Routes.journalPin`, not tab content). Reads the
/// [JournalGateBloc] provided by the Home `ShellRoute` (shared with the tab's
/// re-check on return, see `HomePageView._onPageChanged`) and renders the
/// journal list once unlocked, pushing to the PIN gate otherwise.
class JournalShellScreen extends StatefulWidget {
  const JournalShellScreen({super.key});

  @override
  State<JournalShellScreen> createState() => _JournalShellScreenState();
}

class _JournalShellScreenState extends State<JournalShellScreen> {
  bool _pinRouteOpen = false;

  @override
  void initState() {
    super.initState();
    // The bloc lives on the Home ShellRoute and probes when that shell is
    // built, but this tab mounts later — often after the gate has already
    // settled. A BlocConsumer listener only fires on transitions it was
    // subscribed for, so relying on it alone leaves the tab on its spinner
    // forever whenever the gate resolved first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<JournalGateBloc>().state;
      if (state is JournalGateUnlocked || state is JournalGateChecking) return;
      _openPinGate(context);
    });
  }

  Future<void> _openPinGate(BuildContext context) async {
    if (_pinRouteOpen) return;
    _pinRouteOpen = true;
    await context.push(Routes.journalPin);
    _pinRouteOpen = false;
    if (!context.mounted) return;
    // The pushed route resolves the gate through its own `JournalGateBloc`
    // instance, so this one has to re-probe to learn whether the session is
    // now unlocked.
    context.read<JournalGateBloc>().add(const JournalGateEvent.started());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JournalGateBloc, JournalGateState>(
      listener: (context, state) {
        if (state is JournalGateUnlocked || state is JournalGateChecking) {
          return;
        }
        _openPinGate(context);
      },
      builder: (context, state) {
        if (state is JournalGateUnlocked) {
          return BlocProvider<JournalListBloc>(
            create: (_) => sl<JournalListBloc>(),
            child: const JournalListScreen(),
          );
        }
        return const Center(
          key: NavJournalKey.shellLoading,
          child: AppCircularProgress(size: 28),
        );
      },
    );
  }
}
