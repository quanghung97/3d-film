/** Response DTO for the authenticated user's app-level push preference. */
export class NotificationPreferencesDto {
  /** Whether the backend may send FCM pushes for this account. */
  push_notifications_enabled!: boolean;
}
