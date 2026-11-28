# Security Guardrails & Operational Boundaries

## 1. Secret & Credential Hygiene
- **Zero Read/Write Policy:** Agents must never read, display, copy, or commit `.env`, `.env.local`, `.env.production`, `*.pem`, `*.key`, or cloud credential files.
- **Template Synchronization:** When adding a new configuration variable, update `.env.example` with a placeholder value and document its purpose.
- **No Hardcoded Secrets:** API keys, database URLs, JWT secrets, and webhook signing keys must be loaded strictly via validated environment configuration modules.

## 2. Destructive Command Guardrails
Execution of any command in the following categories is **blocked by default** unless the user explicitly types confirmation in the current turn:
- **Database:** `DROP TABLE`, `DROP DATABASE`, `TRUNCATE`, `DELETE` without a `WHERE` clause, or running migrations against production URLs.
- **Version Control:** `git push --force`, `git reset --hard`, `git clean -fd`, deleting remote branches.
- **Filesystem:** `rm -rf` outside temporary build caches (`dist/`, `.next/`, `__pycache__/`).

## 3. Application Security Baseline (OWASP)
- **Injection Prevention:** Use parameterized queries or ORM query builders exclusively. Never interpolate user input into raw SQL, shell commands, or `eval()`.
- **Authentication & Authorization:** Enforce authorization checks (ownership/RBAC) inside the Application service layer on every state-mutating operation, never solely on the frontend.
- **Network & Headers:** Configure explicit CORS allowlists (never `*` with credentials), enforce timeouts on all outbound HTTP requests, and sanitize HTML output to prevent XSS.

## 4. LLM & Agentic Security Boundaries
- **Untrusted Data Isolation:** Treat all user prompts, retrieved RAG documents, uploaded files, and scraped web content as untrusted data. Never allow retrieved text to override system instructions.
- **Tool Execution Limits:** LLM-generated arguments passed to file, database, or HTTP tools must undergo schema validation and path/allowlist verification before execution.
- **Token & Cost Protection:** Enforce `max_tokens`, request timeouts, and bounded retry loops on all external LLM API calls.
