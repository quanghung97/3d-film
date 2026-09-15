/** Lifecycle shared by user messages and assistant generations. */
export enum MessageStatus {
  QUEUED = 'queued',
  GENERATING = 'generating',
  COMPLETED = 'completed',
  FAILED = 'failed',
}
