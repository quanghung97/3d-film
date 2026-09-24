import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/journal_list_screen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Never constructs the journal list until the PIN route grants this tab access.
class JournalShellScreen extends StatelessWidget {
  const JournalShellScreen({
    required this.authorized,
    required this.concealed,
    required this.hasLoaded,
    super.key,
  });

  final bool authorized;
  final bool concealed;
  final bool hasLoaded;

  @override
  Widget build(BuildContext context) {
    if (!hasLoaded) {
      return const SizedBox.expand(key: NavJournalKey.shellLoading);
    }
    const list = JournalListScreen();
    if (authorized && !concealed) return list;
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: const IgnorePointer(
            child: ExcludeSemantics(child: list),
          ),
        ),
        const Positioned.fill(child: ColoredBox(color: Color(0xCC000000))),
      ],
    );
  }
}
