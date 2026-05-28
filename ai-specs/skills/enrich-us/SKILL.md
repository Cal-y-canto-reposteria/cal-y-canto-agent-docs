---
name: enrich-us
description: Analyze and enhance a vague user story or feature request into an implementation-ready ticket with full technical detail, acceptance criteria, and domain context for Cal y Canto.
version: 1.0.0
---

# enrich-us Skill

## Instructions

Please analyze and enrich the following request: $ARGUMENTS

### Steps

1. Understand the request — identify the domain (backend, frontend, or both).
2. Act as a product expert with technical knowledge of Cal y Canto.
3. Decide if the request has enough detail for autonomous implementation. Validate that it includes:
   - Full functionality description
   - Affected domain(s) and repositories
   - Required endpoints / routes / components
   - Files/modules to create or modify (following hexagonal architecture)
   - Definition of done (implementation + tests + documentation)
   - Edge cases and error handling
4. If it lacks detail, produce an enhanced version that is specific and implementation-ready.
5. Output format:
   - `## Original`
   - `## Enhanced`

### Enhanced request must include

- **Domain**: `[backend]`, `[frontend]`, or both
- **Repository path(s)**: `../services-cal-y-canto` and/or `../frontend-cal-y-canto`
- **Agent**: which agent spec to use (`ai-specs/agents/backend-developer.md` / `frontend-developer.md`)
- **Affected modules** following the hexagonal pattern
- **API contract** (if backend): endpoints, DTOs, response shapes
- **UI contract** (if frontend): routes, components, states
- **Acceptance criteria**: specific, testable conditions
- **Out of scope**: what is explicitly not included

## Notes

- Always use technical context from `docs/base-standards.md`, `docs/backend-standards.md`, `docs/frontend-standards.md`, and `docs/data-model.md`.
- Prices are in COP. User-facing strings in Spanish, technical artifacts in English.
- If the request spans both repos, label each section with `[backend]` or `[frontend]`.
