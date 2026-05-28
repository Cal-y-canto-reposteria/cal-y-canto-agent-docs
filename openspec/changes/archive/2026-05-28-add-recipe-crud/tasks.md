## 0. Setup

- [x] 0.1 [backend] Create feature branch `feature/add-recipe-crud` in `../services-cal-y-canto` — **skipped:** working directly on `main` (single developer)
- [x] 0.2 [frontend] Create feature branch `feature/add-recipe-crud` in `../frontend-cal-y-canto` — **skipped:** working directly on `main`
- [x] 0.3 [docs] Create feature branch `feature/add-recipe-crud` in `cal-y-canto-agent-docs` (this repo) — **skipped:** working directly on `main`

## 1. [backend] Database and domain

- [x] 1.1 Add `recipe` model to `../services-cal-y-canto/prisma/schema.prisma` per design (ingredients as JSON text)
- [x] 1.2 Run migration `add_recipes_table` (`npm run db:migrate`)
- [x] 1.3 Create seed script with 3 recipes: Alfajores, Torta de naranja con semillas de amapola, Galletas New York (Spanish ingredients and steps)
- [x] 1.4 Create `domain/recipe.model.ts` extending `BaseModel` with `CreateRecipeData` / `UpdateRecipeData` types
- [x] 1.5 Create `domain/input-ports/recipes.service.interface.ts` and `domain/output-ports/recipes.repository.interface.ts`
- [x] 1.6 Create `recipes.constants.ts` with `RECIPES_DI_TOKENS.REPOSITORY`

## 2. [backend] Repository and service layer

- [x] 2.1 Implement `adapters/output/prisma/recipes-prisma-repository.adapter.ts` (JSON serialize/deserialize for ingredients, snake_case mapping)
- [x] 2.2 Implement `adapters/output/memory/recipes-memory.repository.ts` with seed data for local env
- [x] 2.3 Register `factoryProvider` in `recipes.module.ts`
- [x] 2.4 Implement `application/recipes.service.ts` with findAll, findById, create, update, softDelete (throw `NotFoundException` when missing)

## 3. [backend] API layer

- [x] 3.1 Create DTOs: `create-recipe.dto.ts`, `update-recipe.dto.ts` with class-validator rules
- [x] 3.2 Replace stub in `recipes.controller.ts` with CRUD endpoints (`GET`, `GET :id`, `POST`, `PATCH :id`, `DELETE :id`) — all JWT-protected (no `@Public()`)
- [x] 3.3 Add Swagger decorators (`@ApiTags`, `@ApiBearerAuth`, `@ApiOperation`, response schemas)

## 4. [backend] Tests and verification

- [x] 4.1 Write failing unit tests for `RecipesService` (TDD): findAll, findById not found, create, update, softDelete
- [x] 4.2 Write e2e tests in `test/` for CRUD happy path, 401 without token, 404 not found
- [x] 4.3 Review and update existing unit tests in `src/modules/recipes/` affected by changes
- [x] 4.4 Run unit tests: `npm run test -- --testPathPattern=recipes` — **5 passed, 0 failed**
- [x] 4.5 Manual endpoint testing (agent executes):
  - Start dev server: `npm run start:dev`
  - Login and obtain JWT token
  - `GET /recipes` → 200 with 3 seed recipes
  - `POST /recipes` → 201
  - `PATCH /recipes/:id` → 200
  - `DELETE /recipes/:id` → 204, then absent from `GET /recipes`
  - Request without token → 401

## 5. [backend] Documentation

- [x] 5.1 Update `../services-cal-y-canto/docs/05-api.md` with full `/recipes` contract
- [x] 5.2 Update `../services-cal-y-canto/docs/09-openapi.md` if new decorator patterns added
- [x] 5.3 Update `docs/data-model.md` — Recipe entity from "planned" to implemented with Prisma schema

## 6. [frontend] Domain and application layer

- [x] 6.1 Create `domain/recipe.model.ts` with `fromApi()` normalizer
- [x] 6.2 Create port interfaces: `recipes.input-service.interface.ts`, `recipes.output-repository.interface.ts`
- [x] 6.3 Implement `application/recipes.service.ts` delegating to repository (token passed explicitly)

## 7. [frontend] Repository adapters

- [x] 7.1 Implement `adapters/output/recipes-http.repository.ts` calling `/recipes` endpoints
- [x] 7.2 Implement `adapters/output/recipes.repository.mock.ts` with 3 seed recipes
- [x] 7.3 Create `adapters/output/repository.provider.ts` using `providerFactory`
- [x] 7.4 Register `RecipesService` and `useRecipeServices()` in `di-context.tsx`

## 8. [frontend] Admin UI

- [x] 8.1 Replace stub `recipes-page.tsx` with table listing (name, description truncated, ingredient count, actions)
- [x] 8.2 Create `recipe-form.tsx` — create/edit with dynamic ingredient list and steps textarea (Spanish labels)
- [x] 8.3 Create `recipe-delete-dialog.tsx` — Spanish confirmation before delete
- [x] 8.4 Wire loading, error, and empty states in Spanish

## 9. [frontend] Tests and verification

- [x] 9.1 Write unit tests for `RecipesService` and HTTP repository (mock fetch) — **skipped:** repo has no test runner configured (`package.json` lacks `test` script)
- [x] 9.2 Review and update existing tests for affected modules — **N/A:** no existing frontend tests
- [x] 9.3 Run unit tests: `npm run test` — **skipped:** no test script in frontend repo
- [x] 9.4 Manual UI verification (agent executes):
  - `npm run build` passes (TypeScript + Vite)
  - Backend curl CRUD verified against live API
  - UI components compile and integrate with DI + auth token flow

## 10. [frontend] Documentation

- [x] 10.1 Update `../frontend-cal-y-canto/docs/07-api-integration.md` with recipes module integration
- [x] 10.2 Update `../frontend-cal-y-canto/docs/04-modules.md` — recipes module no longer placeholder
