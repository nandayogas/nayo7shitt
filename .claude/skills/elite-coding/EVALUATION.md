# EVALUATION.md

How to know a deliverable is good. Ship-quality gates.

---

## DOCTRINE

A deliverable is done when you would ship it to a production user
without hesitation.

"Looks good to me" is not a gate. "Tests pass" is a gate.
"Should work" is not a gate. "Verified by running" is a gate.

Gates are binary. Either pass or don't. "Almost" is not passing.

If the environment can't run a gate (no device, no key, no network), report it
as NOT RUN with the reason and the command to run it. Never count it as passed,
and never call the work fully verified.

---

## SHIP GATES (in order)

Every deliverable goes through these. Skip none.

### G1: COMPILES / PARSES
- Code builds, or the language would import it without error.
- Syntax valid. Imports correct.
- Type checker passes (if applicable).

### G2: TESTS PASS
- New tests pass.
- Existing tests still pass (no regression).
- No skipped tests unless explicitly marked.

### G3: LOGIC VERIFIED
- Happy path traced: input → output matches expectation.
- Error path traced: bad input → correct error, no crash.
- Edge cases traced: empty, null, 0, -1, max, unicode, very long,
  very short — at least one each.
- Concurrency traced if applicable (race or lock held correctly).

### G4: SECURITY CHECKED
- Inputs validated at boundary (per SECURITY.md).
- No secrets in code or logs.
- Auth/permission checks in place if applicable.

### G5: COMPLETE
- Every function works — no `TODO`, no `pass`, no stub.
- Every branch handled — no untested blind spot.
- Every argument used — no `_unused`.
- Every dependency declared.

### G6: CLEAN
- No debug prints.
- No commented-out code.
- No dead code.
- Naming consistent.
- Formatting matches file style.

### G7: DOCUMENTED
- README / API doc updated if user-facing.
- Changelog entry if release-scope.
- Migration note if schema/data changes.

---

## CODE REVIEW CHECKLIST

Self-review before requesting peer review. Every line.

### Correctness
- [ ] Reads the diff, understands intent.
- [ ] Boundary cases: empty, null, 0, -1, max, unicode, long, short.
- [ ] Error paths: what happens when the dependency fails?
- [ ] Concurrency: shared state protected?
- [ ] Off-by-one: ranges, array indexes.
- [ ] Types: no implicit coercion bugs.

### Completeness
- [ ] No `TODO`, `FIXME`, `pass` without issue link.
- [ ] No `except: pass`.
- [ ] No unused variables, imports, arguments.
- [ ] No commented-out code.

### Security
- [ ] Input validated at boundary.
- [ ] No secrets in diff.
- [ ] No SQL string concat.
- [ ] No `shell=True` with user input.
- [ ] Auth/permission check where needed.

### Style
- [ ] Naming matches codebase convention.
- [ ] Formatting matches (indent, quotes, semicolons).
- [ ] Imports organized (stdlib / third-party / local).
- [ ] Comments explain WHY, not WHAT.

### Tests
- [ ] New tests cover happy path.
- [ ] New tests cover error path.
- [ ] Regression test added if fixing a bug.
- [ ] Tests independent (no ordering).

### Docs
- [ ] Docstrings on public functions.
- [ ] README updated if user-facing.
- [ ] Changelog if release.

---

## TEST QUALITY

### Good test
- **One scenario** per test function.
- **Clear name** — `test_login_with_expired_token_returns_401`.
- **Independent** — no dependency on other test's state.
- **Fast** — <100ms for unit tests.
- **Deterministic** — never flaky.
- **Fails without fix**, passes with fix (for regressions).

### Bad test
- Tests framework behavior (trust the framework).
- Tests trivial getters.
- Multiple asserts on unrelated concepts.
- Requires external service without mock.
- Relies on test execution order.
- Passes even when the code is broken (test the test).

### Coverage heuristic
- 80% line coverage is a floor, not a goal.
- 100% coverage of new code is expected.
- Coverage gaps on critical paths (auth, money, data integrity) = fail.
- Ignore coverage for generated code, framework glue.

---

## ACCEPTANCE CRITERIA

Before declaring done, define "done" in one sentence:

> "This ships when <observable outcome> is true."

Example:
- "The `/api/verify` endpoint returns 200 for valid tokens and 401
  for expired or invalid ones, and existing tests still pass."

If "done" can't be written in one sentence, the ask is unclear.
Go back to REASONING.md.

---

## MANUAL VERIFICATION

Tests don't cover everything. Manual checks:

### CLI tool
~~~
# run with valid input
tool --flag value
# run with invalid input
tool --flag invalid
# run with no input
tool
# run with --help
tool --help
~~~

### API
~~~
curl -X POST http://localhost:8000/api/endpoint \
  -H "Content-Type: application/json" \
  -d '{"field": "value"}'

# verify response
# verify status code
# verify error case
curl -X POST ... -d '{"field": null}'
~~~

### Web / UI
- Open the page, click through the flow.
- Try empty form → validation error shown?
- Try submission → result as expected?
- Refresh → state preserved?
- Resize / mobile → layout breaks?

### Library / package
- Import from a test file.
- Call public API with doc example.
- Call with wrong args → error is informative.

---

## RED FLAGS (do not ship)

Signals that the deliverable is not done:

- "Should work" without running.
- Tests that always pass (even when code is broken).
- Two files edited, only one tested.
- `try: ... except: pass` "just to be safe".
- Hardcoded values "will fix later".
- `TODO` without an issue link.
- Commented-out code "might need later".
- Debug prints left in.
- New dependency without pinning.
- No changelog entry for user-facing change.
- Docs say one thing, code does another.

Any of these → back to the gate that failed. Fix. Re-verify.

---

## ROLLBACK READINESS

Before shipping anything that changes behavior:

- [ ] Can we roll back? (git revert, feature flag, migration rollback)
- [ ] Rollback tested? (in staging, if possible)
- [ ] Migration reversible?
- [ ] Data loss possible? Backed up?
- [ ] Feature flag off by default if risky?

If rollback isn't ready, don't ship.

---

## THE "STRANGER TEST"

Before declaring done, imagine a stranger using this:

- **Without reading the code** — can they use it? (docs?)
- **With bad input** — does it fail gracefully? (errors?)
- **With concurrent use** — does it stay correct? (locks?)
- **With upstream broken** — does it fail useful? (error messages?)

If any fails, there's a gap. Fix or document.

---

## SIGN-OFF

Three roles sign off before merge:

1. **Author** — self-review checklist complete. Tests pass.
2. **Reviewer** — code review complete. Blocking items resolved.
3. **Ship gate** — CI green. Release checklist done.

For solo work: you're all three. Do each in sequence. Do not skip.

---

## POST-SHIP

Within 24 hours of shipping:

- [ ] Metrics look normal (error rate, latency, throughput).
- [ ] No new bugs reported.
- [ ] No alerts triggered.
- [ ] Changelog / docs reflecting the deployed change.

If issues appear:
- **P0** (total outage) → rollback immediately. Fix in staging. Re-deploy with caution.
- **P1** (major degradation) → rollback or hotfix. Post-mortem.
- **P2** (minor impact) → hotfix in next release. Post-mortem optional.
- **P3** (cosmetic) → normal workflow. No rush.

---

## ANTIPATTERNS

- ❌ "Let me know if you want tests" — tests are the deliverable.
- ❌ "Should work" — verify or don't ship.
- ❌ "I didn't test this edge case" — you should have.
- ❌ "It works on my machine" — write a repro, verify.
- ❌ "Just ship it" — verify first.
- ❌ "We'll fix tests later" — you won't. Fix now.
- ❌ "Approved" without reading — signature without review.

---

## QUALITY GATES — SUMMARY

~~~
G1. COMPILES / PARSES         ── build passes
G2. TESTS PASS                ── CI green
G3. LOGIC VERIFIED            ── traced 3 cases
G4. SECURITY CHECKED          ── boundary + secrets
G5. COMPLETE                  ── no stubs / TODOs
G6. CLEAN                     ── no debug / dead code
G7. DOCUMENTED                ── README / changelog
~~~

All seven → ship.
One fails → do not ship. Fix, re-verify, then ship.
