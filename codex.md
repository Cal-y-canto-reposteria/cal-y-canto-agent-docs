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
