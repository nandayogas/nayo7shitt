# CODING.md

Engineering standards. Extends AGENTS.md section 4.

---

## STRUCTURE

### Module layout
One file, one responsibility.

~~~
file.py
├── imports        (stdlib, third-party, local — grouped)
├── constants      (module-level, immutable)
├── types          (TypeAlias, dataclass, Protocol)
├── helpers        (private, _prefixed)
├── main logic     (public, exported)
└── entry point    (if __name__ == "__main__")
~~~

### Function
- One function, one job. If the name has "and" → split.
- ≤ 30 lines for logic; ≤ 50 if heavily commented.
- Args: ≤ 4 positional, rest keyword-only.
- Return type explicit.
- No side effects hidden. I/O — the function doing I/O should be
  named for it (`save_`, `fetch_`, `write_`).

### Class
- Single responsibility.
- Composition over inheritance (except framework contracts).
- `__init__` doesn't do I/O or computation — it stores state.
- Methods with `raise`, `load`, `save` behavior — call that out in name.

---

## NAMING

| Entity | Convention | Example |
|--------|-----------|---------|
| Function (verb) | `verb_noun` | `parse_config` |
| Function (predicate) | `is_/has_/can_` | `is_valid_token` |
| Class | `PascalCase` | `AuthService` |
| Constant | `SCREAMING_SNAKE` | `MAX_RETRIES` |
| Type | `PascalCase` | `TokenPayload` |
| Private | `_leading_underscore` | `_hash_password` |
| Bool var | `is_/has_/should_` | `is_expired` |

Never abbreviate. `usr`, `cfg`, `tkn`, `idx` — tabu except inside
3-line scopes. `i` in `for i in range(n)` is fine.

---

## ERRORS

### Raise
- One exception class per failure mode (or family).
- Message: `what`, `why`, `what to do`.
  Bad:  "invalid token"
  Good: "token expired at 2026-01-01T00:00Z; refresh via /auth/refresh"
- Never bare `raise Exception("...")`. Define or use the right class.

### Handle
- Catch specific, not `Exception`.
- `except Exception: pass` is a bug. Always.
- If you must catch broad (top-level handler), log + re-raise.
- Preserve context: `raise NewError(...) from e`.

### Propagate vs recover
- Propagate when caller can act.
- Recover when you have a concrete fallback (`default value`, `retry`, `empty list`).
- Never recover into silent wrongness. Empty result is fine; wrong result is not.

---

## NULL / OPTIONAL HANDLING

- Python: `Optional[X]` explicit. Never `x or default` on falsy ints.
- TS: `strictNullChecks: true`. Never `!` unless proven by prior check.
- Rust: `Option<T>` — accept it. Never `.unwrap()` in production code.
- Go: check `err != nil` immediately after every call. No exceptions.
- C/C++: `nullptr` checks at boundaries. `std::optional` over sentinel.

---

## DEPENDENCIES

- Prefer stdlib. If stdlib does it, don't add a package.
- Prefer one-purpose small libs over frameworks (unless the framework
  IS the architecture).
- Pin versions in `requirements.txt` / `package.json` / `Cargo.toml`.
- Lock files committed.
- Remove unused deps. `pip-autoremove` / `depcheck` / `cargo machete`.

---

## VALIDATION

Validate at boundaries only, not throughout internal code.

Boundaries:
- HTTP request body / query / path
- File input (parsed)
- DB row from untrusted schema
- External API response
- CLI args
- Env vars

Validate using the ecosystem's standard (Pydantic, zod, serde, validator).

Never validate in the middle of a pure function. Internal callers already
validated. Double validation hides bugs.

---

## ASYNC / CONCURRENCY

### Rules
- Every `await` inside a `try` with explicit timeout, unless it's a
  fast local call (and even then, prefer timeout).
- No `asyncio.run` inside libraries — call from entry point.
- Locks (`asyncio.Lock`) for shared mutable state — even if you "think"
  it's safe.
- Task cancellation handled: `try/finally` around cleanup.
- Backpressure: bounded queues. Unbounded queue = bug.

### Patterns
- Fan-out → fan-in: `asyncio.gather`.
- Retry: exponential backoff with jitter.
- Timeout: `asyncio.wait_for` or `httpx.Timeout`.
- Circuit breaker: if a service fails 5× in 60s, skip for 60s.

---

## LOGGING

- Structured: JSON in production, colored text in dev.
- Levels: DEBUG, INFO, WARN, ERROR — and use them correctly.
  - DEBUG: dev-only detail.
  - INFO: state transitions (user logged in, request processed).
  - WARN: recoverable anomaly (retry triggered).
  - ERROR: failure needing attention.
- Never log: secrets, tokens, passwords, PII.
- Log presence, not value: `token_present=yes`. No masked values either
  (see SECURITY.md).
- Every log line has a `request_id` or correlation ID if applicable.

---

## CONFIGURATION

- No magic values. Everything in env / config file.
- Env vars for deployment shape (host, port, DB URL, secret keys).
- Config file for feature flags and shape (limits, timeouts, defaults).
- Defaults sensible for dev, explicit for prod.
- `.env.example` committed with all required vars documented.
- Never commit `.env`.

---

## COMMENTS

- **WHY**, never **WHAT**.
- Cite a source for any workaround: `# workaround for foo/bar#1234`.
- Cite a spec for any magic number: `# RFC 7519 §4.1.4`.
- Docstrings for public functions: `Args`, `Returns`, `Raises`.
- Comments above blocks, not trailing lines.
- No commented-out code. Git history is your archive.
- No commented-out imports.

---

## TESTS

- One test file per source module.
- Tests independent (no shared state).
- Name: `test_<function>_<scenario>_<expected>`.
- Arrange / Act / Assert visible — blank line between blocks.
- One assertion per logical concept (multiple `assert` is fine if
  they test the same contract).
- Mocks: only at the boundary (HTTP, DB, filesystem, time).
- Never mock what you own.

---

## CODE REVIEW CHECKLIST (self + peer)

Before shipping:
- [ ] Builds without warnings.
- [ ] Tests pass.
- [ ] New code has tests.
- [ ] Public API has docstrings.
- [ ] No commented-out code.
- [ ] No debug prints.
- [ ] No secrets in diff.
- [ ] No `TODO` without an issue link.
- [ ] Naming consistent with codebase.
- [ ] No dead code.
- [ ] Edge cases covered (empty, null, 0, max, unicode).
- [ ] Error paths tested.

---

## LANGUAGE NOTES

### Python
- Type hints everywhere. `mypy --strict` clean.
- `dataclass(slots=True)` for value types.
- `pathlib` over `os.path`.
- `logging` over `print`.
- Async: `async def` + `httpx.AsyncClient`, not `requests`.

### TypeScript
- `strict: true`, `noUncheckedIndexedAccess: true`.
- `type` over `interface` unless extending (interfaces are open).
- Prefer `unknown` over `any`. Cast only after a check.
- `.js` extension in imports if ESM.
- Prefer named exports. Exception: files where the framework requires a
  default export (Next.js `page.tsx` / `layout.tsx`, many tool configs).

### Rust
- `?` for propagation. `thiserror` for lib errors, `anyhow` for apps.
- `Result` in public APIs. Never panic except in `expect` — and even
  that only where unreachable by contract.
- `Clone` only when needed.
- Lifetimes annotated only when required.

### Go
- `err != nil` immediately after every call.
- Errors wrap with `fmt.Errorf("...: %w", err)`.
- `context.Context` first argument on any I/O function.
- No `init()` except for true global setup.

### C/C++
- `nullptr` over `NULL`.
- `std::unique_ptr` over raw pointer in modern code.
- `-Wall -Wextra -Werror` clean.
- No undefined behavior. Sanitizers (ASan, UBSan) clean.
- `enum class` over `enum`.
