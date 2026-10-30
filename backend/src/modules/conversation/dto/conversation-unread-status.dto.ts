/** Aggregate unread state over the same recent history exposed by the list. */
export class ConversationUnreadStatusDto {
  /** Whether any eligible conversation's latest user turn has an unread completed reply. */
  hasUnreadReply!: boolean;
}
