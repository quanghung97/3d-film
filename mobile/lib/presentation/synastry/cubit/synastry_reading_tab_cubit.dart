import 'package:flutter_bloc/flutter_bloc.dart';

/// Which tab the opened reading is showing (F-07a overview vs F-07b score).
enum SynastryReadingTab {
  /// `431:8136` — highlights, analysis cards and the narrative.
  overview,

  /// `461:9427` — the Ashta Koota panel and the dasha timeline.
  score,
}

/// The selected tab on [SynastryReadingScreen].
///
/// Purely local selection, but it lives in a cubit rather than the screen's
/// `State` so the screen stays stateless and the selection is one testable
/// object — the same treatment `JournalTabCubit` gives the Journal tab.
class SynastryReadingTabCubit extends Cubit<SynastryReadingTab> {
  SynastryReadingTabCubit() : super(SynastryReadingTab.overview);

  /// Selects the tab at [index] in the segmented control's own order
  /// (0 = overview, 1 = score). An out-of-range index is ignored rather than
  /// throwing: the control is the only caller and cannot produce one, so a
  /// stray value means a future tab that this cubit does not model yet.
  void selectIndex(int index) {
    if (index < 0 || index >= SynastryReadingTab.values.length) return;
    emit(SynastryReadingTab.values[index]);
  }
}
