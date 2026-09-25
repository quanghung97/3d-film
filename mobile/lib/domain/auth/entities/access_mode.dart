import 'package:json_annotation/json_annotation.dart';

/// Post-onboarding entry mode returned by the backend.
enum AccessMode {
  /// Journal-first mode before birth time rectification or when birth time is unknown.
  @JsonValue('journal')
  journal,

  /// Life Map mode after a verified birth time is available.
  @JsonValue('life_map')
  lifeMap,
}

extension AccessModeX on AccessMode {
  bool get isJournal => this == AccessMode.journal;
  bool get isLifeMap => this == AccessMode.lifeMap;
}
