---
description: Development setup guide for Cal y Canto — cloning, environment, running both repos locally.
alwaysApply: false
---

# Development Guide — Cal y Canto

## Prerequisites

- Node.js 20 LTS or higher
- npm 9+
- Docker (optional, for MySQL)
- Git

## Workspace Layout

All three repositories should live under the same parent directory:

```
your-workspace/
├── cal-y-canto-agent-docs/   ← this repo (docs hub)
├── services-cal-y-canto/     ← backend
└── frontend-cal-y-canto/     ← frontend
```

## Bootstrap (clone all repos)

```bash
git clone https://github.com/Cal-y-canto-reposteria/cal-y-canto-agent-docs.git
cd cal-y-canto-agent-docs

# Optional: configure clone URLs in bootstrap.env
cp scripts/bootstrap.env.example scripts/bootstrap.env
# Edit bootstrap.env with your credentials if needed

./scripts/bootstrap
```

## Backend (services-cal-y-canto)

```bash
cd ../services-cal-y-canto
npm install
cp .env.template .env
npm run db:generate     # generate Prisma client
npm run start:dev       # starts on port 8000 (ENVIRONMENT=local → memory repos)
```

**Health check:** `curl http://localhost:8000/api-cal-y-canto/health`

**Swagger UI:** `http://localhost:8000/api-cal-y-canto/docs`

**With MySQL (optional):**

```bash
# Start MySQL via Docker
docker compose up -d
# Edit .env: ENVIRONMENT=development
npm run db:migrate
npm run start:dev
```

## Frontend (frontend-cal-y-canto)

```bash
cd ../frontend-cal-y-canto
npm install
cp .env.example .env
npm run dev             # starts on port 5173
```

Open: `http://localhost:5173`

**Admin panel login (development):**

- Email: `admin@caly-canto.com`
- Password: `admin123`

**Without backend (mocked):**

```env
# .env
VITE_ENVIRONMENT=mocked
```

## Workspace Scripts

From `cal-y-canto-agent-docs/`:

```bash
./scripts/pull-all                    # git pull --ff-only on all repos
./scripts/status-all                  # git status on all repos
./scripts/branch-all <branch>         # switch to branch on all repos
./scripts/branch-all <branch> --create  # create + switch on all repos
```

## OpenSpec Workflow

See the full guide (Spanish): [openspec-guide.md](./openspec-guide.md)

```bash
npm install -g @fission-ai/openspec@latest
cd cal-y-canto-agent-docs

/opsx:propose <change-name>    # design a new change
/opsx:apply <change-name>      # implement tasks
/opsx:archive <change-name>    # finalize and archive
/opsx:explore                  # explore/think before proposing
```

## Git Conventions

- Branch names: `feature/<short-description>` or `fix/<short-description>`.
- Commit messages in English, imperative mood: `Add product list endpoint`.
- One focused commit per change. Use the `commit` skill for consistency.
- PRs reviewed before merging to `main`.

## Key URLs

| Service | URL |
| --- | --- |
| Frontend dev | `http://localhost:5173` |
| Backend API | `http://localhost:8000/api-cal-y-canto` |
| Swagger UI | `http://localhost:8000/api-cal-y-canto/docs` |
| MySQL | `localhost:3306` (Docker) |
