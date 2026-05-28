---
name: update-docs
description: Identify and update required technical documentation based on implemented changes in Cal y Canto repositories.
version: 1.0.0
---

# update-docs Skill

## Instructions

Use `docs/documentation-standards.md` to determine which documentation must be updated based on the changes made.

### Steps

1. Review recent changes across all affected repositories.
2. Identify which files need updating using this mapping:

| Change type | Files to update |
| --- | --- |
| Data model / schema change | `docs/data-model.md` |
| Backend library or infra change | `docs/backend-standards.md` |
| Frontend library or build change | `docs/frontend-standards.md` |
| New/changed API endpoint | `../services-cal-y-canto/docs/05-api.md` |
| New module (backend) | `../services-cal-y-canto/docs/04-modules.md` |
| New module (frontend) | `../frontend-cal-y-canto/docs/04-modules.md` |
| Auth change | `../services-cal-y-canto/docs/07-authentication.md` |
| Environment variable change | `../services-cal-y-canto/docs/08-environment.md` or `../frontend-cal-y-canto/docs/06-environment.md` |
| OpenAPI decorator added | `../services-cal-y-canto/docs/09-openapi.md` |
| Routing change | `../frontend-cal-y-canto/docs/05-routing.md` |
| Documentation process change | `docs/documentation-standards.md` |

3. Update each affected file, maintaining consistency with existing content.
4. Keep all technical documentation in English.
5. After updating, summarize which files were changed and why.
