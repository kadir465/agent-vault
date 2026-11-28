---
name: strict-scope-guard
description: Use before modifying source files, implementing features, or refactoring code to enforce minimal blast radius, YAGNI simplicity, and surgical git diffs.
---

# Strict Scope & Surgical Change Guard

## Objective
Prevent scope creep, speculative over-engineering, and unrelated file modifications by binding every code change to an explicit blast-radius contract and minimal diff discipline.

## Phase 1: Blast-Radius Contract (Pre-Edit Gate)
Before writing or editing any code, state the execution boundary concisely:
1. **Target Files:** List the exact files to be created or modified.
2. **Untouched Boundaries:** Identify adjacent modules, schemas, or public contracts that must remain unchanged.
3. **Explicit Assumptions:** Surface any requirement ambiguity and ask for clarification instead of guessing silently.
- **Escalation Trigger:** If fulfilling the request requires touching a protected path (`ARCHITECTURE.md`), changing a database schema, or breaking a public API signature not specified by the user, **stop and ask for confirmation** before editing.

## Phase 2: YAGNI Simplicity Ladder
Select the lowest-complexity implementation that satisfies the current requirement. Move down this ladder only when concrete evidence demands it:
1. **Reuse First:** Search existing modules and utilities before writing new helper functions.
2. **Inline Before Abstracting:** Keep logic inline; extract a shared helper only after 3 concrete repetitions (Rule of Three).
3. **Flat Control Flow:** Prefer guard clauses and early returns over nested conditionals, inheritance hierarchies, or strategy/factory patterns.
4. **Concrete Over Generic:** Write direct functions with concrete types rather than generic base classes or plugin registries for a single implementation.
5. **No Speculative Config:** Never add unrequested feature flags, environment variables, CLI options, or fallback modes.

## Phase 3: Surgical Diff Discipline
1. **Zero Drive-By Edits:** Touch only the lines required by the task. Never reformat, rename, or reorder imports in untouched regions of a file.
2. **Scoped Cleanup Only:** Remove unused imports, variables, or functions **only** when your own edits made them dead code.
3. **Self-Diff Audit:** Inspect `git diff` prior to completion and verify that every modified hunk directly traces back to the user's stated goal.
