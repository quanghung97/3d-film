/// Accesses the current user's in-app notification metadata.
abstract interface class INotificationRepository {
  /// Returns the number of sent notifications not yet marked as read.
  Future<int> getUnreadCount();
}
