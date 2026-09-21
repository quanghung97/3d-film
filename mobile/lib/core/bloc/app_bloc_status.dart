/// Shared async phase for single-class bloc states.
///
/// A complex bloc (many fields tracked together, frequent partial `emit`s)
/// carries one of these on a `status` field instead of inventing a per-feature
/// status enum. Branch via the [AppBlocStatusX] extension.
enum AppBlocStatus { initial, loading, refreshing, success, failure }

/// Convenience predicates for [AppBlocStatus].
extension AppBlocStatusX on AppBlocStatus {
  bool get isInitial => this == AppBlocStatus.initial;
  bool get isLoading => this == AppBlocStatus.loading;
  bool get isRefreshing => this == AppBlocStatus.refreshing;
  bool get isSuccess => this == AppBlocStatus.success;
  bool get isFailure => this == AppBlocStatus.failure;
}
