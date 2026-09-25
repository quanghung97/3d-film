import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What the Journal tab is currently showing.
enum JournalTabPhase {
  /// Nothing has been unlocked yet this session — the tab renders a bare
  /// placeholder while the gate resolves. No journal content is built.
  idle,

  /// The PIN popup was dismissed without unlocking. The tab explains itself
  /// and offers the way back in, over inert placeholders.
  dismissed,

  /// Unlocked and readable.
  unlocked,

  /// Content was loaded earlier this visit but is withheld right now — the
  /// user left the tab, the app went to the background, or the server refused
  /// mid-visit. The loaded content stays mounted behind the blur.
  concealed,
}

/// Gate state for the Journal tab.
///
/// This lives in a cubit rather than in `HomePageView`'s `State` so the tab's
/// visibility rules are one testable object instead of a handful of booleans
/// mutated from async callbacks — and so a late callback from a superseded
/// visit cannot quietly flip the UI (see [visit]).
@immutable
class JournalTabState {
  const JournalTabState({
    this.phase = JournalTabPhase.idle,
    this.hasLoaded = false,
    this.visit = 0,
  });

  final JournalTabPhase phase;

  /// Whether journal content has been built at least once this session.
  /// Separate from [phase] because concealment keeps already-loaded content
  /// mounted, while a first, never-unlocked visit has nothing to conceal.
  final bool hasLoaded;

  /// Monotonic id of the current entry into the tab. Async work captures it
  /// and compares before applying, so a popup result or probe response
  /// belonging to an abandoned visit is discarded rather than applied.
  final int visit;

  bool get authorized => phase == JournalTabPhase.unlocked;
  bool get concealed =>
      phase == JournalTabPhase.concealed || phase == JournalTabPhase.dismissed;
  bool get dismissed => phase == JournalTabPhase.dismissed;

  JournalTabState copyWith({
    JournalTabPhase? phase,
    bool? hasLoaded,
    int? visit,
  }) => JournalTabState(
    phase: phase ?? this.phase,
    hasLoaded: hasLoaded ?? this.hasLoaded,
    visit: visit ?? this.visit,
  );

  @override
  bool operator ==(Object other) =>
      other is JournalTabState &&
      other.phase == phase &&
      other.hasLoaded == hasLoaded &&
      other.visit == visit;

  @override
  int get hashCode => Object.hash(phase, hasLoaded, visit);
}

class JournalTabCubit extends Cubit<JournalTabState> {
  JournalTabCubit() : super(const JournalTabState());

  /// Starts a new visit: conceals immediately and bumps [JournalTabState.visit]
  /// so anything still in flight from the previous one is ignored.
  int entered() {
    final visit = state.visit + 1;
    emit(state.copyWith(phase: JournalTabPhase.idle, visit: visit));
    return visit;
  }

  /// The PIN was accepted for [visit]; content may now be built.
  void unlocked(int visit) {
    if (visit != state.visit) return;
    emit(state.copyWith(phase: JournalTabPhase.unlocked, hasLoaded: true));
  }

  /// The popup closed for [visit] without unlocking.
  void dismissed(int visit) {
    if (visit != state.visit) return;
    emit(state.copyWith(phase: JournalTabPhase.dismissed));
  }

  /// Withholds content without ending the visit — backgrounding, or a refusal
  /// the user still has to answer. Keeps [JournalTabState.hasLoaded].
  void concealed() {
    if (state.phase == JournalTabPhase.concealed) return;
    emit(state.copyWith(phase: JournalTabPhase.concealed));
  }

  /// Leaves the tab: conceals and invalidates the visit so a late unlock
  /// cannot re-open content the user has navigated away from.
  int left() {
    final visit = state.visit + 1;
    emit(state.copyWith(phase: JournalTabPhase.concealed, visit: visit));
    return visit;
  }
}
