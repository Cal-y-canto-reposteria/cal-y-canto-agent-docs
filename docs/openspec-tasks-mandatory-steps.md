---
description: Enforce mandatory steps from openspec/config.yaml when creating tasks.md artifacts — ensures agents run all required tests and documentation steps.
alwaysApply: true
---

# OpenSpec Tasks: Mandatory Steps

When creating or updating `tasks.md` artifacts in any OpenSpec change for Cal y Canto, you MUST follow these rules.

## 1. Read openspec/config.yaml First

**BEFORE** creating or updating any `tasks.md`, read `openspec/config.yaml` to understand:

- Domain-specific mandatory steps for backend and frontend
- Branch naming conventions
- Task structure requirements
- Testing and documentation requirements

## 2. Mandatory Steps (all tasks.md)

Every `tasks.md` must include these steps in order:

### Step 0 — Create Feature Branch (ALWAYS FIRST)

- Branch naming: `feature/<change-name>`
- Create and switch to the branch before any code changes.

### Mandatory Steps (include in every task set)

- **Step N**: Review and update existing unit tests that cover the modified module.
- **Step N+1**: Run unit tests and verify expected behavior (report pass/fail counts).
- **Step N+2**: Manual endpoint testing with `curl` — **the agent MUST execute these itself**.
- **Step N+3**: Update technical documentation (affected `docs/` files in the sibling repo and in this hub if standards changed).

## 3. Manual Testing Requirements — Agent Must Execute

**The agent (AI) must perform all manual testing steps itself. Never delegate to the user.**

### Step N+1 — Run Unit Tests

Agent responsibilities:

1. Ensure required services are available (for backend: check if `ENVIRONMENT=local` is active so no DB is needed).
2. Run targeted unit tests for modified modules first.
3. Run the broader test suite.
4. Report: total tests, passed, failed, skipped, runtime.

### Step N+2 — Manual Endpoint Testing

For **backend changes** — the agent must run `curl` commands:

```bash
# Health
curl http://localhost:8000/api-cal-y-canto/health

# Auth
curl -X POST http://localhost:8000/api-cal-y-canto/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@caly-canto.com","password":"admin123"}'

# Authenticated request
TOKEN=$(curl -s -X POST .../auth/login -d '...' | jq -r '.accessToken')
curl -H "Authorization: Bearer $TOKEN" http://localhost:8000/api-cal-y-canto/<endpoint>
```

For **frontend changes** — the agent must verify:

1. Dev server starts without errors (`npm run dev`).
2. Affected routes render correctly (check console for errors).
3. Public and protected routes behave as expected.

## 4. Backend Task Template

```markdown
## Step 0: Create feature branch
- [ ] git checkout -b feature/<change-name>

## Step 1: [Implementation task]
- [ ] ...

## Step N: Update existing unit tests
- [ ] Review tests in `src/modules/<module>/`
- [ ] Update any tests affected by the changes

## Step N+1: Run unit tests
- [ ] npm run test -- --testPathPattern=<module>
- [ ] Verify: all tests pass, no regressions

## Step N+2: Manual endpoint testing (agent executes)
- [ ] Start dev server: npm run start:dev
- [ ] Test affected endpoints with curl
- [ ] Verify correct status codes and response bodies

## Step N+3: Update documentation
- [ ] Update ../services-cal-y-canto/docs/ if needed
- [ ] Update docs/data-model.md if schema changed
- [ ] Update docs/backend-standards.md if conventions changed
```

## 5. Frontend Task Template

```markdown
## Step 0: Create feature branch
- [ ] git checkout -b feature/<change-name>

## Step 1: [Implementation task]
- [ ] ...

## Step N: Update existing unit/component tests
- [ ] Review tests for affected modules
- [ ] Update tests as needed

## Step N+1: Run unit tests
- [ ] npm run test
- [ ] Verify: all tests pass

## Step N+2: Manual UI verification (agent executes)
- [ ] npm run dev
- [ ] Navigate to affected routes
- [ ] Verify expected behavior, no console errors

## Step N+3: Update documentation
- [ ] Update ../frontend-cal-y-canto/docs/ if needed
- [ ] Update docs/frontend-standards.md if conventions changed
```

## 6. Domain Labels

Prefix each task section with its domain:

- `[backend]` — work in `services-cal-y-canto`
- `[frontend]` — work in `frontend-cal-y-canto`
- `[docs]` — work in `cal-y-canto-agent-docs`

If the change spans both domains, include labeled sections for each.
