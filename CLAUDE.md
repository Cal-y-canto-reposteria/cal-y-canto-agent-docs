---
description: Development rules and guidelines for Cal y Canto — applies to all AI agents (Claude, Cursor, Codex, Gemini, etc.).
alwaysApply: true
---

## 1. Core Principles

- **Small tasks, one at a time**: Always work in baby steps, one at a time. Never go forward more than one step.
- **Test-Driven Development**: Start with failing tests for any new functionality (TDD), according to the task details.
- **Type Safety**: All code must be fully typed (TypeScript strict mode).
- **Clear Naming**: Use clear, descriptive names for all variables and functions.
- **Incremental Changes**: Prefer incremental, focused changes over large, complex modifications.
- **Question Assumptions**: Always question assumptions and inferences.
- **Pattern Detection**: Detect and highlight repeated code patterns.
- **Hexagonal Architecture**: All modules follow ports-and-adapters pattern — domain never depends on framework or infrastructure.

## 2. Language Standards

- **Spanish for domain/business content**: User-facing strings, comments explaining business rules, and documentation visible to the end-user are in Spanish.
- **English for technical artifacts**: Code (variables, functions, classes, error messages, log messages), git commit messages, test names, configuration files, and AI specs are in English.

## 3. Specific Standards

For detailed standards specific to each domain, refer to:

- [Backend Standards](./docs/backend-standards.md) — NestJS, Prisma, MySQL, JWT, testing, security
- [Frontend Standards](./docs/frontend-standards.md) — React 19, Vite, Tailwind, hexagonal architecture, routing
- [Documentation Standards](./docs/documentation-standards.md) — structure, formatting, multi-repo maintenance
- [OpenSpec Tasks Mandatory Steps](./docs/openspec-tasks-mandatory-steps.md) — required checklist for OpenSpec `tasks.md`

## 4. Project Skills

- Skills live in `ai-specs/skills`.
- When a request matches a skill, load and follow the corresponding `SKILL.md` automatically before continuing.
- Also load any referenced files in the skill folder (e.g., `references/*.md`) when the skill requires them.

## 5. Symlink Integrity and Multi-Agent Portability

- **Canonical Source**: Keep reusable artifacts in `ai-specs` as the canonical source. Agent-specific paths (`.claude` and `.cursor`) reference them through symlinks.
- **Update Safety**: Whenever a file is renamed, moved, or its suffix changes, verify and update all impacted symlinks before considering the change complete.
- **New Artifact Linking**: When creating a new skill or agent in `ai-specs`, create the corresponding symlink from `.claude/skills/` and `.cursor/skills/`.
- **Completion Gate**: A change is incomplete if it leaves broken symlinks or duplicated canonical artifacts across agent folders.

## 6. Mandatory OpenSpec Artifact Updates for Post-Apply Changes

When a new fix/change request appears after `opsx:apply` and before `opsx:archive`, agents must treat it as a spec update first — not an informal quick fix.

Required order:

1. Update the affected OpenSpec change artifacts (scenarios, requirements/specs, `tasks.md`). Do not add tasks as "bugfixes" — add them to the proper section of the original design.
2. If artifact regeneration is needed, run the corresponding OpenSpec step before coding.
3. Implement code only after artifacts reflect the new request.
4. Re-run verification against the updated artifacts before archiving.
