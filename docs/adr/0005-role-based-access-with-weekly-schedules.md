# ADR-0005: Role-based access with weekly schedules

- **Status:** Accepted
- **Date:** 2026-10-07

## Context

A contract (e.g. a residential building) is divided into units (apartments). Each unit has people with different needs:

- **Primary** residents must always be able to enter and exit.
- **Secondary** members (relatives, tenants) and **employees** (housekeepers, caretakers) usually have unrestricted access, but administrators sometimes need to limit them to specific days and hours.

The rules must be easy to manage from a CMS, cheap to evaluate on every open, and simple enough to be implemented identically in the **backend** (remote opens) and the **mobile app** (BLE opens, see [ADR-0004](0004-ble-challenge-response.md)).

Options considered:

| Option | Pros | Cons |
|---|---|---|
| Generic RBAC/ABAC policy engine | Very flexible | Overkill; hard to explain in a CMS; must be reimplemented in the app |
| Cron-like expressions per member | Compact | Hard for admins to edit; needs a parser in both backend and app |
| **Fixed roles + weekly rules (day, start, end)** | Matches how admins think; trivial to evaluate anywhere | Can't express exceptions (holidays, one-off dates) |

## Decision

- Three roles on the **membership** (user ↔ unit): `primary`, `secondary`, `employee`.
- `primary` is always allowed while the membership is active.
- `secondary` and `employee` have a `schedule_mode`:
  - `always` (default): no time restriction.
  - `scheduled`: one or more **schedule rules** `{day_of_week, start_minute, end_minute}`, where `day_of_week` is a named enum (`monday` … `sunday`) and times are minutes since local midnight (e.g. 08:30 = 510); access is allowed if any rule matches.
- `schedule_mode` is never null. "Always" is a **mode**, not a special day value, so a rule never has an ambiguous meaning.
- Evaluation **fails closed**: an unexpected role or schedule mode denies access.
- Rules are evaluated in the **contract's time zone**.
- Ranges crossing midnight are split into two rules; `end_minute > start_minute` is enforced by a database constraint. Minutes are used instead of a SQL `time` type because Prisma maps `time` columns to JavaScript `Date` objects with a dummy date (1970-01-01), which is awkward to work with and turns 24:00 into 00:00 of the next day.
- Any membership can be **suspended** without deleting it, preserving history.
- **Gates and services are allow-by-default with deny lists.** Restrictions can be set at **contract**, **unit** or **membership** level, for gates and for services (`remote_open`, `ble_open`). Restrictions apply to all roles, including primary.
- **The most restrictive level wins:** a restriction at any level denies, and lower levels can't override higher ones. This keeps the rules explainable ("why can't I open?" always has one answer) and avoids precedence logic in both the backend and the app.

## Consequences

- ✅ The CMS can show schedules as a simple weekly table.
- ✅ The same rules run in the backend (TypeScript) and the app (Dart), and can be tested with the same cases.
- ✅ Deny list matches the common case: most members use every gate, so admins only configure the exceptions.
- ✅ Building-wide decisions (e.g. disabling remote opening for a whole contract) are one row, not one per member.
- ❌ No exceptions below a restriction (e.g. "no remote opening in the building except unit 101"). If needed later, an explicit `allow` rule type with clear precedence would have to be added.
- ❌ With a deny list, a **new gate** added to a contract is immediately usable by every member. Admins must add restrictions right after creating a gate if some members shouldn't use it; the CMS should warn about this.
- ❌ No date exceptions (holidays, vacations) or one-off visitor passes; these would need a new rule type later.
- ❌ Splitting overnight ranges is a CMS concern: the UI must let admins enter "22:00–06:00" and store two rules.
