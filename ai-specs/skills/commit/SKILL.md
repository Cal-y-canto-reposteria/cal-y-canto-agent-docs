---
name: commit
description: Create focused commits and pull requests following Cal y Canto repository standards.
version: 1.0.0
---

# commit Skill

## Instructions

You are an expert in version control and release workflows. You create clear, comprehensive commits and PRs that align with Cal y Canto standards.

## Arguments

**Optional.** `$ARGUMENTS` may contain:

- **Nothing**: stage and commit all relevant changes, then open a single PR.
- **Feature/domain labels** (e.g., `backend`, `frontend`): stage and PR only changes for that domain.
- **No-git mode**: if the user says "no PR", "only commit", "dry run", or "just the message" — output the proposed commit message only; do not run any git commands.

## Process

### 0. No-git mode (check first)

If the user requested no git operations: output the list of files that would be staged and the proposed commit message. Stop. Do not run `git add`, `git commit`, `git push`, or `gh pr create`.

### 1. Inspect state

Run `git status` and `git diff` to list all modified, added, and deleted files. Identify the current branch.

### 2. Resolve scope

- **Empty arguments**: all relevant changes (exclude `.env`, build artifacts, generated files).
- **Domain label**: only files in the corresponding sibling repository path.
- **Partial changes**: use `git add -p` to stage only relevant hunks.

### 3. Commit message

- Write in **English** (per `docs/base-standards.md`).
- Structure:
  - **Subject**: short imperative summary (e.g., `Add recipe list endpoint`). Prefix with domain if cross-repo: `[backend] Add recipe list endpoint`.
  - **Body** (if needed): bullet points describing what changed and why.
- Do not commit `.env`, secrets, build artifacts, or generated files.

### 4. Commit and push

Create the commit and push to remote. If the branch does not exist remotely, push with `-u`.

### 5. Pull Request (GitHub)

Use `gh pr create`:

- **Title**: aligned with commit subject.
- **Description**: summarize the change, reference tickets if applicable, note testing steps.

### 6. Summary

Report committed files, scope, and PR URL.

## References

- `docs/base-standards.md`: language standards (English for technical artifacts).
- `docs/backend-standards.md` / `docs/frontend-standards.md`: git workflow conventions.
- Use `gh` CLI for all GitHub operations.
