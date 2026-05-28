# admin-recipe-crud Specification

## Purpose
TBD - created by archiving change add-recipe-crud. Update Purpose after archive.
## Requirements
### Requirement: Recipe entity persisted in database

The system SHALL store recipes in a MySQL table `recipes` with columns: `id`, `name`, `description`, `ingredients` (JSON text), `steps`, `is_active`, `created_at`, `updated_at`.

#### Scenario: Database schema exists after migration

- **WHEN** the Prisma migration `add_recipes_table` is applied
- **THEN** the `recipes` table exists with all required columns and constraints

#### Scenario: Seed data contains three initial recipes

- **WHEN** the database seed runs after migration
- **THEN** exactly three active recipes exist: "Alfajores", "Torta de naranja con semillas de amapola", and "Galletas New York", each with non-empty `ingredients` and `steps`

### Requirement: List active recipes via API

The system SHALL expose `GET /api-cal-y-canto/recipes` returning all recipes where `is_active = true`, ordered by `created_at` descending. The endpoint MUST require a valid JWT Bearer token.

#### Scenario: Authenticated admin lists recipes

- **WHEN** a request includes a valid JWT Bearer token
- **THEN** the response status is `200` and the body is a JSON array of recipe objects in camelCase

#### Scenario: Unauthenticated request rejected

- **WHEN** a request has no Authorization header or an invalid token
- **THEN** the response status is `401`

### Requirement: Get recipe by id via API

The system SHALL expose `GET /api-cal-y-canto/recipes/:id` returning a single recipe. The endpoint MUST require JWT.

#### Scenario: Recipe found

- **WHEN** a valid JWT request targets an existing recipe id
- **THEN** the response status is `200` with the full recipe object

#### Scenario: Recipe not found

- **WHEN** a valid JWT request targets a non-existent id
- **THEN** the response status is `404` with a DomainException-formatted body

### Requirement: Create recipe via API

The system SHALL expose `POST /api-cal-y-canto/recipes` accepting `name` (required), `description` (optional), `ingredients` (required array, min 1 non-empty string), `steps` (required, min 10 chars), and `isActive` (optional, default true). The endpoint MUST require JWT.

#### Scenario: Valid recipe created

- **WHEN** a valid JWT request sends a valid payload
- **THEN** the response status is `201` with the created recipe object including generated `id`, `createdAt`, and `updatedAt`

#### Scenario: Invalid payload rejected

- **WHEN** a valid JWT request sends empty `name`, empty `ingredients`, or `steps` shorter than 10 characters
- **THEN** the response status is `400`

### Requirement: Update recipe via API

The system SHALL expose `PATCH /api-cal-y-canto/recipes/:id` accepting partial updates of any recipe field. The endpoint MUST require JWT.

#### Scenario: Partial update succeeds

- **WHEN** a valid JWT request sends `{ "name": "Nuevo nombre" }` for an existing recipe
- **THEN** the response status is `200` with the updated recipe object reflecting the change

#### Scenario: Update non-existent recipe

- **WHEN** a valid JWT request targets a non-existent id
- **THEN** the response status is `404`

### Requirement: Soft delete recipe via API

The system SHALL expose `DELETE /api-cal-y-canto/recipes/:id` setting `is_active = false`. The endpoint MUST require JWT and return `204 No Content` on success.

#### Scenario: Recipe soft deleted

- **WHEN** a valid JWT request deletes an existing active recipe
- **THEN** the response status is `204` and the recipe no longer appears in `GET /recipes`

#### Scenario: Delete non-existent recipe

- **WHEN** a valid JWT request targets a non-existent id
- **THEN** the response status is `404`

### Requirement: Admin panel displays recipe list

The frontend SHALL render a table of recipes at `/panel/recetas` for authenticated admin users, fetching data from `GET /recipes`.

#### Scenario: Authenticated admin sees recipe table

- **WHEN** an authenticated user navigates to `/panel/recetas`
- **THEN** a table displays recipe name, truncated description, ingredient count, and edit/delete actions

#### Scenario: Loading and error states

- **WHEN** recipes are loading or the API returns an error
- **THEN** the page displays "Cargando recetas..." or a Spanish error message respectively

### Requirement: Admin panel create and edit recipes

The frontend SHALL provide a form to create and edit recipes with fields: name, description (optional), dynamic ingredient list, and steps textarea. Protected operations MUST pass the JWT token explicitly.

#### Scenario: Create recipe from panel

- **WHEN** the admin submits a valid new recipe form
- **THEN** the recipe appears in the table without a full page reload

#### Scenario: Edit recipe from panel

- **WHEN** the admin edits an existing recipe and saves
- **THEN** the updated values are visible in the table

### Requirement: Admin panel delete recipe with confirmation

The frontend SHALL show a Spanish confirmation dialog before deleting a recipe and call `DELETE /recipes/:id` on confirm.

#### Scenario: Confirmed delete removes recipe from list

- **WHEN** the admin confirms deletion of a recipe
- **THEN** the recipe is removed from the displayed table

#### Scenario: Cancelled delete keeps recipe

- **WHEN** the admin cancels the confirmation dialog
- **THEN** no API delete call is made and the recipe remains in the table

### Requirement: Mock environment supports recipes

When `VITE_ENVIRONMENT=mocked`, the frontend recipe repository SHALL return the three seed recipes locally without requiring a running backend.

#### Scenario: Mock mode shows seed recipes

- **WHEN** the frontend runs with `VITE_ENVIRONMENT=mocked`
- **THEN** `/panel/recetas` displays the three seed recipes from the mock repository

