import 'dart:async';

/// Serializes an owner-scoped cache's writes with its clear.
///
/// A write is judged against the epoch captured when it was requested.
/// [clear] bumps the epoch before it is queued, so every write requested
/// earlier (even for the same owner who signs in again) is dropped, and the
/// clear itself runs only after the write already in flight has drained.
final class OwnerWriteFence {
  final _epochs = <String, int>{};
  Future<void> _tail = Future<void>.value();

  /// Runs [action] unless [ownerUserId] was cleared after this call.
  Future<void> write(String ownerUserId, Future<void> Function() action) {
    final epoch = _epochs[ownerUserId] ?? 0;
    return _enqueue(() async {
      if ((_epochs[ownerUserId] ?? 0) != epoch) return;
      await action();
    });
  }

  /// Fences earlier writes, then runs [action] after in-flight ones drain.
  Future<void> clear(String ownerUserId, Future<void> Function() action) {
    _epochs[ownerUserId] = (_epochs[ownerUserId] ?? 0) + 1;
    return _enqueue(action);
  }

  Future<void> _enqueue(Future<void> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
