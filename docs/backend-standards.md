---
description: Backend development standards for services-cal-y-canto — NestJS 10, Prisma 5, MySQL 8, JWT. Applies to the services-cal-y-canto repository.
globs:
  [
    "../services-cal-y-canto/src/**/*.ts",
    "../services-cal-y-canto/prisma/schema.prisma",
    "../services-cal-y-canto/package.json",
  ]
alwaysApply: true
---

# Backend Standards — services-cal-y-canto

## Agent

Backend domain tasks are owned by: `ai-specs/agents/backend-developer.md`

## Table of Contents

- [Overview](#overview)
- [Technology Stack](#technology-stack)
- [Architecture Overview](#architecture-overview)
- [Project Structure](#project-structure)
- [Hexagonal Architecture Principles](#hexagonal-architecture-principles)
- [NestJS Module Conventions](#nestjs-module-conventions)
- [Coding Standards](#coding-standards)
- [API Design Standards](#api-design-standards)
- [Database Patterns](#database-patterns)
- [Authentication and Authorization](#authentication-and-authorization)
- [Exception Handling](#exception-handling)
- [Testing Standards](#testing-standards)
- [Environment Configuration](#environment-configuration)

---

## Overview

`services-cal-y-canto` (at `../services-cal-y-canto` relative to this repo) is the REST API backend for Cal y Canto. It provides endpoints for the product catalog (public), admin authentication (JWT), and admin panel modules (recipes, costs, accounting, contacts — currently stubs ready for implementation).

Repository path: `../services-cal-y-canto`

---

## Technology Stack

| Layer | Technology |
| --- | --- |
| Framework | NestJS 10 |
| Language | TypeScript 5 |
| ORM | Prisma 5.22.0 |
| Database | MySQL 8 |
| Auth | Passport JWT (`passport-jwt`, `@nestjs/passport`, `@nestjs/jwt`) |
| Validation | `class-validator` + `class-transformer` |
| API Docs | `@nestjs/swagger` (Swagger UI) |
| Testing | Jest + `@nestjs/testing` + Supertest |

---

## Architecture Overview

Hexagonal (ports and adapters) architecture. The domain layer never depends on NestJS, Prisma, or any framework.

```
┌─────────────────────────────────────┐
│  Adapters INPUT                     │
│  Controllers + DTOs (class-validator)│
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│  Application                        │
│  *.service.ts (@Injectable)         │
└──────────────┬──────────────────────┘
               │ input-ports / output-ports (interfaces)
┌──────────────▼──────────────────────┐
│  Domain                             │
│  Models (extends BaseModel)         │
│  DomainException hierarchy          │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│  Adapters OUTPUT                    │
│  prisma/*-repository.adapter.ts     │
│  memory/*.repository.ts             │
└─────────────────────────────────────┘
```

---

## Project Structure

```
services-cal-y-canto/
├── prisma/
│   └── schema.prisma
├── src/
│   ├── common/
│   │   ├── adapters/
│   │   │   ├── database/             # DatabaseModule (@Global), PrismaService
│   │   │   └── exceptions/           # GlobalExceptionHandler
│   │   ├── decorators/               # @Public()
│   │   ├── domain/
│   │   │   ├── enums/                # ErrorCodes
│   │   │   ├── exceptions/           # DomainException + custom exceptions
│   │   │   └── models/               # BaseModel
│   │   ├── guards/                   # JwtAuthGuard (global)
│   │   └── providers/               # factoryProvider (Prisma vs Memory)
│   ├── config/
│   │   ├── constants.ts              # APPLICATION_PREFIX = 'api-cal-y-canto'
│   │   ├── environment.ts            # Typed config loader
│   │   └── swagger.ts                # Swagger setup
│   └── modules/
│       ├── auth/                     # JWT login
│       ├── products/                 # CRUD (Prisma + Memory)
│       ├── recipes/                  # Stub
│       ├── costs/                    # Stub
│       ├── accounting/               # Stub
│       ├── contacts/                 # Stub
│       └── health/                   # Health check
├── .env.template
└── docker-compose.yaml               # MySQL 8 local
```

---

## Hexagonal Architecture Principles

### Module pattern

```
modules/[module]/
├── [module].module.ts
├── [module].constants.ts        # DI tokens (optional)
├── domain/
│   ├── [entity].model.ts        # extends BaseModel
│   ├── input-ports/             # service interfaces
│   └── output-ports/            # repository interfaces
├── application/
│   └── [module].service.ts
└── adapters/
    ├── input/
    │   ├── [module].controller.ts
    │   └── dto/
    └── output/
        ├── prisma/              # *-prisma-repository.adapter.ts
        └── memory/              # *-memory.repository.ts
```

### `factoryProvider`

```ts
// ENVIRONMENT === 'local' AND localImplementation exists → uses memory
// Otherwise → uses Prisma
factoryProvider(TOKEN, PrismaAdapter, MemoryRepository)
```

### `BaseModel`

Abstract base for all domain entities: `id?: number`, `createdAt: Date`, `updatedAt: Date`.

---

## NestJS Module Conventions

- Use `@Global()` only for infrastructure modules shared everywhere (currently: `DatabaseModule`).
- Register controllers, services, and repository provider in `[module].module.ts`.
- Use DI tokens from `[module].constants.ts` for repository injection.
- Export services only when consumed by other modules (e.g., `AuthModule` exports `AuthService`).

---

## Coding Standards

- TypeScript strict mode.
- `readonly` on all domain model properties.
- Private constructors on domain models; expose via static `create()` factory.
- `class-validator` decorators on all DTOs.
- No business logic in controllers — delegate entirely to the service.
- No Prisma calls in services — delegate to the repository interface.

---

## API Design Standards

- Global prefix: `api-cal-y-canto` (defined in `APPLICATION_PREFIX`).
- RESTful resource naming (kebab-case).
- HTTP status codes: `200 OK`, `201 Created`, `400 Bad Request`, `401 Unauthorized`, `404 Not Found`, `500 Internal Server Error`.
- All error responses follow `DomainException.toResponse()` format:

```json
{
  "statusCode": 404,
  "message": "Product 99 not found",
  "error": "NotFoundException"
}
```

- Use `@Public()` decorator for endpoints that must bypass JWT guard.
- Add Swagger decorators (`@ApiTags`, `@ApiOperation`, `@Api*Response`, `@ApiBearerAuth`) — see [docs/09-openapi.md in services-cal-y-canto](../services-cal-y-canto/docs/09-openapi.md).

---

## Database Patterns

- Prisma schema: `snake_case` columns, `camelCase` domain properties.
- Adapters handle the full snake_case ↔ camelCase mapping.
- `price` fields use `Decimal` in Prisma; adapters call `.toNumber()` before creating domain models.
- `findAll()` in Prisma adapters filters `is_active = true` and orders by `created_at DESC` unless stated otherwise.
- `findById()` returns `null` (not `undefined`) when the record does not exist.

### Current schema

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

### Docker MySQL

```bash
docker compose up -d    # starts cal-y-canto-mysql on port 3306
npm run db:generate     # regenerate Prisma client after schema changes
npm run db:migrate      # apply migrations (requires MySQL)
```

---

## Authentication and Authorization

- Strategy: Passport JWT — Bearer token in `Authorization` header.
- `JwtAuthGuard` is registered globally in `main.ts`.
- `@Public()` decorator bypasses the guard for specific handlers/controllers.
- JWT payload: `{ sub: "admin", email: "<ADMIN_EMAIL>", iat, exp }`.
- Single admin user (no users table): credentials in env vars `ADMIN_EMAIL` / `ADMIN_PASSWORD`.
- JWT config: `JWT_SECRET`, `JWT_EXPIRES_IN` (default `7d`).
- `JwtStrategy.validate(payload)` returns the payload as-is; it becomes `request.user`.

### Public endpoints

`GET /health`, `POST /auth/login`, `GET /products`, `GET /products/:id`.

---

## Exception Handling

### Hierarchy

```
DomainException (abstract)
├── ValidationException   (400)
├── UnauthorizedException (401)
├── NotFoundException     (404)
└── UnhandledException    (500)
```

- `GlobalExceptionHandler` catches `DomainException | Error`.
- In non-production: exposes the real error message via `UnhandledException`.
- In production: hides internals (`'Internal Server Error'`).
- `ValidationPipe` maps DTO errors to `ValidationException`.

---

## Testing Standards

- Unit tests alongside source files: `*.spec.ts`.
- Use `@nestjs/testing` and Jest.
- Mock repositories with in-memory implementations or `jest.fn()`.
- Test services: happy path + `NotFoundException` for missing records.
- Test controllers: verify delegation to service, correct HTTP status.
- E2E tests in `test/` using Supertest.

---

## Environment Configuration

See `../services-cal-y-canto/docs/08-environment.md` for the full variable reference.

Key variables:

| Variable | Default | Notes |
| --- | --- | --- |
| `ENVIRONMENT` | `local` | `local` → memory repos, no DB connection |
| `SERVER_PORT` | `8000` | HTTP port |
| `DATABASE_URL` | — | MySQL connection string |
| `JWT_SECRET` | `local-dev-secret` | Change in production |
| `JWT_EXPIRES_IN` | `7d` | Token lifetime |
| `ADMIN_EMAIL` | `admin@caly-canto.com` | |
| `ADMIN_PASSWORD` | `admin123` | Change in production |
