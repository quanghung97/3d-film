#!/bin/bash
set -e

# maxReceiveCount for every queue's RedrivePolicy. MUST match the backend's
# SQS_MAX_RECEIVE_COUNT (SqsBootstrap rejects a job whose @SqsJob.tries exceeds
# it at boot). Sourced from the same env var so the two never drift; defaults
# to 3 when unset.
MAX_RECEIVE_COUNT="${SQS_MAX_RECEIVE_COUNT:-3}"

echo "Creating SQS queues (maxReceiveCount=$MAX_RECEIVE_COUNT)..."

# ── Helper: create main queue + DLQ pair ──────────────────────────────────
create_queue_pair() {
  local QUEUE_NAME="$1"
  local REGION="${2:-ap-southeast-1}"

  echo "  Setting up $QUEUE_NAME..."

  # Create DLQ first
  awslocal sqs create-queue \
    --queue-name "${QUEUE_NAME}-dlq" \
    --region "$REGION" > /dev/null

  DLQ_URL=$(awslocal sqs get-queue-url \
    --queue-name "${QUEUE_NAME}-dlq" \
    --region "$REGION" \
    --query QueueUrl --output text)

  DLQ_ARN=$(awslocal sqs get-queue-attributes \
    --queue-url "$DLQ_URL" \
    --attribute-names QueueArn \
    --region "$REGION" \
    --query Attributes.QueueArn --output text)

  # Create main queue with redrive policy → DLQ.
  # VisibilityTimeout must exceed a job's worst-case processing time, otherwise
  # SQS redelivers an in-flight message to another worker instance → duplicate
  # processing. It must also stay ABOVE the worker heartbeat lease
  # (HEARTBEAT_LEASE_SECONDS=60 in sqs-job-execution.ts): the worker renews
  # visibility by that lease, so VisibilityTimeout must be > 60 for the renewal
  # to land before expiry. 120s gives headroom over the 60s lease; raise per the
  # slowest handler's @SqsJob.timeout.
  awslocal sqs create-queue \
    --queue-name "$QUEUE_NAME" \
    --region "$REGION" \
    --attributes "{\"VisibilityTimeout\":\"120\",\"RedrivePolicy\":\"{\\\"deadLetterTargetArn\\\":\\\"$DLQ_ARN\\\",\\\"maxReceiveCount\\\":\\\"$MAX_RECEIVE_COUNT\\\"}\"}" > /dev/null

  echo "    $QUEUE_NAME + $QUEUE_NAME-dlq ready"
}

# ── Helper: create a FIFO main queue + FIFO DLQ pair ──────────────────────
# FIFO queues (name must end in .fifo) give strict per-MessageGroupId ordering.
# ContentBasedDeduplication lets SQS dedup on the message body; the producer also
# sends an explicit MessageDeduplicationId, so either path works.
create_fifo_queue_pair() {
  local BASE="$1"                      # base name WITHOUT the .fifo suffix
  local REGION="${2:-ap-southeast-1}"
  local QUEUE_NAME="${BASE}.fifo"
  local DLQ_NAME="${BASE}-dlq.fifo"

  echo "  Setting up $QUEUE_NAME (FIFO)..."

  awslocal sqs create-queue \
    --queue-name "$DLQ_NAME" \
    --region "$REGION" \
    --attributes '{"FifoQueue":"true"}' > /dev/null

  DLQ_URL=$(awslocal sqs get-queue-url \
    --queue-name "$DLQ_NAME" \
    --region "$REGION" \
    --query QueueUrl --output text)

  DLQ_ARN=$(awslocal sqs get-queue-attributes \
    --queue-url "$DLQ_URL" \
    --attribute-names QueueArn \
    --region "$REGION" \
    --query Attributes.QueueArn --output text)

  awslocal sqs create-queue \
    --queue-name "$QUEUE_NAME" \
    --region "$REGION" \
    --attributes "{\"FifoQueue\":\"true\",\"ContentBasedDeduplication\":\"true\",\"VisibilityTimeout\":\"120\",\"RedrivePolicy\":\"{\\\"deadLetterTargetArn\\\":\\\"$DLQ_ARN\\\",\\\"maxReceiveCount\\\":\\\"$MAX_RECEIVE_COUNT\\\"}\"}" > /dev/null

  echo "    $QUEUE_NAME + $DLQ_NAME ready"
}

# ── Priority lanes — Laravel/lumina-style queue model ──────────────────────
# Instead of one physical queue per job type, all job types share THREE lanes:
# jobs-high, jobs-normal, jobs-low. The producer picks the lane (QoS only); the
# job `type` lives in the message envelope. The worker drains high → normal →
# low in a single sequential loop (1 message/cycle), so high always preempts
# lower lanes (lumina workers/dispatcher.py + services/job_queue.py semantics).
# One shared DLQ redrive target for all three lanes.
create_lane_queue() {
  local LANE="$1"                      # high | normal | low
  local REGION="${2:-ap-southeast-1}"
  local QUEUE_NAME="jobs-${LANE}"

  echo "  Setting up lane queue ${QUEUE_NAME}..."

  # Main lane queue with redrive → the shared jobs-dlq. VisibilityTimeout 120s
  # stays above the worker heartbeat lease (HEARTBEAT_LEASE_SECONDS=60) so the
  # visibility renewal lands before expiry. See create_queue_pair for the same
  # reasoning.
  awslocal sqs create-queue \
    --queue-name "$QUEUE_NAME" \
    --region "$REGION" \
    --attributes "{\"VisibilityTimeout\":\"120\",\"RedrivePolicy\":\"{\\\"deadLetterTargetArn\\\":\\\"$JOBS_DLQ_ARN\\\",\\\"maxReceiveCount\\\":\\\"$MAX_RECEIVE_COUNT\\\"}\"}" > /dev/null

  echo "    $QUEUE_NAME → jobs-dlq ready"
}

# Create the single shared DLQ first (no redrive on the DLQ itself).
echo "Creating shared job DLQ..."
awslocal sqs create-queue \
  --queue-name "jobs-dlq" \
  --region "ap-southeast-1" > /dev/null
JOBS_DLQ_URL=$(awslocal sqs get-queue-url \
  --queue-name "jobs-dlq" \
  --region "ap-southeast-1" \
  --query QueueUrl --output text)
JOBS_DLQ_ARN=$(awslocal sqs get-queue-attributes \
  --queue-url "$JOBS_DLQ_URL" \
  --attribute-names QueueArn \
  --region "ap-southeast-1" \
  --query Attributes.QueueArn --output text)

create_lane_queue "high"
create_lane_queue "normal"
create_lane_queue "low"

# ── FIFO example: strict-ordered jobs (e.g. invoice-then-charge) ──────────
# Use from a job with @SqsJob({ queue: 'billing', fifoGroupBy: ['accountId'] })
# and SQS_QUEUE_URL_BILLING pointing at this .fifo URL.
# create_fifo_queue_pair "billing"

echo ""
echo "All queues:"
awslocal sqs list-queues --region ap-southeast-1
