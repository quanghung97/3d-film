/** Response DTO for the header's in-app unread notification badge. */
export class NotificationBadgeDto {
  /** Number of SENT notifications with no read timestamp for the current user. */
  unread_count!: number;
}
