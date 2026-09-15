/** Lifecycle shared by user messages and assistant generations. */
export enum AskMessageStatus {
  QUEUED = 'queued',
  GENERATING = 'generating',
  COMPLETED = 'completed',
  FAILED = 'failed',
}
