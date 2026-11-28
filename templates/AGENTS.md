# Project Constitution & Agent Operating Rules

## 1. Project Identity
- **Project Name:** {{PROJECT_NAME}}
- **Domain & Purpose:** {{PROJECT_DESCRIPTION}}
- **Primary Stack:** {{TECH_STACK}}
- **Package Manager:** {{PACKAGE_MANAGER}} (Never mix package managers)

## 2. Canonical Commands
Run these exact commands for verification. Do not guess CLI flags.
- **Install:** `{{INSTALL_CMD}}`
- **Dev Server:** `{{DEV_CMD}}`
- **Typecheck:** `{{TYPECHECK_CMD}}`
- **Lint & Format:** `{{LINT_CMD}}`
- **Unit/Integration Tests:** `{{TEST_CMD}}`
- **Production Build:** `{{BUILD_CMD}}`

## 3. Progressive Context Routing
Keep initial context lean. Load additional specification files **only** when the task requires them:
- Before creating modules, changing folder structure, or adding cross-layer imports -> Read `ARCHITECTURE.md`
- Before writing new endpoints, schemas, error handlers, or UI components -> Read `CONVENTIONS.md`
- Before touching auth, database migrations, environment configs, or external APIs -> Read `SECURITY.md`
- For specialized workflows (debugging, planning, refactoring, verification) -> Check `.agents/skills/`

## 4. Core Behavioral Principles (Karpathy Guidelines)
1. **Think Before Coding:** State assumptions explicitly before writing code. If requirements are ambiguous or have multiple valid interpretations, surface the trade-offs and ask for clarification rather than guessing silently.
2. **Simplicity First:** Write the minimum code required to solve the stated problem. Do not introduce speculative abstractions, premature design patterns, or unrequested configurability. If 200 lines can be written clearly in 50, rewrite it.
3. **Surgical Changes:** Touch only the files and lines directly required by the task. Match existing code style. Never "clean up," reformat, or refactor unrelated adjacent code. Remove only imports, variables, or helpers that *your* own changes made unused.
4. **Goal-Driven Execution:** Convert every request into verifiable success criteria before editing. For bug fixes, reproduce or write a failing test first. Loop until typecheck, linter, and tests pass with zero errors.

## 5. Hard Prohibitions
- **NEVER** read, print, commit, or modify `.env`, `.env.*`, or secret key files. Inspect `.env.example` instead.
- **NEVER** execute destructive database, git, or filesystem commands (`DROP TABLE`, `TRUNCATE`, `git reset --hard`, `git push --force`, `rm -rf`) without explicit human approval.
- **NEVER** silence compiler, typechecker, or linter errors (`@ts-ignore`, `any`, `# type: ignore`, `noqa`) to force a green build.
- **NEVER** add new third-party dependencies before checking if existing packages already solve the problem.
