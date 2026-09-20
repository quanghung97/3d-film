/// Which side of the conversation a message bubble belongs to, and which
/// edge it aligns to.
enum AppMessageBubbleAlignment {
  /// The Priest's replies: leading edge, flat top-left corner.
  assistant,

  /// The user's replies: trailing edge, flat top-right corner.
  user,
}
