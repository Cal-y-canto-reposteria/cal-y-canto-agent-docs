---
description: Domain entities, data model, and database schema for Cal y Canto.
alwaysApply: true
---

# Data Model — Cal y Canto

## Domain Overview

Cal y Canto is an artisan bakery platform with a public catalog and an internal admin panel.

## Current Entities

### Product (`products` table)

The only fully implemented entity. Represents a bakery item available for sale.

```prisma
model product {
  id          Int      @id @default(autoincrement())
  name        String   @db.VarChar(120)
  description String?  @db.Text
  price       Decimal  @db.Decimal(10, 2)
  is_active   Boolean  @default(true)
  created_at  DateTime @default(now())
  updated_at  DateTime @updatedAt
  @@map("products")
}
```

**Domain model (backend):**

```ts
class ProductModel extends BaseModel {
  readonly name: string
  readonly description?: string | null
  readonly price: number      // Decimal → number conversion by Prisma adapter
  readonly isActive: boolean
}
```

**Domain model (frontend):**

```ts
class ProductModel {
  id: number
  name: string
  description?: string | null
  price: number               // normalized by fromApi()
  isActive: boolean
}
```

**Price currency:** COP (Colombian pesos). Formatted with `toLocaleString('es-CO')`.

**In-memory data (development seeds):**

| id | name | price (COP) |
| --- | --- | --- |
| 1 | Torta de vainilla | 85 000 |
| 2 | Brownie clásico (backend) / Cupcakes surtidos (frontend mock) | 12 000 / 36 000 |
| 3 | Brownie clásico (frontend mock only) | 12 000 |

### Recipe (`recipes` table)

Represents a preparation recipe for the admin panel.

```prisma
model recipe {
  id          Int      @id @default(autoincrement())
  name        String   @db.VarChar(120)
  description String?  @db.Text
  ingredients String   @db.Text
  steps       String   @db.Text
  is_active   Boolean  @default(true)
  created_at  DateTime @default(now())
  updated_at  DateTime @updatedAt
  @@map("recipes")
}
```

**Domain model (backend):**

```ts
class RecipeModel extends BaseModel {
  readonly name: string
  readonly description?: string | null
  readonly ingredients: string[]   // JSON array stored as text in DB
  readonly steps: string
  readonly isActive: boolean
}
```

**Domain model (frontend):**

```ts
class RecipeModel {
  id: number
  name: string
  description?: string | null
  ingredients: string[]
  steps: string
  isActive: boolean
}
```

**Seed data (development):**

| id | name |
| --- | --- |
| 1 | Alfajores |
| 2 | Torta de naranja con semillas de amapola |
| 3 | Galletas New York |

## Planned Entities (not yet implemented)

The following entities correspond to admin panel modules that are currently stubs. Domain models, DTOs, and database tables must be created when implementing each module.

### Recipe (removed — now implemented)

Moved to **Current Entities** above.

### Cost

Represents an operational cost item (ingredients, supplies, services).

**Proposed fields:**

| Field | Type | Notes |
| --- | --- | --- |
| `id` | Int | PK |
| `name` | String | Cost description |
| `amount` | Decimal(10,2) | Amount in COP |
| `category` | String | Category label |
| `date` | DateTime | Cost date |
| `created_at` | DateTime | |
| `updated_at` | DateTime | |

### Accounting Entry

Represents an income or expense entry for accounting.

**Proposed fields:**

| Field | Type | Notes |
| --- | --- | --- |
| `id` | Int | PK |
| `description` | String | Entry description |
| `amount` | Decimal(10,2) | Positive = income, Negative = expense |
| `type` | Enum | `INCOME` / `EXPENSE` |
| `date` | DateTime | Entry date |
| `created_at` | DateTime | |
| `updated_at` | DateTime | |

### Contact Message

Represents a message sent through the public contact form.

**Proposed fields:**

| Field | Type | Notes |
| --- | --- | --- |
| `id` | Int | PK |
| `name` | String | Sender name |
| `email` | String | Sender email |
| `message` | Text | Message body |
| `is_read` | Boolean | Default false |
| `created_at` | DateTime | |

## BaseModel (backend)

All backend domain models extend `BaseModel`:

```ts
abstract class BaseModel {
  readonly id?: number
  readonly createdAt: Date
  readonly updatedAt: Date
}
```

## Conventions

- DB: `snake_case` columns, `@@map("table_name")` for table name overrides.
- Domain: `camelCase` properties. Adapters handle mapping in both directions.
- `Decimal` type in Prisma → `.toNumber()` in adapter → `number` in domain.
- Soft-delete pattern via `is_active` boolean (no `deleted_at` currently).
