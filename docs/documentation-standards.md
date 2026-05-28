---
description: Standards and best practices for technical documentation in Cal y Canto — structure, update process, multi-repo discovery, and language rules.
alwaysApply: true
---

# Documentation Standards — Cal y Canto

## Introduction

**Technical documentation** covers data models, READMEs, API specs, and any markdown describing how Cal y Canto is structured and operates.

**AI specs** refers to documents that guide AI agents in behavior, planning, coding, and operating within this project. This includes standards, conventions, and agent-specific guidance.

## General Rules

- **Business content in Spanish**: User-facing strings, domain comments, and end-user docs in Spanish.
- **Technical artifacts in English**: Code, test names, commit messages, config files, and all AI specs in English.

## Multi-Repo Structure

Cal y Canto consists of three repositories. Documentation lives in this repo (`cal-y-canto-agent-docs`) and references sibling repos explicitly.

| Repository | Relative Path | Purpose |
| --- | --- | --- |
| `cal-y-canto-agent-docs` | `.` | Central documentation hub — this repo |
| `services-cal-y-canto` | `../services-cal-y-canto` | Backend API — NestJS REST service |
| `frontend-cal-y-canto` | `../frontend-cal-y-canto` | Frontend — React 19 + Vite + Tailwind |

All paths in documentation must be **relative to the root of `cal-y-canto-agent-docs`**.

## Domain-to-Agent Mapping

| Domain | Standard | Agent spec |
| --- | --- | --- |
| backend | `docs/backend-standards.md` | `ai-specs/agents/backend-developer.md` |
| frontend | `docs/frontend-standards.md` | `ai-specs/agents/frontend-developer.md` |

Workflow guidance: `ai-specs/skills/`

## Mandatory Update Process

Before any commit, or when documenting a change, **review which files need updating**:

- **Data model changes** → update `docs/data-model.md`
- **Backend library, ORM, or infra changes** → update `docs/backend-standards.md`
- **Frontend library, routing, or build changes** → update `docs/frontend-standards.md`
- **Documentation process changes** → update this file
- **OpenSpec workflow or command changes** → update `docs/openspec-guide.md`
- **New module or endpoint** → update `docs/data-model.md` and the corresponding repo `docs/` folder

Update each file in English, maintaining consistency.

## Each Repository's Own docs/

Each sibling repo maintains its own `docs/` folder for repo-specific content (setup, API contracts, OpenAPI guide, etc.):

- `../services-cal-y-canto/docs/` — setup, architecture, endpoints, DB, auth, environment, OpenAPI
- `../frontend-cal-y-canto/docs/` — setup, architecture, modules, routing, environment, API integration

This `cal-y-canto-agent-docs/docs/` folder holds **cross-cutting standards** shared by both repos.

## Documented Gaps

The following items are not yet implemented and must be created before related work can proceed:

| Gap | Impact |
| --- | --- |
| `docs/api-spec.yml` | No OpenAPI YAML for the full API contract in this hub |
| `../services-cal-y-canto/ai-specs/` | No AI specs directory in the backend repo |
| `../frontend-cal-y-canto/ai-specs/` | No AI specs directory in the frontend repo |

When a gap is resolved, remove it from this table and from `openspec/config.yaml`.
