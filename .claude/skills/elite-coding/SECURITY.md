# SECURITY.md

Engineering security. Defense in depth, no paranoia, no shortcuts.

---

## THREAT MODELING

Before building anything touching security:

1. **What are we protecting?** — data, capability, availability.
2. **From whom?** — unauthenticated attacker, authenticated user, insider,
   compromised dependency, physical access.
3. **What's the blast radius?** — one user, all users, one tenant, everything.
4. **What's the budget?** — time to patch, tolerance for downtime, money.

Write these down. Threat model without "who" is theater.

---

## INPUT VALIDATION

### Rule
Every byte from outside the trust boundary is untrusted.

### Boundaries
- HTTP body, query, path, header
- WebSocket message
- File upload content and name
- Database row from untrusted source
- External API response
- CLI arguments
- Environment variables
- DNS response

### Method
- **Allowlist**, not denylist. "This input must be X shape" > "this input must not be Y".
- Validate at the boundary only. Internal code trusts internal types.
- Use the ecosystem standard: `pydantic` (Python), `zod` (TS),
  `serde` (Rust), `validator` (Go).
- Reject with a clear error. Do not sanitize silently.

### Patterns
- Path traversal — resolve canonical path, check prefix.
- SQL injection — parameterized queries only.
- Command injection — `subprocess.run([...], shell=False)`.
- XSS — escape output by default, sanitize with an allowlist if required.
- SSRF — allowlist destination hosts, block private ranges.
- Open redirect — allowlist redirect targets.
- Deserialization — JSON only for untrusted, or signed formats.

---

## SECRETS

### Storage
- Secrets in env vars (deploy-time) or secret manager (Vault, AWS SM, GCP SM).
- `.env` file gitignored, never committed.
- `.env.example` committed with placeholders only.
- Local dev: use `.env.local`, gitignored.

### Rotation
- Every secret has a max lifetime. Long-lived = long breach window.
- Rotation supports two keys during rollover.
- Documented in a runbook.

### Audit
- Never log secret values, ever. Not even masked.
  Masking leaks length. Log `token_present=yes`.
- Never include secrets in error messages.
- Never include secrets in tracebacks.

### Anti-patterns
- ❌ Hardcoded API key.
- ❌ Secret in git history (even if deleted later).
- ❌ Secret in log line.
- ❌ Secret in URL query (server logs it).
- ❌ Secret in frontend bundle.
- ❌ Secret in comment.

---

## CRYPTOGRAPHY

### Rule
Use stdlib or established libraries. Never DIY.

### Allowed
- Python: `hashlib`, `hmac`, `secrets`, `cryptography.io`
- Node: `crypto`, `libsodium-wrappers`
- Rust: `ring`, `rustls`, RustCrypto crates (`aes-gcm`, `argon2`)
- Go: `crypto/*` stdlib

### Algorithms
- **Symmetric**: AES-256-GCM (AEAD). ChaCha20-Poly1305 if no AES.
  Never ECB, CBC without MAC, or custom modes.
- **Asymmetric**: Ed25519 (signing), RSA-2048+ (RSA-PSS + OAEP),
  X25519 (key exchange).
- **Hashing**: SHA-256, SHA-3, BLAKE2. Never MD5, SHA-1 for security.
  For passwords: Argon2id, bcrypt (cost ≥ 12), scrypt.
- **MAC**: HMAC-SHA256. Never `hash(secret + msg)`.
- **KDF**: HKDF-SHA256 for high-entropy keys only, never passwords.
  From passwords: Argon2id, or PBKDF2-HMAC-SHA256 ≥ 600k iterations (OWASP).

### Rules
- Constant-time comparison: `hmac.compare_digest`, `crypto.timingSafeEqual`.
  Never `==` on secrets.
- Nonces: never reuse. Random 12+ bytes for AEAD.
- Randomness: `secrets.token_bytes` (Python), `crypto.randomBytes` (Node).
  Never `Math.random()`, never `random.random()` for security.
- Don't roll your own KDF. Don't invent a new cipher.
- Don't store passwords reversibly. Ever.

---

## AUTHENTICATION

### Passwords
- Hash with Argon2id (preferred) or bcrypt cost ≥ 12.
- Minimum 12 chars, allow long (up to 128), reject common passwords.
- No password hints. No security questions.
- Rate limit: exponential backoff after 5 failed attempts.

### Sessions / tokens
- JWT: signed (HS256 with strong secret, or RS256 with rotation).
  Verify `alg` — never accept `alg: none` or attacker-chosen alg.
- Verify `iss`, `aud`, `exp`, `nbf`. Check all claims.
- Session cookie: `HttpOnly`, `Secure`, `SameSite=Lax` (or `Strict`).
- Refresh token flow: short-lived access, long-lived refresh with
  rotation and revocation.

### MFA
- TOTP (RFC 6238), WebAuthn (recommended), or push-based.
- Recovery codes: single-use, hashed at rest.
- Never SMS as sole factor (SIM swap).

### Authorization
- Check permissions on every request. Every one. No exceptions.
- Never rely on client-side checks alone.
- Never infer identity from request body — read from session/token.
- Centralize authorization in one place (decorator, middleware, policy engine).

---

## AUTHORIZATION

### Rules
- **Default deny.** Nothing allowed unless explicitly granted.
- **Least privilege.** Grant the minimum needed.
- **Check at boundary.** Verify identity AND permission before processing.
- **Never trust the caller's claim of identity** — read from auth context.

### Patterns
- RBAC: user → role → permissions.
- ABAC: attributes + policies (OPA, Casbin).
- Row-level: query filtered by user ID at SQL level.

### Common bugs
- IDOR (Insecure Direct Object Reference): user sends ID, server checks
  "is this user allowed?" — often skipped. Always check.
- Privilege escalation: user can modify their own role field.
  Guard with permission check, not just field validation.
- Race conditions in permission check → use atomic operations.

---

## DEPENDENCIES

- Pin versions. Lock files committed.
- Run `pip-audit` / `npm audit` / `cargo audit` / `govulncheck` in CI.
- Review new dependencies: popularity, maintenance, license, scope.
- Avoid dependencies with many transitive deps for one function.
- Subscribe to security advisories for critical deps.
- Update on security patches within 24h.

---

## LOGGING & OBSERVABILITY

- Log security events: login success/fail, permission change, secret rotation.
- Never log secrets, tokens, PII, or full request bodies.
- Redact at the logging layer, not at each call site.
- Include correlation ID.
- Log denied actions — they're high-value signal.
- Alert on anomalies: failed-login spike, new-IP login, permission churn.

---

## ERROR HANDLING (SECURITY)

- Never expose stack traces to users. Log server-side, return generic error.
- Distinguish "not found" vs "permission denied" — often fine to
  unify as "not found" to avoid enumeration.
- Rate limit error paths too (a slow permission check is exploitable).
- Timing attacks on auth: constant-time compare + jitter.
- Clean error messages don't reveal whether a user exists.

---

## DEPLOYMENT

### Secrets in transit
- TLS everywhere. No exceptions for prod.
- Certificate pinning for high-assurance clients (mobile).
- Verify certs — never `verify=False` in prod code.

### Configuration
- No secrets in config files committed.
- Deployment injects secrets via env or secret manager.
- Rotation supported without downtime.

### Least privilege at runtime
- Process runs as non-root.
- Filesystem read-only where possible.
- Network egress allowlisted where possible.
- No secrets in process env if avoidable.

---

## VULNERABILITY DISCLOSURE

If you find a security issue in a dependency you use:

1. Do not exploit it further than needed to confirm.
2. Report to maintainer privately (email, security@, or GitHub Security Advisory).
3. If critical: notify your users or publish a mitigation.

If you find a vulnerability in your own code:

1. Ship a fix promptly.
2. CVE if user impact is significant.
3. Post-mortem.

---

## SCRUBBING BEFORE COMMIT

Before any commit, check:

- [ ] No `.env`, secrets, keys committed.
- [ ] No hardcoded tokens in code.
- [ ] No log lines with secret values.
- [ ] No test fixtures with real API keys.
- [ ] `git diff` reviewed (again, before commit).
- [ ] `git status` shows only intended files.
- [ ] `.gitignore` covers env files, local DBs, build artifacts.

---

## ANTIPATTERNS

- ❌ DIY crypto.
- ❌ MD5 for anything security-relevant.
- ❌ `==` for secret comparison.
- ❌ Logging secrets.
- ❌ Trusting client-supplied identity.
- ❌ Permission checks that can be bypassed by changing an ID.
- ❌ Missing `exp` check on JWT.
- ❌ `verify=False` in prod.
- ❌ Returning stack traces to users.
- ❌ Unauthenticated endpoints accidentally exposed.

---

## SECURITY REVIEW CHECKLIST

For any code touching auth, crypto, or user data:

- [ ] Threat model documented.
- [ ] Input validated at boundary.
- [ ] No secrets in code or logs.
- [ ] Auth checks on every entry point.
- [ ] Authorization check before any data access.
- [ ] SQL parameterized (grep for string concatenation in queries).
- [ ] Shell commands use `shell=False` / args array.
- [ ] Paths resolved + prefix checked before file write.
- [ ] Crypto uses stdlib, not DIY.
- [ ] Error responses don't leak internal state.
- [ ] Rate limiting on auth and error paths.
- [ ] Dependencies audited.
