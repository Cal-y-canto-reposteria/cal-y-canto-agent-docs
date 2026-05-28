# Cal y Canto — Agent Docs

Central documentation, standards, and AI agent configuration hub for the **Cal y Canto** bakery web platform.

Cal y Canto is a two-repository TypeScript project:

| Repository | Path (relative to this repo) | Purpose |
| --- | --- | --- |
| `cal-y-canto-agent-docs` | `.` | Documentation hub, standards, AI specs |
| `services-cal-y-canto` | `../services-cal-y-canto` | NestJS REST API — products, auth, recipes, costs, accounting, contacts |
| `frontend-cal-y-canto` | `../frontend-cal-y-canto` | React 19 + Vite + Tailwind — public site and internal admin panel |

## Repository Structure

```
.
├── docs/                          # Technical standards (single source of truth)
│   ├── base-standards.md          # Cross-cutting principles for all agents
│   ├── backend-standards.md       # NestJS + Prisma + MySQL standards
│   ├── frontend-standards.md      # React 19 + Vite + Tailwind standards
│   ├── documentation-standards.md # Docs structure and maintenance
│   ├── data-model.md              # Domain entities and DB schema
│   ├── development_guide.md       # Setup and workflow guide
│   ├── openspec-guide.md          # Guía OpenSpec (flujo, CLI, capacidades)
│   └── openspec-tasks-mandatory-steps.md
├── ai-specs/
│   ├── agents/                    # Agent role definitions
│   │   ├── backend-developer.md
│   │   └── frontend-developer.md
│   └── skills/                    # Reusable workflow skills
│       ├── commit/
│       ├── enrich-us/
│       ├── update-docs/
│       └── ...
├── openspec/
│   └── config.yaml                # OpenSpec multi-repo configuration
├── scripts/                       # Workspace management scripts
│   ├── bootstrap                  # Clone sibling repos
│   ├── pull-all                   # Pull latest on all repos
│   ├── branch-all                 # Switch/create branch on all repos
│   └── status-all                 # Git status on all repos
├── AGENTS.md                      # Generic agent config (all copilots)
├── CLAUDE.md                      # Claude/Cursor config
├── codex.md                       # GitHub Copilot/Codex config
└── GEMINI.md                      # Gemini config
```

## Multi-Copilot Support

All agent config files (`AGENTS.md`, `CLAUDE.md`, `codex.md`, `GEMINI.md`) contain the same rules. They point to `docs/base-standards.md` as the single cross-cutting source of truth.

## Quick Start

### 1. Install OpenSpec

```bash
npm install -g @fission-ai/openspec@latest
```

### 2. Clone the workspace

```bash
git clone https://github.com/Cal-y-canto-reposteria/cal-y-canto-agent-docs.git
cd cal-y-canto-agent-docs
cp scripts/bootstrap.env.example scripts/bootstrap.env
# Edit bootstrap.env with your GitHub credentials if needed
./scripts/bootstrap
```

### 3. Install dependencies

```bash
npm install
```

### 4. Verify setup

```bash
# Backend
cd ../services-cal-y-canto && npm install && npm run start:dev

# Frontend
cd ../frontend-cal-y-canto && npm install && npm run dev
```

## OpenSpec (desarrollo guiado por especificaciones)

OpenSpec vive en **este repositorio**. El diseño de features (proposal, specs, design, tasks) se hace aquí; el código se implementa en `services-cal-y-canto` y `frontend-cal-y-canto`.

**Guía completa (conducto regular, CLI, capacidades del framework):** [docs/openspec-guide.md](./docs/openspec-guide.md)

### Flujo rápido

```text
/enrich-us <idea>              # opcional — ticket listo para implementar
/opsx:explore                  # opcional — explorar antes de comprometer alcance
/opsx:propose <change-name>    # diseño: proposal + specs + design + tasks
/opsx:apply <change-name>      # implementar tarea por tarea en los repos de código
/opsx:archive <change-name>    # archivar y fusionar specs vivas
/commit                        # opcional — commit + PR
```

```bash
npm install -g @fission-ai/openspec@latest   # CLI (desde la raíz de este repo)
openspec list
openspec status --change <change-name>
```

## Skills

Skills live in `ai-specs/skills/` and are symlinked to `.cursor/skills/` and `.claude/skills/`. The most useful ones are:

| Skill | Description |
| --- | --- |
| `enrich-us` | Enhance a vague user story into an implementation-ready ticket |
| `commit` | Create focused commits and PRs following project standards |
| `update-docs` | Update technical documentation after implementing changes |
| `code-auditing` | Systematic quality audit (security, performance, dead code) |

## Workspace Scripts

```bash
./scripts/bootstrap      # Clone repos listed in bootstrap.env
./scripts/pull-all       # Pull latest on all repos
./scripts/branch-all <branch> [--create]  # Switch/create branch across all repos
./scripts/status-all     # Quick git status for all repos
```

## Repositories

- [cal-y-canto-agent-docs](https://github.com/Cal-y-canto-reposteria/cal-y-canto-agent-docs) — this repo
- [services-cal-y-canto](https://github.com/Cal-y-canto-reposteria/services-cal-y-canto)
- [frontend-cal-y-canto](https://github.com/Cal-y-canto-reposteria/frontend-cal-y-canto)
