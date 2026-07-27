/**
 * Wire payload for the `notification` SQS job — the "command" the producer dispatches and
 * the worker handler consumes (Laravel command-bus style). It carries everything the
 * handler needs to send FCM, so {@link SendNotificationJob} does NOT re-read the
 * notification/user rows: the producer resolves `lang` from `User.language` and passes the
 * i18n keys + args straight through.
 *
 * `notificationId` is a correlation id + the `@SqsJob({ uniqueBy })` advisory-lock key
 * ONLY — the handler ignores it for DB access.
 *
 * Declared as a type alias to an object literal (not a class/interface): SQS carries JSON
 * and `JobDispatcher.dispatch` takes `payload: Record<string, unknown>`. Only an object-
 * literal type satisfies that contract on both the producer (dispatch) and handler
 * (`SqsJobHandler.handle`) sides — a class instance or interface fails the index-signature
 * check. This matches the existing `handle(payload: { … })` pattern in the codebase.
 */
export type SendNotificationCommand = {
  /** Correlation id + `@SqsJob({ uniqueBy })` key. The handler does NOT load this row. */
  notificationId: string;
  userId: string;
  /** Resolved by the producer from `User.language`; the handler localizes with it. */
  lang: string;
  titleKey: string;
  bodyKey: string;
  args: Record<string, unknown>;
};
