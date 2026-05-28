---
description: Frontend development standards for frontend-cal-y-canto — React 19, Vite, Tailwind CSS 4, hexagonal architecture. Applies to the frontend-cal-y-canto repository.
globs:
  [
    "../frontend-cal-y-canto/src/**/*.{ts,tsx}",
    "../frontend-cal-y-canto/vite.config.ts",
    "../frontend-cal-y-canto/tsconfig.app.json",
    "../frontend-cal-y-canto/package.json",
  ]
alwaysApply: true
---

# Frontend Standards — frontend-cal-y-canto

## Agent

Frontend domain tasks are owned by: `ai-specs/agents/frontend-developer.md`

## Table of Contents

- [Overview](#overview)
- [Technology Stack](#technology-stack)
- [Architecture Overview](#architecture-overview)
- [Project Structure](#project-structure)
- [Hexagonal Architecture Principles](#hexagonal-architecture-principles)
- [Component Conventions](#component-conventions)
- [State Management and Context](#state-management-and-context)
- [Routing](#routing)
- [HTTP Client and API Integration](#http-client-and-api-integration)
- [Environment Configuration](#environment-configuration)
- [Coding Standards](#coding-standards)
- [Testing Standards](#testing-standards)

---

## Overview

`frontend-cal-y-canto` (at `../frontend-cal-y-canto` relative to this repo) is the web client for Cal y Canto. It has two areas:

- **Public site** (`/`, `/productos`, `/contacto`): presentation and product catalog.
- **Admin panel** (`/panel/*`): internal management requiring JWT authentication.

Repository path: `../frontend-cal-y-canto`

---

## Technology Stack

| Layer | Technology |
| --- | --- |
| UI library | React 19 |
| Language | TypeScript ~5.7 |
| Build tool | Vite 6 |
| Styling | Tailwind CSS 4 + shadcn/ui (Base UI + CVA) |
| Routing | React Router 7 |
| Icons | Lucide React |
| Utility | `clsx` + `tailwind-merge` → `cn()` in `src/lib/utils.ts` |

---

## Architecture Overview

Hexagonal (ports and adapters). The domain and application layers are pure TypeScript — no React, no `fetch`.

```
┌──────────────────────────────────────────────────────┐
│  Adapters INPUT (React pages, layouts, guards)        │
└──────────────────────────┬───────────────────────────┘
                           │ useAuthServices(), useProductServices()
┌──────────────────────────▼───────────────────────────┐
│  Application (*.service.ts)                           │
└──────────────────────────┬───────────────────────────┘
                           │ interfaces (ports)
┌──────────────────────────▼───────────────────────────┐
│  Domain (models + input/output port interfaces)       │
└──────────────────────────┬───────────────────────────┘
                           │
┌──────────────────────────▼───────────────────────────┐
│  Adapters OUTPUT (*-http.repository.ts | *.mock.ts)   │
└──────────────────────────────────────────────────────┘
```

---

## Project Structure

```
frontend-cal-y-canto/
├── src/
│   ├── common/
│   │   ├── adapters/output/http/http-client.ts  # fetch wrapper
│   │   ├── context/
│   │   │   ├── auth-context.tsx                 # JWT state + localStorage
│   │   │   └── di-context.tsx                   # DI container (services)
│   │   ├── guards/auth-guard.tsx                # Route protection
│   │   ├── layout/
│   │   │   ├── public-layout.tsx
│   │   │   └── admin-layout.tsx
│   │   └── providers/repository-provider.factory.ts  # env → implementation
│   ├── components/ui/                           # shadcn components
│   ├── environments/
│   │   ├── environment.ts                       # { name, apiUrl }
│   │   └── environment.enum.ts                  # EnvironmentEnum
│   ├── lib/utils.ts                             # cn() utility
│   ├── modules/
│   │   ├── auth/                                # Login, JWT
│   │   ├── products/                            # Catalog (public)
│   │   ├── home/                                # Landing page
│   │   ├── contact/                             # Contact form
│   │   ├── dashboard/                           # Admin stub
│   │   ├── recipes/                             # Admin stub
│   │   ├── costs/                               # Admin stub
│   │   ├── accounting/                          # Admin stub
│   │   └── contacts/                            # Admin stub
│   ├── routes/
│   │   ├── routes.tsx                           # createBrowserRouter
│   │   └── route-path.enum.ts                   # RoutePathEnum
│   └── App.tsx
├── .env.example
└── vite.config.ts
```

---

## Hexagonal Architecture Principles

### Module pattern

```
modules/[module]/
├── domain/
│   ├── [entity].model.ts
│   └── ports/
│       ├── [module].input-service.interface.ts
│       └── [module].output-repository.interface.ts
├── application/
│   └── [module].service.ts
└── adapters/
    ├── input/[module]-page/          # React page component
    └── output/
        ├── repository.provider.ts    # providerFactory → selects impl
        ├── *-http.repository.ts      # HTTP implementation
        └── *.repository.mock.ts      # In-memory mock
```

### Token passing for protected operations

`token` is passed **explicitly** as a method argument (not injected globally):

```ts
// Interface
create(payload: CreateProductDTO, token: string): Promise<ProductModel>

// HTTP repository
async create(payload, token) {
  return httpClient<ProductModel>(this.baseUrl, {
    method: 'POST',
    body: JSON.stringify(payload),
    token,  // → Authorization: Bearer <token>
  })
}
```

Pages retrieve `token` from `useAuth().token` and pass it to the service call.

### `providerFactory`

```ts
// VITE_ENVIRONMENT === 'mocked' → mock implementation
// Any other value ('local', 'development', 'production') → HTTP implementation
providerFactory({ [EnvironmentEnum.Mocked]: new MockImpl() }, new HttpImpl())
```

---

## Component Conventions

- Functional components with hooks only — no class components.
- Components export named exports (not default exports inside pages).
- UI components from `src/components/ui/` (shadcn): `Button`, `Card`, `Input`, `Label`, etc.
- Tailwind classes via `cn()` for conditional/merged class names.
- Loading and error states explicit in every data-fetching component.

---

## State Management and Context

### `AuthContext` (`src/common/context/auth-context.tsx`)

- Token stored in `localStorage` under key `'cal-y-canto-auth-token'`.
- `login(token)`: persists + updates state.
- `logout()`: removes from localStorage + clears state.
- Initialized lazily: `useState(() => localStorage.getItem(TOKEN_KEY))`.

### `DIContext` (`src/common/context/di-context.tsx`)

- Instantiates services once (`useMemo`) and provides them via React context.
- Consumer hooks: `useAuthServices()`, `useProductServices()`.
- Add new services here as new modules are implemented.

### App bootstrap order

```tsx
<AuthProvider>          // 1. session state
  <DIProvider>          // 2. services with env-selected repositories
    <Suspense>
      <AppRoutes />     // 3. lazy-loaded routes
    </Suspense>
  </DIProvider>
</AuthProvider>
```

---

## Routing

Routes defined in `src/routes/routes.tsx` with `createBrowserRouter`. All paths in `RoutePathEnum`.

| Path | Component | Auth |
| --- | --- | --- |
| `/` | `HomePage` | No |
| `/productos` | `ProductsPage` | No |
| `/contacto` | `ContactPage` | No |
| `/panel/login` | `LoginPage` | No |
| `/panel` | `DashboardPage` | Yes |
| `/panel/recetas` | `RecipesPage` | Yes |
| `/panel/costos` | `CostsPage` | Yes |
| `/panel/contabilidad` | `AccountingPage` | Yes |
| `/panel/contactos` | `ContactsPage` | Yes |

Admin routes are wrapped in `AuthGuard` → `AdminLayout`.

All pages use `React.lazy()` for code splitting. `Suspense` fallback is `<div>Cargando...</div>`.

---

## HTTP Client and API Integration

`http-client.ts` (`src/common/adapters/output/http/http-client.ts`):

- Concatenates `environment.apiUrl + path` when path is relative.
- Always sends `Content-Type: application/json`.
- Adds `Authorization: Bearer <token>` when token is passed.
- Throws `Error` with response body text on non-OK responses.
- Returns `undefined` for `204 No Content`.

### Backend base URL

`VITE_API_URL` (default: `http://localhost:8000/api-cal-y-canto`).

### Error format from API

```json
{ "statusCode": 400, "message": "...", "error": "ValidationException" }
```

Thrown as `Error.message` by `httpClient` (JSON string). Parse with `JSON.parse()` when specific fields are needed.

### Currency

Prices are in **COP (Colombian pesos)**. Format with `toLocaleString('es-CO')`.

---

## Environment Configuration

| Variable | Description | Default |
| --- | --- | --- |
| `VITE_API_URL` | Backend base URL | `http://localhost:8000/api-cal-y-canto` |
| `VITE_ENVIRONMENT` | Repo selection strategy | `local` |

`VITE_ENVIRONMENT` values:

| Value | Repository used |
| --- | --- |
| `mocked` | In-memory mocks |
| `local` / `development` / `production` | HTTP repositories |

---

## Coding Standards

- TypeScript strict mode — no `any`.
- All interfaces for ports use `*InputServiceInterface` / `*OutputRepositoryInterface` naming.
- `providerFactory` selects implementations — never instantiate repositories directly in components.
- Vite aliases: `@` → `src/`, `@common` → `src/common/`, `@modules` → `src/modules/`, `@routes` → `src/routes/`, `@environments` → `src/environments/`.
- No barrel `index.ts` files unless the module is large and deeply nested.

---

## Testing Standards

- Unit tests: `*.spec.ts` / `*.test.ts` alongside source files.
- Test services with mock repositories (`jest.fn()` or class mocks).
- Test `providerFactory` behavior per environment value.
- No browser globals in unit tests — use JSDOM.
- Component tests with React Testing Library for pages with real user interactions.
