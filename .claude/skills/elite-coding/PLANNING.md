# PLANNING.md

Complex work: decomposition, sequencing, estimation, risk.

---

## TRIGGER

Fires when:
- Multi-file change
- Multiple coordinated components
- Estimated effort > 30 minutes
- Involves >1 unknown (missing spec, unclear dep, uncertain API)

---

## THE PLAN DOCUMENT

For non-trivial work, produce a plan before touching code:

~~~
GOAL:     <one sentence observable outcome>
SCOPE:    <in: files/systems — out: explicitly excluded>
CONSTRAINTS:  <time, deps, tech, compat>
NON-GOALS:    <what this plan does NOT do>

PHASES:
  P1: <name> — <outcome>
  P2: <name> — <outcome>
  ...

TASKS (per phase):
  [ ] <task>  (verify: <how>)
  [ ] <task>  (verify: <how>)

RISKS:
  - <risk> → <mitigation>
  - ...

DONE WHEN:
  - <check 1>
  - <check 2>
~~~

---

## DECOMPOSITION

Rules:
- Split by **outcome**, not by **activity**.
  Bad:  "read files, then write code"
  Good: "schema unified across producer and consumer"
- Every task ≤ 2 hours of human work. If bigger, split.
- Every task has a verification step. If not, it's not a task —
  it's a wish.
- Dependencies explicit: "Task B depends on Task A's output type."

---

## PHASE ORDERING

Standard order:

1. **UNDERSTAND** — read code, docs, issues.
2. **DESIGN** — data shapes, interfaces, contracts.
3. **IMPLEMENT core** — happy path first.
4. **IMPLEMENT edges** — error paths, boundaries.
5. **TEST** — unit + integration.
6. **REFACTOR** — improve without changing behavior.
7. **DOCS** — README, API, migration notes.
8. **SHIP** — deploy, release, PR.

Bug fixes use a different order: reproduce, isolate, hypothesis, fix,
regression test (see DEBUGGING.md).

---

## RISK REGISTER

Every plan has risks. Name them.

Format:
| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| Breaking API contract | Medium | High | Deprecation window + versioned endpoint |
| Third-party rate limit | Low | Medium | Backoff + circuit breaker |
| Migration data loss | Low | High | Dry-run + backup + rollback script |

A risk with no mitigation is either accepted (say so) or the plan
doesn't ship.

---

## ESTIMATION

Do not guess in hours. Guess in **relative size**.

- **S** — < 1 hour, familiar pattern, one file.
- **M** — 1-4 hours, multiple files, one unknown.
- **L** — 1-2 days, architecture decision, multiple unknowns.
- **XL** — 3+ days, split into M's before starting.

If two tasks look S but turn out M, your breakdown is wrong. Redo it.

---

## DEFINITION OF DONE

A plan is done when:
- Every task verified.
- Tests pass.
- Docs updated (if user-facing).
- Migration path exists (if schema/data changed).
- Reviewers can trace the plan → PR.

A plan is NOT done when:
- "Should work" — verify or don't ship.
- "Tests mostly pass" — all pass or none ship.
- "One edge case left" — that's not done, finish it.

---

## SCOPE CREEP

Scope creep signals:
- Adding features not in the goal.
- Refactoring "while we're here".
- Fixing bugs unrelated to the current plan.

Response:
- **Note it.** Write it in a "Follow-up" section of the plan.
- **Do not do it.** Ship the planned scope. Follow up separately.

Exception: if scope creep is required to achieve the goal, amend
the plan first, then proceed. Never silently expand.

---

## PLAN REVIEW

Before starting phase 1:
- [ ] Goal is one observable sentence.
- [ ] Non-goals explicitly listed.
- [ ] Each task has a verification.
- [ ] Risks have mitigations or are accepted in writing.
- [ ] Done-when list is testable (not "looks good").

If any checkbox is empty, plan is not ready.
