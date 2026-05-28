## Why

El módulo de recetas en el panel de administración existe solo como stub (backend y frontend). El equipo necesita gestionar preparaciones reales — ingredientes y pasos — desde la base de datos para operar la panadería. Sin persistencia ni CRUD, no hay forma de registrar ni consultar recetas desde el panel interno.

## What Changes

- Crear tabla `recipes` en MySQL vía Prisma con migración y seed de 3 recetas iniciales (Alfajores, Torta de naranja con semillas de amapola, Galletas New York).
- Implementar CRUD REST completo en `../services-cal-y-canto` (`GET`, `POST`, `PATCH`, `DELETE`) protegido con JWT, reemplazando el endpoint placeholder.
- Implementar UI de administración en `../frontend-cal-y-canto` en `/panel/recetas` con listado, creación, edición y eliminación (soft delete).
- Registrar el servicio de recetas en el contenedor DI del frontend.
- Actualizar documentación de modelo de datos, API e integración frontend.

## Capabilities

### New Capabilities

- `admin-recipe-crud`: CRUD de recetas en el panel admin — API REST protegida, persistencia Prisma, UI React con tabla y formularios, seed inicial con 3 recetas.

### Modified Capabilities

_(ninguna — no existen specs previas en `openspec/specs/`)_

## Impact

| Área | Repositorio | Impacto |
| --- | --- | --- |
| Base de datos | `../services-cal-y-canto/prisma/schema.prisma` | Nueva tabla `recipes` + migración + seed |
| Backend API | `../services-cal-y-canto/src/modules/recipes/` | Reemplazo completo del stub por hexagonal CRUD |
| Frontend admin | `../frontend-cal-y-canto/src/modules/recipes/` | Reemplazo del placeholder por CRUD funcional |
| DI / contexto | `../frontend-cal-y-canto/src/common/context/di-context.tsx` | Nuevo `useRecipeServices()` |
| Documentación hub | `docs/data-model.md` | Recipe pasa de "planned" a implementado |
| Documentación backend | `../services-cal-y-canto/docs/05-api.md`, `09-openapi.md` | Contrato `/recipes` |
| Documentación frontend | `../frontend-cal-y-canto/docs/07-api-integration.md` | Integración recetas |

**Agentes:** `ai-specs/agents/backend-developer.md` + `ai-specs/agents/frontend-developer.md`

**Estándares:** `docs/base-standards.md`, `docs/backend-standards.md`, `docs/frontend-standards.md`

**Sin cambios breaking:** el endpoint `GET /recipes` deja de devolver el mensaje placeholder y pasa a devolver un array de recetas. Solo consumidores autenticados (panel admin) usan este endpoint hoy.
