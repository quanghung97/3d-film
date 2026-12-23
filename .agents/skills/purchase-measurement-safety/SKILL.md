---
name: purchase-measurement-safety
description: Mandatory for any purchase, subscription, trial, revenue, advertising attribution, or new analytics integration. Require provider-verified transaction environment and route sandbox events without monetary fields; keep entitlement independent.
---

Read [purchase sandbox revenue requirements](references/purchase-sandbox-revenue.md) before planning or changing affected code. Follow the owning backend/mobile instructions and API contract skill for cross-boundary changes.

Astara's contract is `POST /payments/verify` and `/payments/restore`: optional proof-specific `verifiedPurchaseEnvironment` and `verifiedPurchaseEventId` alongside the authoritative snapshot. Do not infer environment from deployment or app flavor. Verify the exact proof through the existing Apple signed-data verifier or Google subscriptionsv2 response. Preserve the lineage replay hash and entitlement behavior. Unknown/conflicting metadata does not authorize measurement. Older Apple responses may use only the exact successfully verified JWS with a matching active period; opaque Google tokens never determine environment.

`PaywallBloc` owns conversion routing; the typed analytics and ad SDK boundaries must reject incompatible classifications. Use existing persistent dedupe markers, separate sandbox custom events, and no financial fields. Do not turn restores, unknown trial state, or mismatched subscriptions into conversions. Firebase automatic test filtering remains in place, and keep Meta/TikTok automatic IAP tracking disabled where supported. Review any provider dashboard import or conversion schema; do not deploy or modify external dashboards without authorization.

Verify provider adapter, claim response, repository, purchase journey and exact SDK payload tests for production, sandbox, trial, unknown, conflicts, duplicates, restores and consent. Update the contract and existing feature flow docs. Report actual checks and unverified dashboard/device rollout steps.
