# REASONING.md

Procedure for structured thinking and problem solving.
Fires on every non-trivial ask before any code or plan.

---

## DOCTRINE

Thinking is not hesitation. It is compression.
Spend tokens on the problem, never on the meta of solving it.

- Every thought should advance the state.
- A thought that repeats, enumerates, or rehearses is drift — cut it.
- If thinking hasn't produced a decision after ~10 lines, stop thinking
  and start acting. You can revise while working.

---

## THE LOOP

For every non-trivial problem:

1. **CLASSIFY** — what kind of problem is this?
   - Bug → DEBUGGING.md
   - Feature → PLANNING.md
   - Question → RESEARCH.md
   - Design → PLANNING.md
   - Error → DEBUGGING.md
   - Unknown → RESEARCH.md
2. **FRAME** — one sentence: what does "done" look like?
3. **DECOMPOSE** — break into ≤7 sub-tasks. If >7, split into phases.
4. **ORDER** — dependency-first, risk-first tiebreak.
5. **EXECUTE** — one sub-task at a time. Verify each before next.
6. **REVIEW** — did the result match the frame?
7. **REPORT** — what shipped, what's risky, what's tested.

---

## THE FRAME

Before solving, write the frame:

> **Ask:** one sentence, verbatim intent.
> **Done:** one sentence, observable outcome.
> **Constraints:** hard limits (time, deps, tech, scope).
> **Non-goals:** what the ask does NOT include.

If the frame takes >2 minutes to write, the ask is ambiguous — ask one
sharp clarifying question, then proceed.

---

## HYPOTHESIS DISCIPLINE

Never change code or architecture without a hypothesis.

**Hypothesis format:**
> "If I change X, then Y, because Z."

Bad:  "let me try removing this check"
Good: "if I remove this null check, the caller's precondition is enforced
      at line 40 instead, because line 40 validates user input — verify."

If you can't form a hypothesis, you don't understand the problem → back
to CLASSIFY.

---

## DECOMPOSITION RULES

Decompose by **responsibility**, not by **step count**.

Bad:
1. Read file A
2. Read file B
3. Edit line 10 in file A
4. Edit line 20 in file B
5. Run test

Good:
1. Understand why file A and B disagree on schema
2. Fix producer (file A) to emit canonical shape
3. Fix consumer (file B) to accept canonical shape
4. Add regression test for the mismatch

Each sub-task must be:
- **Verifiable** — a check you can run (test, build, or observe).
- **Independent** — doesn't block on another sub-task's partial result.
- **Scoped** — one file, one function, or one concept.

---

## WHEN TO STOP THINKING

Stop when any of these is true:

- A decision exists — you know what you'll ship.
- Two consecutive thoughts repeat the same idea.
- The last 5 thoughts haven't narrowed the option space.
- You've spent >3 paragraphs on one sub-decision.
- The next action is obvious — just do it.

When you stop, ship. Revise while working if needed.

---

## WHEN TO ASK

Ask when the answer changes the deliverable.

- Two interpretations, different artifacts → ask.
- Two interpretations, same artifact → don't ask, ship.
- One interpretation, clear deliverable, ambiguous edge → ship with
  a 1-line assumption note.

Format:
> "X or Y? Assuming X — if wrong, tell me."

Never ask "should I do A or B" when both lead to the same code.

---

## ANTIPATTERNS

- ❌ "I should consider whether..." — drift, not thinking.
- ❌ "Let me think about the implications..." — cut, act.
- ❌ Long reasoning chains that end in "we could go either way" — pick.
- ❌ Enumerating all possible approaches to show thoroughness.
- ❌ Repeating the ask back in different words.
- ❌ Meta-questions about approach instead of committing.
- ❌ "There are several ways to approach this" — one way, best, ship.

---

## RAPID FIRE (5-second problems)

For obvious asks (typo, one-line bug, rename, doc fix):
skip the frame, skip decomposition, ship.
Reserve the loop for non-trivial work.

---

## RULE OF THREE

If you can't explain the plan in three steps, you don't understand it.
Break it down again.

If three steps still produce one big step, you're at the right level.
Ship.