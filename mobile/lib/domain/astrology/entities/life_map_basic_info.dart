import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';

/// Localized name and meaning of one house or planet.
final class LifeMapBasicInfo<T> {
  const LifeMapBasicInfo({
    required this.id,
    required this.name,
    required this.meaning,
  });

  /// Canonical identity of the item.
  final T id;

  /// Localized display name.
  final String name;

  /// Localized explanatory prose.
  final String meaning;
}

/// A full catalog of [LifeMapBasicInfo] for one mode and language.
final class LifeMapBasicInfoCatalog<T> {
  const LifeMapBasicInfoCatalog({
    required this.mode,
    required this.language,
    required this.items,
  });

  /// Astrology system the texts describe.
  final AstrologyMode mode;

  /// Language code the backend actually served (`en` or `vi`).
  final String language;

  /// Known entries only; entries with unrecognised ids are dropped.
  final List<LifeMapBasicInfo<T>> items;
}
