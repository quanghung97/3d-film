import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_locked_prompt.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Never mounts [child], the journal content, until the PIN route grants the
/// Journal sub-tab access.
class JournalShellScreen extends StatelessWidget {
  const JournalShellScreen({
    required this.child,
    required this.authorized,
    required this.concealed,
    required this.hasLoaded,
    this.onUnlock,
    super.key,
  });

  /// The journal content, mounted only once a visit is authorized and kept
  /// mounted, blurred and inert, while it is concealed.
  final Widget child;

  final bool authorized;
  final bool concealed;
  final bool hasLoaded;

  /// Reopens the PIN popup after it was dismissed without unlocking. Null
  /// while the gate is still resolving, which is what separates "working on
  /// it" from "waiting for the user to act".
  final VoidCallback? onUnlock;

  @override
  Widget build(BuildContext context) {
    if (!hasLoaded) {
      // Dismissed before anything was loaded: explain the empty tab and offer
      // the way back in, over inert placeholders. Without `onUnlock` the gate
      // is still in flight, so this stays a bare placeholder.
      if (onUnlock case final unlock?) {
        return JournalLockedPrompt(onUnlock: unlock);
      }
      return const SizedBox.expand(key: NavJournalKey.shellLoading);
    }
    final hidden = !authorized || concealed;
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          enabled: hidden,
          imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: IgnorePointer(
            ignoring: hidden,
            child: ExcludeSemantics(excluding: hidden, child: child),
          ),
        ),
        if (onUnlock case final unlock?)
          Positioned.fill(child: JournalLockedPrompt(onUnlock: unlock)),
      ],
    );
  }
}
