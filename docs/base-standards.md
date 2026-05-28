---
description: Cross-cutting development rules for Cal y Canto — a two-repository bakery web platform. Applies to all AI agents and both domains (backend, frontend).
alwaysApply: true
---

# Cal y Canto — Base Standards

## 1. Project Topology

Cal y Canto is a two-repository TypeScript project for a local artisan bakery.

| Repository | Path (relative to agent-docs) | Domain | Purpose |
| --- | --- | --- | --- |
| `cal-y-canto-agent-docs` | `.` | docs hub | Central documentation, standards, and AI agent specs |
| `services-cal-y-canto` | `../services-cal-y-canto` | backend | NestJS REST API — products, auth, recipes, costs, accounting, contacts |
| `frontend-cal-y-canto` | `../frontend-cal-y-canto` | frontend | React 19 + Vite + Tailwind — public site + internal admin panel |

This file (`docs/base-standards.md`) is the **single cross-cutting source of truth**. All domain standards derive from it and must not contradict it.

## 2. Core Principles

- **Small tasks, one at a time**: Always work in baby steps. Never advance more than one step.
- **Test-Driven Development**: Start with failing tests for any new functionality (TDD), per task details.
- **Type Safety**: All code must be fully typed (TypeScript).
- **Clear Naming**: Use descriptive names for all variables and functions.
- **Incremental Changes**: Prefer focused, reviewable changes over large modifications.
- **Question Assumptions**: Always question assumptions and inferences.
- **Pattern Detection**: Detect and highlight repeated code patterns.
- **Hexagonal Architecture**: Both repos follow ports-and-adapters — domain never depends on framework or infra.

## 3. Language Standards

- **Spanish for domain/business content**: User-facing strings, comments explaining business rules, and end-user documentation are in Spanish.
- **English for technical artifacts**: Code (variables, functions, classes, error messages, logs), git commit messages, test names, configuration files, and AI specs use English.

## 4. Domain Standards

| Domain | Standard file | Agent spec |
| --- | --- | --- |
| Backend | [backend-standards.md](./backend-standards.md) | `ai-specs/agents/backend-developer.md` |
| Frontend | [frontend-standards.md](./frontend-standards.md) | `ai-specs/agents/frontend-developer.md` |
| Documentation | [documentation-standards.md](./documentation-standards.md) | — |

## 5. Domain-to-Agent Mapping

Apply this mapping consistently in all routing, task assignment, and implementation decisions:

- **backend** → `ai-specs/agents/backend-developer.md`
- **frontend** → `ai-specs/agents/frontend-developer.md`

## 6. Technical References

| Reference | File |
| --- | --- |
| Data model (products, future entities) | [data-model.md](./data-model.md) |
| Development setup | [development_guide.md](./development_guide.md) |

## 7. Project Skills

- Skills live in `ai-specs/skills`.
- When a request matches a skill, load and follow the corresponding `SKILL.md` automatically.
- Also load any `references/*.md` files in the skill folder when required.

## 8. Symlink Integrity and Multi-Agent Portability

- **Canonical Source**: `ai-specs` is the canonical source. `.claude/skills/` and `.cursor/skills/` reference via symlinks.
- **Update Safety**: After renaming/moving any file, update all impacted symlinks before closing the change.
- **New Artifacts**: New skills/agents in `ai-specs` must be symlinked into `.claude/` and `.cursor/`.
- **Completion Gate**: A change is incomplete if it leaves broken symlinks or stale targets.

## 9. Mandatory OpenSpec Artifact Updates for Post-Apply Changes

When a fix/change appears after `opsx:apply` and before `opsx:archive`, treat it as a spec update first.

Required order:

1. Update affected OpenSpec artifacts (`tasks.md`, specs, design). Integrate changes into the original design, not as separate "bugfix" tasks.
2. If artifact regeneration is needed, run the corresponding OpenSpec step before coding.
3. Implement code only after artifacts reflect the updated request.
4. Re-run verification before archiving.
