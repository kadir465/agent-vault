---
name: verification-gate
description: Use before claiming any task, bug fix, refactoring, or feature is complete, and before creating commits or pull requests. Enforces a 5-stage verification pipeline (Diff Audit, Typecheck, Linter, Test Suite, Smoke Build) and requires fresh terminal evidence.
---

# Verification Gate Protocol

## Iron Law
**Untested code is broken code.** Never claim a task is complete, fixed, or ready for review based on mental simulation, partial checks, or prior test runs. Every completion claim requires fresh command execution evidence captured *after* the final file edit.

---

## Phase 0: Pre-Flight Command Resolution
Before running any check, read `AGENTS.md` (Section 2: Canonical Commands) to retrieve the exact project commands.
- **Zero Flag Guessing:** Run the exact runner and flags specified in `AGENTS.md` (e.g., `uv run pytest`, `pnpm typecheck`).
- **Unconfigured Gates:** If a stage is explicitly marked `Not configured yet` in `AGENTS.md`, record it as `SKIPPED (Not configured in AGENTS.md)` in the final report. Do not invent ad-hoc commands.

---

## Phase 1: The 5-Stage Sequential Pipeline
Execute these five stages in strict order. If any stage fails, **halt immediately**—do not proceed to subsequent stages until the failure is resolved.

### Stage 1: Diff & Hygiene Audit
Inspect working tree state (`git status` and `git diff`) to verify cleanliness before running compilers:
1. **Secret & Artifact Check:** Confirm no `.env`, `.env.*`, credential files, or unintended lockfile/binary changes are modified or untracked.
2. **Debug Residue Check:** Scan changed hunks for leftover `print()`, `console.log()`, `debugger`, `breakpoint()`, or commented-out dead code blocks.
3. **Scope Alignment:** Confirm every modified hunk traces directly to the requested task (`strict-scope-guard`).

### Stage 2: Static Typecheck
Run the project's canonical typechecker (e.g., `tsc --noEmit`, `mypy`, `pyright`).
- **Pass Criteria:** Exit code `0` with zero errors.
- **Anti-Bypass Rule:** You must fix underlying type mismatches. Adding `@ts-ignore`, `@ts-expect-error`, `as any`, or `# type: ignore` to silence errors is strictly forbidden.

### Stage 3: Linter & Formatting Check
Run the project's canonical linter and format check (e.g., `ruff check`, `eslint`, `prettier --check`).
- **Pass Criteria:** Exit code `0` with zero lint errors or formatting drift.
- **Anti-Bypass Rule:** Do not suppress rules with `# noqa` or `eslint-disable` comments unless explicitly justified by a documented framework limitation.

### Stage 4: Automated Test Suite
1. **Targeted Run:** Execute tests covering the modified modules first for rapid feedback.
2. **Regression & Full Suite Run:** Execute the full unit and integration test suite (`AGENTS.md` Test command) to catch cross-module regressions.
3. **Bug-Fix Verification Rule:** For bug fixes, confirm that the new regression test failed prior to the fix and passes after.
4. **Anti-Bypass Rule:** Never delete existing assertions, weaken test expectations, or apply `@pytest.mark.skip` / `it.skip` to force a passing suite.

### Stage 5: Smoke Build & Runtime Sanity Check
Verify that the application builds and boots cleanly without missing imports, broken bundling, or invalid configuration:
- Run the canonical production build command (e.g., `pnpm build`, `vite build`) or runtime import/config check (e.g., `docker compose config`, `uv run python -c "import app.main"`).
- **Pass Criteria:** Exit code `0` with zero unresolved module or build errors.

---

## Phase 2: Failure Recovery & Circuit Breaker
1. **Full Restart on Edit:** Any code edit made to fix a failure in Stage 2–5 invalidates earlier checks. After applying a fix, **restart the pipeline from Stage 1**.
2. **Root-Cause Discipline:** Read the complete stderr/stdout trace before editing. If the failure cause is non-obvious, invoke `systematic-debugger` rather than guessing.
3. **2-Attempt Circuit Breaker:** If the same verification stage fails twice after attempted fixes, **stop editing immediately**. Present the exact command run, the full error output, the two hypotheses tested, and ask the user for direction.

---

## Anti-Patterns: Rejected vs. Accepted Completion Claims

- **REJECTED (Speculative Claim):**
  > "I have updated the authentication service and added the validation schema. The logic handles edge cases properly, so everything should work as expected."
- **ACCEPTED (Evidence-Backed Claim):**
  > Emits the structured Verification Evidence Report below containing exact commands, exit codes (`0`), test counts, and build confirmation.

---

## Mandatory Verification Evidence Report
Before concluding any coding task, emit this exact report block populated with actual terminal results:

```markdown
### Verification Evidence Report
- **Stage 1 — Diff & Hygiene Audit:** [PASS / FAIL] — `<command>` (Changed files: `<count>`, Debug residue: `0`, Secrets exposed: `0`)
- **Stage 2 — Static Typecheck:** [PASS / FAIL / SKIPPED] — `<command>` (Exit code: `<0|N>`, Errors: `<count>`)
- **Stage 3 — Linter & Format:** [PASS / FAIL / SKIPPED] — `<command>` (Exit code: `<0|N>`, Warnings/Errors: `<count>`)
- **Stage 4 — Test Suite:** [PASS / FAIL / SKIPPED] — `<command>` (Exit code: `<0|N>`, Passed: `<X>/<X>`, New tests added: `<count>`)
- **Stage 5 — Smoke Build:** [PASS / FAIL / SKIPPED] — `<command>` (Exit code: `<0|N>`)
- **Overall Gate Status:** [VERIFIED READY / BLOCKED]
```
```
