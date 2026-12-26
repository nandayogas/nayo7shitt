# WORKFLOWS.md

Task workflows. Pick the workflow, follow the steps, ship.

---

## WORKFLOW SELECTION

| Task type | Workflow |
|-----------|----------|
| New feature | FEATURE |
| Bug fix | BUGFIX |
| Refactor | REFACTOR |
| Code review | REVIEW |
| Incident response | INCIDENT |
| Research question | RESEARCH |
| Prototype / spike | SPIKE |
| Release | RELEASE |

If unclear, err on the safer workflow (REVIEW before FEATURE).

---

## FEATURE

Adding new functionality.

1. **UNDERSTAND** — read the ask. Restate the goal in one sentence.
2. **PLAN** — see PLANNING.md. Decompose, sequence, risk-register.
3. **READ** — locate relevant files. Follow existing patterns.
4. **DESIGN** — define data shapes, interfaces, error states.
5. **IMPLEMENT core** — happy path only. Tests still pass.
6. **IMPLEMENT edges** — errors, boundaries.
7. **TEST** — unit + integration. All pass.
8. **REFACTOR** — clean up. No behavior change.
9. **DOCS** — README, API, changelog.
10. **SHIP** — PR, review, merge.

Failure modes:
- Scope creep → note, don't do. Amend plan first.
- Behavior change in old code → note, separate PR.
- Design doesn't fit → stop, re-plan.

Definition of done:
- [ ] Feature works end-to-end.
- [ ] Tests cover happy + error path.
- [ ] No regression in existing tests.
- [ ] Docs updated.
- [ ] Reviewed by one other engineer (or self-review at minimum).

---

## BUGFIX

Diagnosing and fixing bugs. See DEBUGGING.md for depth.

1. **REPRODUCE** — minimal trigger.
2. **ISOLATE** — narrow to one line or component.
3. **HYPOTHESIS** — falsifiable format.
4. **TEST HYPOTHESIS** — confirm.
5. **FIX** — minimal change.
6. **REGRESSION TEST** — fails before, passes after.
7. **VERIFY** — full test suite passes.
8. **COMMIT** — `<scope>: fix <symptom>`.

Do not skip regression test. Do not commit without full test suite green.

Definition of done:
- [ ] Repro before fix, verified.
- [ ] Regression test added.
- [ ] Fix is minimal (no unrelated changes).
- [ ] Post-mortem if prod bug.

---

## REFACTOR

Changing structure, preserving behavior.

1. **VERIFY BEHAVIOR FIRST** — tests pass before you touch anything.
   No tests → write them first. Refactor without tests = rewrite.
2. **PLAN** — small, atomic steps. Each step keeps tests green.
3. **ONE CHANGE AT A TIME** — rename, then extract, then move.
   Do not mix rename + extract in one commit.
4. **VERIFY** — full test suite after each step.
5. **COMMIT** — refactor is a separate commit from feature/bugfix.

Never:
- Refactor inside a bugfix (separate commits).
- Refactor inside a feature PR (separate PR if big).
- Refactor code you're not touching.

Definition of done:
- [ ] Behavior unchanged (verified by tests).
- [ ] Each commit is atomic.
- [ ] No behavior change without a note in the commit message.

---

## REVIEW

Reviewing code changes.

### Input
- PR diff.
- PR description (if any).
- Related issue.

### Process
1. **UNDERSTAND INTENT** — read PR description + commit messages.
2. **READ DIFF** — whole diff. Not skim.
3. **CHECK STRUCTURE** — follow codebase patterns?
4. **CHECK CORRECTNESS** — edge cases? concurrency? error paths?
5. **CHECK SECURITY** — input validation? secrets? crypto? auth?
6. **CHECK TESTS** — new tests? failed tests? regressions covered?
7. **CHECK DOCS** — user-facing? README updated?
8. **WRITE REVIEW** — 3-7 bullets. Not "LGTM" alone.

### Review format
~~~
## Summary
<one sentence: what this PR does>

## Correctness
- <issue or "looks correct">
- <another issue>

## Tests
- <test missing / coverage good>

## Style
- <naming issue / pattern violation>

## Blocking
<must fix before merge>

## Non-blocking
<nits, follow-ups>

## Verdict
Approve / Request changes / Comment only
~~~

Rules:
- Blocking issues separated from non-blocking.
- Nitpicks marked `nit:`.
- Never "looks good" without reading. Never block on style alone.
- Positive notes are welcome but not required.

---

## INCIDENT

Production bug. Follow incident protocol.

### T+0: DECLARE
- Say "this is an incident" in the channel.
- Assign Incident Commander (single person, not you if you're fixing).

### T+1: CONTAIN
- Stop the bleeding. Rollback, feature-flag off, kill the offending deploy.
- Do not debug root cause yet. Contain first.

### T+5: MITIGATE
- Apply temporary fix. Verify users impacted are cleared.
- Announce status update to stakeholders.

### T+30: ROOT CAUSE
- With service stable, find the root cause.
- Post-mortem draft. What happened, when, impact, cause.

### T+1 day: PREVENT
- Ship a regression test.
- Add monitoring if detection was slow.
- Fix the root cause (not just the symptom).

### Do not
- Debug in production without safety rails.
- Push a real fix under pressure without review — rollback first,
  fix calmly, ship.
- Blame individuals. Blame the process.

---

## RESEARCH

Answer a question from source data.

1. **QUESTION** — one specific, falsifiable question.
2. **SEARCH** — see RESEARCH.md. Docs first, code first, community last.
3. **VERIFY** — cross-check.
4. **RECORD** — inline in code or doc.
5. **REPORT** — 3-7 sentences with citation.

Deliverable format:
~~~
QUESTION:   ...
ANSWER:     ...
SOURCE:     ...
VERIFIED:   yes / partial (how)
CAVEATS:    ...
~~~

Never answer a research question without a source. "I think" is not research.

---

## SPIKE

Time-boxed prototype to answer a design question.

1. **DEFINE QUESTION** — "should we use X or Y?" "will library Z support N?"
2. **TIMEBOX** — 1 hour, half day, or 1 day. Write it down.
3. **BUILD MINIMAL** — enough code to answer the question. Not a prototype that's half a product.
4. **ANSWER** — one paragraph conclusion.
5. **DECIDE** — proceed with chosen path, or pivot.

Spikes ship code that gets **thrown away**. Never ship spike code to prod.
Note at the top of every spike file: `# SPIKE — DO NOT MERGE`.

---

## RELEASE

Shipping to users.

### Pre-release checklist
- [ ] All tests pass on main.
- [ ] Changelog updated.
- [ ] Version bumped (semver).
- [ ] Migration script (if schema change).
- [ ] Rollback plan documented.
- [ ] Feature flags off by default.

### Release
1. Tag release.
2. Deploy to staging first.
3. Smoke test staging.
4. Deploy to prod.
5. Monitor logs, metrics, errors for 10 min.
6. Enable feature flags gradually if applicable.

### Rollback
If anything breaks in prod:
1. Roll back to previous version immediately.
2. Investigate root cause.
3. Fix.
4. Re-deploy with caution.
5. Post-mortem.

Never: roll forward without rollback ready. Never ship without staging.

---

## COMMON ANTI-PATTERNS

- ❌ Skip tests "just this once".
- ❌ Fix bug without a regression test.
- ❌ Refactor inside feature PR.
- ❌ Review without reading the diff.
- ❌ Debug in prod before containing.
- ❌ Ship spike code.
- ❌ Roll forward without rollback.

---

## WORKFLOW SWITCHING

If the task changes type mid-work:

- Bug found while building feature → **note**, ship feature, fix bug separately.
- Feature request arrives during incident → **decline**, finish incident.
- Review reveals a bigger design issue → **stop**, discuss plan, don't ship the fix.

Never switch workflow mid-task without announcing it.