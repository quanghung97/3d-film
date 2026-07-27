---
name: backend-service-responsibility
description: Use when adding or growing a service under backend/src/ — deciding whether logic goes in one service or several, adding a method to an existing service, or being told to "put all the X stuff in one XService". Covers the single-responsibility rule for services, the reason-to-change litmus test, the facade pattern for "callers want one injectable", and how to avoid both god services and over-fragmentation.
metadata:
  type: technique
---

# Backend Service Responsibility

A service owns **one reason to change**. A "god service" is one `@Injectable()`
class that accretes several unrelated concerns (CRUD + email + payments + report

- audit) until it is the file everyone edits, nobody can hold in their head, and
  no test can exercise without mocking the world.

This is a **discipline skill** — the litmus test below is a check you run before
you write or grow a service, not a style preference. Folder layout is owned by
`backend-module-conventions`; query shape by `backend-database-access`. This skill
owns **what belongs in one service vs. several**.

## When to Use

- Designing the service layer for a new feature module
- Adding a method to an existing service (does it belong here, or in a new one?)
- A service is being asked to send email, call a payment/Stripe/Twilio/FCM/S3 API,
  render templates, write an audit/history row, AND do its core job
- Someone (lead, teammate, ticket) says **"just put all the X stuff in one XService"**
- A service file is growing past a few cohesive operations

## The Core Rule

**Split by _reason to change_, not by _domain noun_.**

"It's all about the user" / "it's all auth-related" groups by the noun. That is
not single responsibility. The real axis is: _what would force you to edit this
file?_ Password hashing changes when bcrypt/cost changes. JWT changes when the
token contract changes. Email changes when the SMTP provider changes. Three
different reasons → three services — **even though all three are "security" or
"auth"**.

This repo already proves it: `HashService` (bcrypt only) and `TokenService` (JWT
only) are **separate** `@Injectable()`s in `src/common/security/services/`,
despite both being "security". `PayrollService` does one aggregation and injects
only `EntityManager`. Match that granularity.

## Litmus Test — a service is doing too much if ANY is true

- You describe it with **"and"** ("handles users **and** billing **and** email").
- It injects **unrelated infrastructure** — e.g. an ORM **and** `nodemailer`
  **and** the Stripe SDK **and** an S3 client in one constructor.
- It has **2+ groups of methods that never call each other** (no shared private
  state or helpers between the groups).
- **Two different reasons** would force an edit to the same file (a Stripe API bump
  and a CSV-format tweak both land here).
- A **unit test** for one method must mock dependencies that have nothing to do
  with that method (testing `create()` forces you to stub Twilio).
- Private helpers like `sendMail()`, `signJwt()`, `callStripe()` are living
  **inside a feature service** instead of behind their own collaborator.

If any is true: extract the concern into its own service and inject it.

## "Callers want ONE injectable" → use a facade, not a god class

This is the trap. "One dependency to wire" is a real, valid request — but it is a
**module-export / facade** requirement, **not** a "one class does everything"
mandate. You satisfy it by exporting **one** orchestrating service that **injects
the focused collaborators**:

```ts
// auth.module.ts exports ONLY AuthService — callers wire one dependency.
@Injectable()
export class AuthService {
  constructor(
    private readonly hash: HashService, // existing @common collaborator
    private readonly tokens: TokenService, // existing @common collaborator
    private readonly mail: MailService, // focused: SMTP delivery
    private readonly otp: OtpService, // focused: OTP lifecycle
    private readonly audit: AuditLogService, // focused: audit rows
  ) {}

  async login(dto: LoginDto): Promise<{ accessToken: string }> {
    // AuthService ORCHESTRATES; it does not hash/sign/send/log itself.
    const user = await this.verify(dto);
    await this.audit.record('login', user.id);
    return { accessToken: this.tokens.generateToken(toPayload(user)) };
  }
}
```

The orchestrator's single responsibility is **the auth use-case flow**. Its reason
to change is "the auth flow changed" — not "bcrypt was upgraded" or "we switched
SMTP host". Those land in the collaborators. Callers still inject exactly one thing.

**A private `sendMail()` / `signJwt()` / `callStripe()` inside the facade is the
tell that you collapsed a collaborator into the god class.** Move it out.

## Don't over-correct into fragmentation

Single responsibility is **not** one-method-per-service. Keep operations in the
same service when they **share a dependency and change for the same reason**:

- A 5-method CRUD service (`create/findById/findAll/update/remove`) over one table
  is **one** responsibility — they share the `EntityManager` and the table's shape,
  and change together. Do **not** split into `CreateUserService`,
  `UpdateUserService`, …
- A `private to<Entity>Dto()` mapper stays in the service that owns the entity.

```mermaid
flowchart TD
    q{New logic to place}
    same{"Same reason to change AND
    same core dependency as
    an existing service?"}
    infra{"Brings its own external IO?
    (SMTP / Stripe / S3 / Twilio / FCM)"}
    keep[Add it to that service]
    extract[New focused service; inject it]
    facade["Expose one facade if callers
    want a single injectable"]

    q --> same
    same -->|yes| keep
    same -->|no| infra
    infra -->|yes| extract
    infra -->|no| extract
    extract --> facade
```

## Rationalizations — and the reality

| Rationalization                                                           | Reality                                                                                                                                                                                        |
| ------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| "The lead/team said put it all in one service"                            | Authority doesn't change the cost. Give them the single _injectable_ they want via a facade + collaborators — not a single _class_ doing five jobs. State the tradeoff and deliver the facade. |
| "It's all about the user / all auth-related"                              | Domain noun ≠ single responsibility. `HashService` and `TokenService` are both "security" yet separate. Split by reason-to-change.                                                             |
| "It's just one more method on a class that already has the collaborators" | That is exactly how every god class grew. One method is the _cheapest_ moment to extract, not the excuse to merge.                                                                             |
| "Splitting means more files to jump between"                              | You rarely open them together — they change for different reasons. Separation is the feature, not the cost.                                                                                    |
| "Callers want a single dependency"                                        | Facade requirement. Export one service that injects the rest.                                                                                                                                  |
| "It's late / ship fast"                                                   | A focused service is the same effort to write and cheaper to test. The god class taxes the _next_ change.                                                                                      |
| "These methods are cohesive — same noun"                                  | Cohesion = same reason to change, not same noun. Re-run the litmus test.                                                                                                                       |

## Red Flags — STOP and split

- "Put **all** the X stuff in one XService."
- A service constructor injects **3+ unrelated** infra clients (ORM + SMTP + Stripe + S3).
- Private helpers `sendMail` / `signJwt` / `callStripe` / `uploadToS3` inside a feature service.
- Method groups in one class that never call each other.
- A unit test mocking dependencies unrelated to the method under test.
- You used **"and"** to describe the class.

All mean: extract by reason-to-change; expose one facade if callers need one injectable.

## Common Mistakes

| Mistake                                                                             | Fix                                                                                                                                              |
| ----------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| One `AuthService` that hashes, signs, sends SMTP, does OTP, writes audit            | Facade `AuthService` injecting `HashService`/`TokenService`/`MailService`/`OtpService`/`AuditLogService`                                         |
| `UserService` that also does S3 upload, Stripe billing, CSV export, welcome email   | `UserService` (persistence) + `UserAvatarService` / `UserBillingService` / `UserReportService` / `UserNotificationService`                       |
| Adding `refund` (gateway + restock + email + ledger) to a 600-line `OrderService`   | New `RefundService` in the same module, injecting the collaborators it needs                                                                     |
| `NotificationService` that talks SMTP + Twilio + FCM + renders + throttles directly | Facade over a `NotificationChannel` interface (`EmailChannel`/`SmsChannel`/`PushChannel`) + `TemplateService`/`ThrottleService`/`HistoryService` |
| Splitting CRUD into one service per method                                          | Keep cohesive same-table CRUD in one service                                                                                                     |

## Cross-References

- Folder layout / where service files live → `backend-module-conventions`.
- Shared cross-cutting services (`SecurityModule`, `HashService`, `TokenService`) →
  `backend-common-conventions`.
- Query shape inside a service method (N+1, projection, atomic writes) → `backend-database-access`.
- Unit-testing each focused service in isolation (mock the injected collaborator) →
  `backend-testing-conventions`.
