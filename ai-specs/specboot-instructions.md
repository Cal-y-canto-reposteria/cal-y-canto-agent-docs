# Cal y Canto — Agent Docs (Specboot)

This repository is the documentation and AI agent configuration hub for the Cal y Canto bakery platform.

## Structure

- `docs/` — Cross-cutting technical standards (single source of truth)
- `ai-specs/agents/` — Agent role definitions for backend and frontend
- `ai-specs/skills/` — Reusable workflow skills
- `openspec/` — OpenSpec multi-repo change management
- `scripts/` — Workspace management scripts (bootstrap, pull-all, etc.)

## Key Files

- `docs/base-standards.md` — Start here. Cross-cutting principles for all agents.
- `docs/backend-standards.md` — Backend (services-cal-y-canto) standards.
- `docs/frontend-standards.md` — Frontend (frontend-cal-y-canto) standards.
- `docs/data-model.md` — Current and planned domain entities.
- `openspec/config.yaml` — OpenSpec configuration with multi-repo context.

## Repositories

| Repo | Path | Domain |
| --- | --- | --- |
| `cal-y-canto-agent-docs` | `.` | Docs hub |
| `services-cal-y-canto` | `../services-cal-y-canto` | Backend |
| `frontend-cal-y-canto` | `../frontend-cal-y-canto` | Frontend |

No serverless layer in Cal y Canto.

## Workflow

1. `/opsx:propose <name>` — Design the change (proposal + design + tasks)
2. `/opsx:apply <name>` — Implement tasks one by one
3. `/opsx:archive <name>` — Archive after verification
