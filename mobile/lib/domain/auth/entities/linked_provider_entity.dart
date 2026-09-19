/// A social provider now attached to the signed-in account.
class LinkedProviderEntity {
  const LinkedProviderEntity({
    required this.provider,
    required this.providerUserId,
    required this.alreadyLinked,
  });

  /// `apple`, `google`, or `facebook`.
  final String provider;

  /// The provider's stable subject. Together with [provider] this is what the
  /// backend treats as the source of truth for "same account" — never email,
  /// because matching on email would let anyone controlling the same inbox at
  /// another provider take over a verified account.
  final String providerUserId;

  /// True when the identity was already attached, so nothing changed. Linking
  /// is idempotent, so this is an outcome rather than an error.
  final bool alreadyLinked;
}
