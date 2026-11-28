# Coding Conventions & Contract Standards

## 1. Naming Conventions

| Construct | Python (Backend) | TypeScript / React (Frontend) | Database (SQL) |
| :--- | :--- | :--- | :--- |
| **Files & Modules** | `snake_case.py` | `kebab-case.ts` / `PascalCase.tsx` | `snake_case` |
| **Classes & Types** | `PascalCase` | `PascalCase` | — |
| **Functions & Methods** | `snake_case` | `camelCase` | — |
| **Variables** | `snake_case` | `camelCase` | `snake_case` |
| **Constants** | `UPPER_SNAKE_CASE` | `UPPER_SNAKE_CASE` | — |
| **Tables & Columns** | — | — | `plural_snake_case` / `snake_case` |

## 2. Type Safety & Boundary Validation
- **TypeScript:** `strict: true` and `noUncheckedIndexedAccess: true` are mandatory. The `any` type is forbidden; use `unknown` and narrow with type guards or Zod schemas.
- **Python:** Full type annotations are required on all function signatures and return types. Use Pydantic v2 models with `model_config = ConfigDict(extra="forbid")` for all external inputs.
- **Boundary Rule:** Validate 100% of external data (HTTP requests, query params, webhooks, LLM JSON outputs, environment variables) at the system boundary before passing into application services.

## 3. Error Handling Strategy
- **Domain Exceptions:** Raise explicit, typed domain errors (e.g., `EntityNotFoundError`, `ValidationConflictError`, `ExternalServiceTimeoutError`) inside the Application and Domain layers.
- **No Silent Swallowing:** Empty `catch` or `except Exception: pass` blocks are forbidden. Either handle recovery explicitly, enrich with context and re-raise, or log with stack trace.
- **Transport Mapping:** Translate domain exceptions into HTTP status codes exclusively at the API router/middleware boundary.

## 4. Standard API Response Envelope
All JSON endpoints must return a deterministic envelope structure:

```json
{
  "success": true,
  "data": {},
  "error": null,
  "meta": {
    "request_id": "req_01J9X...",
    "timestamp": "2026-11-28T12:00:00Z"
  }
}
```

On failure (`success: false`), `data` must be `null` and `error` must follow:
```json
{
  "code": "RESOURCE_NOT_FOUND",
  "message": "Human-readable summary without internal stack traces.",
  "details": []
}
```

## 5. Logging & Observability
- Emit structured JSON logs in production; `print()` and stray `console.log()` statements must not be committed.
- Include `request_id` / `trace_id` in all service-level log entries.
- Never log passwords, bearer tokens, API keys, or personally identifiable information (PII).
