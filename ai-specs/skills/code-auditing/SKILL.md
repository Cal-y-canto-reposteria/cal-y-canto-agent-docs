---
name: code-auditing
description: Run a systematic code quality audit for Cal y Canto repositories covering security, performance, type safety, dead code, and architectural compliance.
version: 1.0.0
---

# code-auditing Skill

## Instructions

Run a systematic 6-phase audit of the specified repository or module. At the end, produce a prioritized action plan.

## Input

`$ARGUMENTS`: repository name (`backend`, `frontend`, or a specific module path) and optional audit scope.

## Phases

### Phase 1 — Security

- Hardcoded secrets or credentials (`.env` values in source, test tokens in production code)
- Unprotected endpoints (missing `@Public()` for genuinely public routes vs unintentionally open routes)
- JWT: secret strength, expiry, payload contents
- Input validation: all DTOs have class-validator decorators (backend), all forms validate before submit (frontend)
- CORS configuration

### Phase 2 — Architecture Compliance

**Backend:**
- Domain layer has no NestJS/Prisma imports
- Services inject interfaces (not concrete classes)
- Controllers delegate 100% to services — no business logic
- All Prisma calls isolated in output adapters

**Frontend:**
- Pages never call `httpClient` directly — go through service → repository
- `providerFactory` used for all repository selection
- Token passed as explicit argument (not stored in repository)
- No barrel `index.ts` proliferation

### Phase 3 — Type Safety

- No `any` types
- All TypeScript strict mode violations
- Missing return types on service/repository methods
- Untyped API responses

### Phase 4 — Dead Code

- Unused imports, functions, variables
- Commented-out code blocks
- Stub modules that are no longer placeholders but still return `"ready for implementation"`

### Phase 5 — Performance

**Backend:**
- N+1 query risks in Prisma adapters
- Missing `where` filters causing full-table scans

**Frontend:**
- Missing `React.lazy()` on new pages
- Missing `useMemo/useCallback` where dependencies are unstable
- Large bundle additions (check `package.json` for unexpected deps)

### Phase 6 — Consistency

- Naming conventions (camelCase domain, snake_case DB columns)
- Port interface naming (`*InputServiceInterface`, `*OutputRepositoryInterface`)
- Error response format matches `DomainException.toResponse()` shape

## Output Format

```markdown
## Audit Report — [Scope] — [Date]

### Critical (fix immediately)
...

### High Priority
...

### Medium Priority
...

### Low Priority / Nice to Have
...

### Action Plan
1. ...
2. ...
```

## References

- `docs/backend-standards.md`
- `docs/frontend-standards.md`
- `docs/base-standards.md`
