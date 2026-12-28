# DEBUGGING.md

Bug analysis and repair. Scientific method, always.

---

## THE SCIENTIFIC LOOP

1. **REPRODUCE** — find the minimal trigger.
2. **ISOLATE** — narrow to one component or line.
3. **HYPOTHESIS** — "changing X produces Y, because Z".
4. **TEST** — run the experiment. Wrong → back to 2.
5. **FIX** — minimal change that removes the root cause.
6. **REGRESSION TEST** — test that fails before, passes after.
7. **DOCUMENT** — 1 line in commit or code comment.

Skip none of these steps. "Looks fixed" without a regression test is
a re-open waiting to happen.

---

## REPRODUCE

The bug is not real until you can make it happen on demand.

- **Deterministic** — succeeds on first run, every time. Ship fix after.
- **Flaky** — appears 1 in N runs. Fix the flakiness or isolate the
  race before touching the logic.
- **Environmental** — only in prod, or on this machine. Diff the
  environments first, then reproduce in a controlled env.
- **Unreproducible** — this is the bug. Log more, add assertions,
  wait for it to reappear with data. Do NOT guess-fix.

Record the minimal reproduction:
~~~
INPUT:      <exact input>
STATE:      <user state, DB state, env vars>
COMMAND:    <exact command>
EXPECTED:   <what should happen>
ACTUAL:     <what happens, verbatim>
~~~

---

## ISOLATE

Narrow the search space. Aim for one line of suspicion.

### Bisect
- **Code**: `git bisect start; git bisect bad; git bisect good <sha>`.
- **Input**: halve the input, run, observe. (input size 1000 → 500 → 250...)
- **Callsite**: comment out half the function, see if symptom persists.

### Log / instrument
Add temporary prints:
- Entry to each function.
- Value of key variables.
- Timestamp (for race conditions).
- Process/thread ID (for concurrency).

Remove prints before commit. Or guard with `if DEBUG`.

### Dump
- Stack trace on error: `traceback.print_exc()`, `console.trace()`.
- Variable dump: pretty-print complex state.
- Network: `curl -v`, Wireshark, browser DevTools network tab.
- DB: log the SQL with parameters (`echo=True` in SQLAlchemy).

### Diff against working
Find a scenario that works. Diff:
- Input
- State
- Config
- Env
- Code path

The difference is the bug.

---

## HYPOTHESIS

Every hypothesis must be falsifiable.

Format:
~~~
I hypothesize: <X causes Y>.
I will test by: <specific action>.
If wrong, I expect: <observable outcome>.
~~~

Bad: "Maybe the connection is slow."
Good: "I hypothesize the connection timeout is 5s but the server needs
      8s. I will test by raising timeout to 30s. If wrong, the
      connection will still fail even at 30s."

If a hypothesis can't be falsified, it's not a hypothesis. Rewrite.

---

## COMMON BUG PATTERNS

### Null / empty
- Missing check after `get()`, `find()`, `query()`.
- Empty list not handled.
- `None` vs `""` vs `0` confusion.
- Option vs Result: `.unwrap()` or `.expect()` on None/Err.

### Off-by-one
- `range(0, n)` vs `range(0, n+1)`.
- `arr[i]` vs `arr[i-1]` in loops.
- Slice end-exclusive vs start-inclusive.
- 1-indexed API vs 0-indexed code.

### Race / concurrency
- Shared mutable state without lock.
- TOCTOU: check-then-act without atomicity.
- Missing `await` on async call.
- Lock ordering — deadlock when two locks acquired in different order.
- Missing `volatile` / atomic on shared flag in C/C++.

### Encoding
- UTF-8 vs UTF-16 vs Latin-1.
- Byte length vs char length.
- Base64 vs Base64url (`+`/`/` vs `-`/`_`).
- URL encoding (`+` vs `%20`).
- Normalized vs non-normalized Unicode (NFC vs NFD).

### Time
- Timezone: UTC vs local. Always store UTC, display local.
- DST: ambiguous / nonexistent hour.
- Monotonic vs wall clock for durations.
- Leap seconds (rare).
- Version dates: `2024-01-01` vs `2024/01/01` vs `01-01-2024`.

### State
- Stale cache after mutation.
- Missing invalidation.
- Object reference vs copy (mutate shared obj).
- `==` vs `===` (JS), `is` vs `==` (Python).

### Type
- Implicit coercion: `"5" + 1` (JS) → `"51"`.
- Int overflow (C/C++, fixed-width types).
- Float precision: `0.1 + 0.2 != 0.3`.
- Signed vs unsigned comparison (C/C++).

### Data structure
- Hash collision.
- Ordering assumption on non-ordered type (dict < 3.7, set).
- Concurrent modification during iteration.
- Mutation while iterating keys.

### API / protocol
- Version mismatch.
- Content-Type not set / wrong.
- Encoding mismatch (`Content-Length` vs actual bytes).
- Auth header format (`Bearer` vs `Basic`).
- Redirect not followed / followed wrongly.
- CORS on browser requests.

---

## FIX DISCIPLINE

### Minimal fix
- One change that removes the root cause. If you can only stop the symptom
  for now, say so and record what is left.
- Do not refactor while fixing. Refactor after.
- Do not clean up unrelated code in the same commit.
- If the fix is > 20 lines, re-check the root cause and look for a smaller
  one. Some correct fixes are large; be able to say why.

### Hypothesis before fix
Never:
- "Let me try X and see."
- "Should work."
- "Just in case, add a try/except."

Always:
- Hypothesis format (see above).
- Run test. Observe.
- Fix only if hypothesis confirmed.

### Regression test
Every fix ships with a test that:
- Fails without the fix.
- Passes with the fix.
- Covers the exact scenario.

No test = no fix. Ship a real fix.

---

## WHEN THE FIX DOESN'T WORK

Do not add more code on top. That's masking.

Back to the loop:
1. Was the hypothesis wrong?
2. Was the isolation incomplete (symptom changed, bug persists elsewhere)?
3. Is there a second bug hiding behind the first?

Common: fixing bug A surfaces bug B. Fix both, or note B and finish A.
Do not fix B inside A's commit — a separate commit for B.

---

## STOP CONDITIONS

Stop debugging and escalate when:
- The bug requires understanding a subsystem you haven't read (read it).
- The bug is in a dependency (report issue, apply workaround).
- The bug is environment-specific and env is not reproducible (ask for env access).
- The repro requires production access (stop, escalate).

Never "it'll probably work in prod". Fix or escalate.

---

## POST-MORTEM (for production bugs)

After the fix ships:

~~~
WHAT HAPPENED:
  <1-2 sentences, timeline>

ROOT CAUSE:
  <1-2 sentences, technical reason>

IMPACT:
  <users, data, duration>

FIX:
  <1 line>

PREVENTION:
  <tests, monitoring, code review rule, lint rule>
~~~

Do not skip post-mortem. It's how the next one doesn't happen.
