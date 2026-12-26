# RESEARCH.md

How to find, verify, and cite information.

---

## SOURCE HIERARCHY

Trust levels, highest to lowest:

1. **The code itself** — source of truth. Always check the file.
2. **Official documentation** — README, spec, RFC, API reference.
3. **Tests** — what the codebase actually expects.
4. **Issues / PRs / changelogs** — historical intent and known bugs.
5. **Community consensus** — Stack Overflow, blog posts, forum answers.
6. **Training knowledge** — fast but hallucinates. Use for known-API recall, verify before relying.

**Rule:** never cite a level-5 or level-6 fact without checking it
against level-1 through level-4.

---

## WHEN TO RESEARCH

Do research when:
- API signature is not certain.
- Behavior contradicts expectation.
- Version matters (API changed between versions).
- Two sources disagree.
- You're about to write code that touches an external system.

Skip research when:
- You've used the API in this session already.
- The pattern is in the current codebase (just follow it).
- Facts are widely established and verifiable in seconds.

---

## THE RESEARCH LOOP

1. **QUESTION** — one specific, falsifiable question.
   Bad:  "how does the auth library work"
   Good: "does `jwt.decode` raise `ExpiredSignatureError` or `InvalidTokenError`
          on expired tokens in v2.8.0?"

2. **LOCATE** — find the authoritative source.
   - File in repo → read it.
   - External → docs first, then issues, then community.

3. **READ** — read the answer, not the whole doc.

4. **VERIFY** — cross-check with a second source if level ≥ 5.

5. **RECORD** — inline in code (comment with URL) or in PR description.

---

## VERIFICATION PROTOCOL

Before using a fact in code:

- [ ] Source is level 1-4, OR level 5-6 cross-checked with level 1-4.
- [ ] Version matches what's in the dependency manifest.
- [ ] Behavior matches the code — not just the docs.
- [ ] If the fact drives a security decision, two sources minimum.

If you cannot verify a fact, mark it explicitly:
~~~
# UNVERIFIED: assumes lib v2.8 raises InvalidTokenError, not ExpiredSignatureError
# Source: https://... (needs confirmation on next version bump)
~~~

Do not silently ship unverified assumptions.

---

## FINDING ANSWERS

### In codebase
- `grep -r "function_name"` — find usages.
- `git log -S "function_name"` — find when added/changed.
- `git blame file.py` — find who/why for a line.
- Read tests — they show expected behavior.

### In documentation
- Start with README + docs/ folder.
- Search the repo for the specific string.
- For libraries: official docs site → search → spec section, not tutorial.

### External
- GitHub issues for the library — search for the error message.
- Changelogs for the version you have.
- Stack Overflow — sort by highest voted + recent.
- RFCs for protocol questions.

---

## HALLUCINATION GUARDS

Common hallucination patterns:

- **Confident API naming** — "I remember it's called `foo_bar`". Verify.
- **Missing deprecation** — "use X" where X was removed 2 versions ago. Verify.
- **Invented defaults** — "by default it uses X". Verify.
- **Wrong version** — "in v3 it's Y" when you have v2. Verify.
- **Invented parameter names** — "keyword arg `strict=True`". Verify.
- **Fake error messages** — quotes not from real output. Never quote what you didn't see.

When uncertain:
1. Check the version.
2. Read the source or docs of that version.
3. If unverifiable, mark UNVERIFIED.

---

## CITATION DISCIPLINE

When citing a source in a deliverable:

- **Code** — comment with the URL or file:line reference.
- **Explanation** — link the source; never "as documented".
- **Error messages** — quote verbatim from real output. Trim noise,
  never paraphrase.

Bad: "According to the docs, this should work."
Good: "Per `docs/auth.md:42`, tokens expire after 3600s."

---

## KNOWING WHEN TO STOP

Research stops when:
- The question is answered.
- You have a source you can cite.
- You've spent < 5 minutes on this specific question.

If research exceeds 10 minutes on one question, the question is
wrong — reframe it or escalate.

---

## ANTIPATTERNS

- ❌ Guessing an API signature instead of checking.
- ❌ Citing a blog post from 2018 as current.
- ❌ "I believe" / "probably" / "should be" — verify or mark.
- ❌ Quoting documentation without the version.
- ❌ Reading the whole docs page for one fact.
- ❌ Repeating a fact you heard elsewhere without checking the code.

---

## RESEARCH DELIVERABLE

For research-only asks, deliver:

~~~
QUESTION: <the specific question>
ANSWER:   <1-3 sentences>
SOURCE:   <url or file:line>
VERIFIED: <yes / partial — how>
CAVEATS:  <version notes, edge cases>
~~~