## Context

Cal y Canto usa arquitectura hexagonal en dos repositorios (`services-cal-y-canto`, `frontend-cal-y-canto`). El módulo `recipes` ya está registrado en ambos lados pero solo expone un placeholder:

- Backend: `GET /recipes` → `{ message: "Recipes module ready for implementation" }`
- Frontend: `RecipesPage` con texto estático en `/panel/recetas`

El patrón de referencia es `modules/products/` en ambos repos. `docs/data-model.md` define Recipe como entidad planificada con campos `name`, `description`, `ingredients`, `steps`, `is_active`.

Autenticación: JWT global en backend (`JwtAuthGuard`); el frontend pasa `token` explícitamente en operaciones protegidas.

## Goals / Non-Goals

**Goals:**

- Persistir recetas en MySQL con Prisma (`recipes` table).
- Exponer CRUD REST JWT-protegido siguiendo convenciones de products.
- Panel admin con listado tabular y formulario crear/editar/eliminar.
- Seed con 3 recetas iniciales en español.
- Adaptadores Prisma + memory (local env) en backend; HTTP + mock en frontend.
- Tests TDD (servicio + e2e backend; servicio/repositorio frontend).

**Non-Goals:**

- Relación receta ↔ producto.
- Vista pública de recetas.
- Imágenes, costos, rendimientos o mermas.
- Paginación, búsqueda o filtros avanzados.
- Hard delete físico.
- Permisos granulares más allá de admin autenticado.

## Decisions

### 1. Almacenamiento de ingredientes como JSON en columna `Text`

**Decisión:** `ingredients` se guarda como JSON serializado (`string[]`) en columna `ingredients` tipo `@db.Text`.

**Alternativas consideradas:**
- Tabla separada `recipe_ingredients` — más normalizado pero excesivo para MVP.
- Texto plano multilínea — difícil de validar y renderizar en UI dinámica.

**Rationale:** Alineado con `docs/data-model.md` ("JSON or separate table TBD"). El adaptador Prisma hace `JSON.stringify` / `JSON.parse`. El dominio expone `string[]`.

### 2. Soft delete vía `is_active`

**Decisión:** `DELETE /recipes/:id` establece `is_active = false`. `GET /recipes` filtra solo activas.

**Alternativas:** Hard delete — descartado por convención del proyecto (`data-model.md`).

### 3. PATCH parcial para actualización

**Decisión:** `PATCH /recipes/:id` con DTO de campos opcionales.

**Alternativas:** PUT completo — más estricto pero innecesario para formularios admin que envían el objeto completo de todos modos.

### 4. Reutilizar patrón hexagonal de products

**Decisión:** Misma estructura de carpetas, `factoryProvider` para Prisma/memory, DTOs con `class-validator`, dominio con `BaseModel` y factory `create()`.

**Rationale:** Consistencia arquitectónica; reduce curva de aprendizaje.

### 5. UI admin: tabla + formulario inline/modal

**Decisión:** `RecipesPage` con tabla shadcn, botón "Nueva receta", formulario en modal o panel lateral, diálogo de confirmación para eliminar. Ingredientes como lista dinámica (agregar/quitar filas).

**Alternativas:** Página separada por ruta — más navegación, innecesaria para MVP.

### 6. Seed vía migración SQL o `prisma/seed.ts`

**Decisión:** Crear `prisma/seed.ts` (si no existe) o insertar en migración SQL los 3 registros iniciales.

**Rationale:** Seed reproducible en cualquier entorno de desarrollo.

## Risks / Trade-offs

| Riesgo | Mitigación |
| --- | --- |
| JSON malformado en `ingredients` | Validar array en DTO; try/catch en adaptador con error de dominio |
| Endpoint placeholder rompe integraciones | Solo el panel admin consume `/recipes`; documentar cambio de contrato |
| Sin paginación con muchas recetas | Aceptable para MVP; añadir paginación en cambio futuro |
| Formulario de ingredientes complejo | Lista dinámica simple con inputs de texto; sin cantidades estructuradas |

## Migration Plan

1. Crear migración Prisma `add_recipes_table`.
2. Ejecutar seed con 3 recetas.
3. Desplegar backend (nuevo CRUD disponible).
4. Desplegar frontend (UI conectada a API).
5. **Rollback:** revertir migración (`prisma migrate rollback`) y desplegar versión anterior de backend/frontend.

## Open Questions

_(ninguna — requisitos claros del ticket enriquecido)_
