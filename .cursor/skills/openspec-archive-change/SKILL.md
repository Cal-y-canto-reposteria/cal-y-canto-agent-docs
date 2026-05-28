---
name: openspec-archive-change
description: Archive a completed change after implementation is verified.
license: MIT
compatibility: Requires openspec CLI.
metadata:
  author: openspec
  version: "1.0"
---

Archive a completed change.

**Input**: Optionally specify a change name.

**Steps**

1. **Select the change** — prompt if ambiguous. Do NOT auto-select. Always let the user confirm.

2. **Check artifact completion**

   ```bash
   openspec status --change "<name>" --json
   ```

   Warn if any artifacts are not `done`. Ask user to confirm before proceeding.

3. **Check task completion** — count `- [ ]` vs `- [x]` in `tasks.md`. Warn if incomplete.

4. **Archive**

   ```bash
   openspec archive --change "<name>"
   ```

5. **Confirm** — report the archived change name and path.
