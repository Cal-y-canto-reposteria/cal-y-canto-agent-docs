# Guía OpenSpec — Cal y Canto

Esta guía explica cómo usar **OpenSpec** en el hub [`cal-y-canto-agent-docs`](../README.md): el flujo habitual para desarrollar una feature, los comandos disponibles y las capacidades del framework.

OpenSpec vive **solo en este repositorio**. Los cambios de código se implementan en los repos hermanos (`services-cal-y-canto`, `frontend-cal-y-canto`), pero el diseño, las especificaciones y las tareas se gestionan aquí.

---

## Tabla de contenidos

1. [¿Qué es OpenSpec en este proyecto?](#qué-es-openspec-en-este-proyecto)
2. [Requisitos previos](#requisitos-previos)
3. [Estructura del workspace](#estructura-del-workspace)
4. [Configuración del proyecto](#configuración-del-proyecto)
5. [Conducto regular: de la idea a la feature](#conducto-regular-de-la-idea-a-la-feature)
6. [Artefactos de un change (schema spec-driven)](#artefactos-de-un-change-schema-spec-driven)
7. [Comandos en Cursor / Claude](#comandos-en-cursor--claude)
8. [CLI de OpenSpec](#cli-de-openspec)
9. [Reglas durante apply y archive](#reglas-durante-apply-y-archive)
10. [Skills complementarias](#skills-complementarias)
11. [Trabajo multi-repo](#trabajo-multi-repo)
12. [Capacidades del framework](#capacidades-del-framework)
13. [Ejemplo completo](#ejemplo-completo)
14. [Referencias](#referencias)

---

## ¿Qué es OpenSpec en este proyecto?

OpenSpec es un sistema **spec-driven** (desarrollo guiado por especificaciones): antes de escribir código, se documenta el *qué*, el *por qué* y el *cómo* en artefactos versionados. Un agente de IA (o un desarrollador) implementa tarea por tarea siguiendo esos artefactos.

En Cal y Canto:

| Rol | Repositorio |
| --- | --- |
| Hub de specs y estándares | `cal-y-canto-agent-docs` (este repo) |
| Implementación backend | `../services-cal-y-canto` |
| Implementación frontend | `../frontend-cal-y-canto` |

**No hay capa serverless** en este proyecto. Los dominios son solo `backend` y `frontend`.

La configuración central está en [`openspec/config.yaml`](../openspec/config.yaml). Ahí se define el contexto multi-repo, el mapeo dominio → agente y las reglas para generar `proposal`, `specs`, `design` y `tasks`.

---

## Requisitos previos

### 1. Instalar el CLI de OpenSpec

```bash
npm install -g @fission-ai/openspec@latest
openspec --version
```

### 2. Tener el workspace completo

Los tres repos deben estar al mismo nivel:

```
tu-workspace/
├── cal-y-canto-agent-docs/    ← ejecutas OpenSpec aquí
├── services-cal-y-canto/
└── frontend-cal-y-canto/
```

Si solo tienes el hub de docs:

```bash
cd cal-y-canto-agent-docs
cp scripts/bootstrap.env.example scripts/bootstrap.env
./scripts/bootstrap
```

### 3. Abrir el proyecto en el IDE

Abre **`cal-y-canto-agent-docs`** como raíz del workspace en Cursor (o el copilot que uses). Los comandos `/opsx:*` y las skills están en `.cursor/` y `.claude/`.

Los archivos `AGENTS.md`, `CLAUDE.md`, `codex.md` y `GEMINI.md` cargan automáticamente las reglas de `docs/base-standards.md`.

---

## Estructura del workspace

```
cal-y-canto-agent-docs/
├── openspec/
│   ├── config.yaml              # Contexto multi-repo + reglas por artefacto
│   ├── changes/                 # Changes activos (en curso)
│   │   └── <nombre-change>/
│   │       ├── .openspec.yaml
│   │       ├── proposal.md
│   │       ├── design.md
│   │       ├── tasks.md
│   │       └── specs/
│   │           └── <capability>/
│   │               └── spec.md
│   ├── changes/archive/         # Changes finalizados (histórico)
│   └── specs/                   # Especificaciones “vivas” del producto
│       └── <capability>/
│           └── spec.md
├── docs/                        # Estándares (fuente de verdad)
├── ai-specs/agents/             # Roles: backend-developer, frontend-developer
└── ai-specs/skills/             # Workflows: commit, enrich-us, update-docs, …
```

---

## Configuración del proyecto

El archivo [`openspec/config.yaml`](../openspec/config.yaml) define:

| Sección | Contenido |
| --- | --- |
| `schema` | `spec-driven` — flujo: proposal → specs → design → tasks |
| `context` | Stack, repos hermanos, estándares, agentes, gaps documentados |
| `rules.proposal` | Qué incluir al redactar la propuesta |
| `rules.specs` | Cómo mapear requisitos a dominios |
| `rules.tasks` | Prefijos `[backend]` / `[frontend]`, agente, pasos obligatorios |

**Mapeo dominio → agente:**

| Dominio | Estándar | Agente |
| --- | --- | --- |
| Backend | `docs/backend-standards.md` | `ai-specs/agents/backend-developer.md` |
| Frontend | `docs/frontend-standards.md` | `ai-specs/agents/frontend-developer.md` |

Antes de crear o editar `tasks.md`, el agente **debe** leer `openspec/config.yaml` y [`docs/openspec-tasks-mandatory-steps.md`](./openspec-tasks-mandatory-steps.md).

---

## Conducto regular: de la idea a la feature

Flujo recomendado para una feature nueva en Cal y Canto:

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐     ┌─────────────┐     ┌──────────┐
│  enrich-us  │ ──► │ opsx:explore │ ──► │opsx:propose │ ──► │ opsx:apply  │ ──► │opsx:archive│
│  (opcional) │     │  (opcional)  │     │  (diseño)   │     │(implementar)│     │ (cerrar)  │
└─────────────┘     └──────────────┘     └─────────────┘     └─────────────┘     └──────────┘
                                              │                      │
                                              ▼                      ▼
                                    proposal, specs,          Código en
                                    design, tasks           services + frontend
```

### Paso 0 — Preparar el workspace (recomendado)

```bash
cd cal-y-canto-agent-docs
./scripts/pull-all
./scripts/status-all
```

Crea la rama de feature en **ambos** repos de código:

```bash
./scripts/branch-all feature/add-recipe-list --create
```

### Paso 1 — Enriquecer la idea (opcional)

Si la petición es vaga (ticket corto, “quiero un módulo de recetas”), usa la skill **`enrich-us`**:

```text
/enrich-us Quiero un CRUD de recetas en el panel admin con nombre, ingredientes y pasos
```

O invoca la skill `enrich-us` desde el chat. Obtendrás un ticket con dominio, endpoints, archivos a tocar y criterios de aceptación.

### Paso 2 — Explorar (opcional)

Si hay dudas de alcance, integración o trade-offs **antes** de comprometer un change:

```text
/opsx:explore
```

Modo solo pensamiento: lee código, compara opciones, **no escribe código**. Cuando esté claro, pasa a propose.

### Paso 3 — Proponer el change (diseño)

Crea el change y genera todos los artefactos del schema `spec-driven`:

```text
/opsx:propose add-recipe-list
```

Equivalente por CLI:

```bash
openspec new change add-recipe-list
# Luego el agente genera proposal, specs, design, tasks según instructions
```

**Salida esperada:** carpeta `openspec/changes/add-recipe-list/` con `proposal.md`, `design.md`, `tasks.md` y `specs/<capability>/spec.md`.

Revisa los artefactos antes de implementar. Si algo falta, pide al agente que los complete con `openspec status` e `openspec instructions`.

### Paso 4 — Implementar (apply)

```text
/opsx:apply add-recipe-list
```

El agente:

1. Lee `openspec/config.yaml` y los artefactos del change.
2. Ejecuta las tareas de `tasks.md` **una a una**, marcando `- [x]` al completar.
3. Escribe código en `../services-cal-y-canto` y/o `../frontend-cal-y-canto`.
4. Ejecuta tests y pruebas manuales (curl / UI) — **no delega al usuario** (ver pasos obligatorios).
5. Actualiza documentación en los repos afectados.

**Regla crítica:** si durante apply surge un cambio de alcance, **primero** actualiza los artefactos OpenSpec (`tasks.md`, specs, design), **después** código. No hagas “fixes rápidos” fuera del spec.

### Paso 5 — Archivar

Cuando todas las tareas estén hechas y verificadas:

```text
/opsx:archive add-recipe-list
```

OpenSpec mueve el change a `openspec/changes/archive/` y puede **fusionar** los delta specs en `openspec/specs/` (especificaciones vivas del producto).

### Paso 6 — Commit y PR (recomendado)

Usa la skill **`commit`** para commits en inglés y PR con `gh`:

```text
/commit
```

O por dominio: `commit backend` / `commit frontend`.

---

## Artefactos de un change (schema spec-driven)

| Artefacto | Archivo | Propósito |
| --- | --- | --- |
| Metadata | `.openspec.yaml` | Schema (`spec-driven`) y fecha de creación |
| **Proposal** | `proposal.md` | Por qué, qué cambia, capacidades nuevas/modificadas, impacto en repos |
| **Specs** | `specs/<capability>/spec.md` | Requisitos formales (WHEN/THEN), contratos de comportamiento |
| **Design** | `design.md` | Decisiones técnicas, diagramas, APIs, modelos, riesgos |
| **Tasks** | `tasks.md` | Checklist ejecutable; prefijos `[backend]` / `[frontend]`; pasos obligatorios |

### Orden de dependencia

```
proposal  →  specs  →  design  →  tasks  →  apply
```

`openspec status --change <nombre>` muestra qué artefactos están `done` y cuáles faltan.

### Specs “vivas” vs delta specs

- **`openspec/changes/<name>/specs/`** — delta del change (qué se añade o modifica).
- **`openspec/specs/`** — estado acumulado del producto tras archivar changes.

Tras `archive`, los requisitos acordados quedan en `openspec/specs/` como referencia para futuros changes.

---

## Comandos en Cursor / Claude

Definidos en `.cursor/commands/` (espejo en `.claude/commands/opsx/`):

| Comando | Skill | Cuándo usarlo |
| --- | --- | --- |
| `/opsx:propose <nombre>` | `openspec-propose` | Diseñar un change completo (todos los artefactos) |
| `/opsx:apply <nombre>` | `openspec-apply-change` | Implementar tareas del change |
| `/opsx:archive <nombre>` | `openspec-archive-change` | Cerrar y archivar un change terminado |
| `/opsx:explore` | `openspec-explore` | Investigar ideas sin implementar |

**Notas:**

- `<nombre>` en kebab-case: `add-recipe-list`, `fix-product-price-validation`.
- Si hay varios changes activos, el agente debe pedir cuál usar (sobre todo en archive).
- Los artefactos OpenSpec se escriben en **inglés**; la UI y textos de negocio del producto van en **español** (ver `docs/base-standards.md`).

---

## CLI de OpenSpec

Ejecuta siempre desde la raíz de `cal-y-canto-agent-docs`.

### Gestión de changes

| Comando | Descripción |
| --- | --- |
| `openspec list` | Lista changes activos |
| `openspec list --json` | Salida JSON (para agentes) |
| `openspec new change <nombre>` | Crea el directorio del change |
| `openspec status --change <nombre>` | Estado de artefactos (proposal, specs, design, tasks) |
| `openspec status --change <nombre> --json` | Estado en JSON |
| `openspec instructions <artefacto> --change <nombre>` | Instrucciones enriquecidas para crear un artefacto |
| `openspec instructions apply --change <nombre> --json` | Contexto + lista de tareas para apply |
| `openspec show <nombre>` | Muestra un change o spec |
| `openspec change show <nombre>` | Detalle del change |
| `openspec validate <nombre>` | Valida estructura del change |
| `openspec validate --all` | Valida todos los changes y specs |
| `openspec archive <nombre>` | Archiva y actualiza specs principales |
| `openspec archive <nombre> -y` | Archiva sin confirmación interactiva |
| `openspec archive <nombre> --skip-specs` | Archiva sin fusionar specs (solo docs/tooling) |

### Especificaciones del producto

| Comando | Descripción |
| --- | --- |
| `openspec list --specs` | Lista capabilities en `openspec/specs/` |
| `openspec spec show <id>` | Muestra una spec viva |
| `openspec spec validate <id>` | Valida una spec |

### Utilidades

| Comando | Descripción |
| --- | --- |
| `openspec schemas` | Lista schemas disponibles (`spec-driven`, etc.) |
| `openspec templates` | Rutas de plantillas por artefacto |
| `openspec view` | Dashboard interactivo de specs y changes |
| `openspec config` | Ver o modificar configuración global |
| `openspec update` | Actualiza archivos de instrucciones de OpenSpec |

---

## Reglas durante apply y archive

### Pasos obligatorios en `tasks.md`

Todo change debe incluir (ver detalle en [`openspec-tasks-mandatory-steps.md`](./openspec-tasks-mandatory-steps.md)):

1. **Step 0** — Rama `feature/<change-name>` en el repo afectado.
2. Tareas de implementación con prefijo `[backend]` o `[frontend]`.
3. Actualizar tests unitarios existentes.
4. Ejecutar tests y reportar resultados.
5. Pruebas manuales (el **agente** ejecuta `curl` o verifica la UI).
6. Actualizar `docs/` en el repo hermano y en el hub si cambian estándares.

### Cambios de alcance después de empezar apply

Si aparece un bug o requisito nuevo **entre** apply y archive:

1. Actualizar `tasks.md`, specs y/o `design.md` del change activo.
2. Regenerar artefactos si hace falta (`openspec instructions`, `/opsx:propose` parcial).
3. Implementar el código alineado al spec actualizado.
4. Verificar de nuevo antes de archive.

La documentación OpenSpec es la **fuente de verdad**, no el chat informal.

### Archive

Antes de archivar, conviene:

```bash
openspec status --change add-recipe-list
openspec validate add-recipe-list
```

El comando `/opsx:archive` advierte si quedan tareas `- [ ]` o artefactos incompletos.

---

## Skills complementarias

| Skill | Uso en el flujo |
| --- | --- |
| `enrich-us` | Antes de propose — ticket listo para implementar |
| `commit` | Después de apply — commit + PR con `gh` |
| `update-docs` | Tras cambios — qué `docs/` actualizar |
| `code-auditing` | Antes de release — auditoría de calidad |

Ubicación canónica: `ai-specs/skills/` (symlinks en `.cursor/skills/` y `.claude/skills/`).

---

## Trabajo multi-repo

OpenSpec planifica en **un** repo; el código vive en **dos**:

```bash
# Desde cal-y-canto-agent-docs
./scripts/branch-all feature/add-recipe-list --create   # backend + frontend
./scripts/status-all                                   # estado git
./scripts/pull-all                                     # actualizar ambos
```

En `tasks.md`, cada tarea indica el repo destino, por ejemplo:

```markdown
- [ ] [backend] Create RecipeModule in ../services-cal-y-canto
- [ ] [frontend] Add RecipesPage in ../frontend-cal-y-canto
```

---

## Capacidades del framework

### 1. Desarrollo guiado por especificaciones

Los requisitos (WHEN/THEN) viven en `spec.md` antes del código. Reduce desalineación entre producto, IA y desarrolladores.

### 2. Schema `spec-driven`

Flujo por defecto en Cal y Canto:

```
proposal → specs → design → tasks → implementación
```

`openspec schemas` lista otros schemas experimentales si en el futuro quisieras otro flujo.

### 3. Contexto multi-repo inyectado

`openspec/config.yaml` inyecta en cada artefacto:

- Rutas a `../services-cal-y-canto` y `../frontend-cal-y-canto`
- Orden de descubrimiento de documentación
- Reglas por tipo de artefacto
- Gaps documentados (archivos que aún no existen)

### 4. Instrucciones dinámicas para agentes

`openspec instructions apply --change X --json` devuelve:

- Archivos de contexto a leer
- Lista de tareas y progreso
- Instrucción adaptada al estado actual (bloqueado, en curso, terminado)

### 5. Validación

`openspec validate` comprueba que la estructura del change/spec sea coherente antes de archive o en CI.

### 6. Specs vivas acumulativas

Al archivar, los requisitos del change pueden integrarse en `openspec/specs/<capability>/spec.md` como contrato largo plazo del producto.

### 7. Histórico de changes

`openspec/changes/archive/` conserva proposal, design, tasks y specs de features ya entregadas.

### 8. Integración con copilots

Commands `/opsx:*` + skills + `AGENTS.md` / `CLAUDE.md` permiten el mismo flujo en Cursor, Claude Code, Codex o Gemini.

### 9. Dashboard

`openspec view` abre una vista interactiva del estado de specs y changes (útil para revisión humana).

### 10. Reglas de gobernanza del proyecto

Las `rules` en `config.yaml` obligan a:

- Citir `docs/base-standards.md`
- Etiquetar tareas por dominio
- Respetar arquitectura hexagonal y `docs/data-model.md`
- No inventar capa serverless

---

## Ejemplo completo

**Objetivo:** CRUD de recetas en el panel admin.

### 1. Enriquecer (opcional)

```text
/enrich-us CRUD de recetas: nombre, ingredientes, pasos. Solo panel admin con JWT.
```

### 2. Proponer

```text
/opsx:propose add-recipe-crud
```

Revisar `openspec/changes/add-recipe-crud/proposal.md` y `tasks.md`.

### 3. Crear ramas

```bash
./scripts/branch-all feature/add-recipe-crud --create
```

### 4. Implementar

```text
/opsx:apply add-recipe-crud
```

El agente implementa en backend (NestJS + Prisma) y frontend (React + rutas `/panel/recetas`), ejecuta tests y `curl`, actualiza docs.

### 5. Validar y archivar

```bash
openspec validate add-recipe-crud
```

```text
/opsx:archive add-recipe-crud
```

### 6. Commit y PR

```text
/commit
```

---

## Referencias

| Documento | Contenido |
| --- | --- |
| [`openspec/config.yaml`](../openspec/config.yaml) | Configuración multi-repo |
| [`docs/openspec-tasks-mandatory-steps.md`](./openspec-tasks-mandatory-steps.md) | Checklist obligatorio en tasks |
| [`docs/base-standards.md`](./base-standards.md) | Principios cross-cutting |
| [`docs/development_guide.md`](./development_guide.md) | Setup local del workspace |
| [`README.md`](../README.md) | Índice del hub de documentación |
| [OpenSpec CLI](https://www.npmjs.com/package/@fission-ai/openspec) | Paquete npm global |

---

**Resumen en una línea:** diseña en `cal-y-canto-agent-docs` con `/opsx:propose`, implementa en los repos de código con `/opsx:apply`, cierra con `/opsx:archive`, y mantén los artefactos como fuente de verdad en todo momento.
