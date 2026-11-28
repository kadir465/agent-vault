---
name: project-bootstrapper
description: Use when initializing a new project, onboarding an agent into an existing codebase, or populating {{PLACEHOLDER}} variables in AGENTS.md and ARCHITECTURE.md.
---

# Project Bootstrapper Protocol

## Objective
Inspect the target repository safely, extract verified toolchain commands and architectural boundaries, and populate `AGENTS.md` and `ARCHITECTURE.md` without guessing or exposing secrets.

## Phase 1: Safe Read-Only Reconnaissance
Inspect the repository root and top 2 directory levels. Do **not** read `.env`, `.env.*`, or credential files; inspect `.env.example` only.
1. **Detect Stack & Package Manager (from lockfiles first):**
   - Python: `pyproject.toml`, `uv.lock`, `poetry.lock`, `requirements.txt`
   - Node/TS: `package.json`, `pnpm-lock.yaml`, `bun.lockb`, `package-lock.json`, `tsconfig.json`
   - Infrastructure: `Dockerfile`, `docker-compose.yml`, `Makefile`, `.github/workflows/*.yml`
2. **Map Directory Boundaries:** Identify where presentation (routers/UI), application services, domain models, infrastructure/DB, and tests live.

## Phase 2: Canonical Command Extraction
Extract exact commands from `package.json` scripts, `pyproject.toml` tool sections, `Makefile`, or CI workflows.
- **Anti-Hallucination Rule:** Never invent commands or flags. If a check (e.g., typecheck or test suite) does not exist in the repository yet, record it as `Not configured yet` and flag it in the final summary.
- **Package Manager Lock:** Specify the exact runner prefix (e.g., `uv run pytest`, `pnpm typecheck`) so agents never invoke conflicting global binaries.

## Phase 3: Template Population & Cross-Agent Bridging
1. **Populate `AGENTS.md`:** Replace all `{{PROJECT_NAME}}`, `{{PROJECT_DESCRIPTION}}`, `{{TECH_STACK}}`, `{{PACKAGE_MANAGER}}`, and `{{*_CMD}}` placeholders with verified values. Keep the file under 150 lines.
2. **Populate `ARCHITECTURE.md`:** Fill `{{SYSTEM_ARCHITECTURE_SUMMARY}}`, `{{DIRECTORY_STRUCTURE}}` (max depth 2), and `{{PROTECTED_PATHS}}` (e.g., `migrations/`, `infra/`, lockfiles).
3. **Create Tool Compatibility Bridges:** Ensure multi-agent compatibility without duplicating rules:
   - If `CLAUDE.md` does not exist, create it containing `@AGENTS.md`.
   - If `GEMINI.md` does not exist, create it containing `@AGENTS.md`.

## Phase 4: Verification & Sign-Off
Before finishing, present a concise table of:
1. Detected package manager and canonical commands.
2. Identified protected directories.
3. Missing quality gates (e.g., missing linter or typecheck config) recommended for setup.
Ask the user to confirm the populated `AGENTS.md` before starting feature work.
