/// Owner-scoped cleanup boundary for the durable Life Map chart cache.
abstract interface class ILifeMapChartCache {
  /// Removes this owner's chart, minor periods, and encryption key.
  Future<void> clearOwner({required String ownerUserId});
}
