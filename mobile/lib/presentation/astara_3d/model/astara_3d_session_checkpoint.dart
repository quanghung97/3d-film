/// In-memory playback checkpoint for the current authenticated chart session.
final class Astara3dSessionCheckpoint {
  const Astara3dSessionCheckpoint({
    required this.identityVersion,
    required this.chartVersion,
    required this.positionMilliseconds,
    required this.isExploring,
    required this.selectedTargetId,
    this.selectedNakshatraParentSignId,
  });

  /// Hash of the complete authenticated chart identity.
  final String identityVersion;

  /// Hash of the normalized chart content and its checkpoint schema version.
  final String chartVersion;

  /// Film timeline position saved when the full-screen route closes.
  final int positionMilliseconds;

  /// Whether the scene was in Explore mode when the route closed.
  final bool isExploring;

  /// Last selected chart target, if the saved mode was Explore.
  final String? selectedTargetId;

  /// Sign focus that contained the selected Nakshatra when it was opened.
  final String? selectedNakshatraParentSignId;
}

/// Holds only the latest chart checkpoint for the current app-router session.
///
/// A mismatched identity or chart version drops the checkpoint so one account
/// or chart cannot restore another's scene state.
final class Astara3dSessionCheckpointStore {
  Astara3dSessionCheckpoint? _checkpoint;

  Astara3dSessionCheckpoint? restore({
    required String identityVersion,
    required String chartVersion,
  }) {
    final checkpoint = _checkpoint;
    if (checkpoint == null) return null;
    if (checkpoint.identityVersion != identityVersion ||
        checkpoint.chartVersion != chartVersion) {
      clear();
      return null;
    }
    return checkpoint;
  }

  void save(Astara3dSessionCheckpoint checkpoint) {
    _checkpoint = checkpoint;
  }

  void clear() {
    _checkpoint = null;
  }
}
