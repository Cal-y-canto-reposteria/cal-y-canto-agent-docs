---
name: openspec-apply-change
description: Implement tasks from an OpenSpec change. Use when the user wants to start implementing, continue implementation, or work through tasks.
license: MIT
compatibility: Requires openspec CLI.
metadata:
  author: openspec
  version: "1.0"
---

Implement tasks from an OpenSpec change.

**Input**: Optionally specify a change name. If omitted, check conversation context or prompt for selection.

**Steps**

1. **Select the change** — infer from context, auto-select if only one active change, or prompt user.

2. **Check status**

   ```bash
   openspec status --change "<name>" --json
   ```

3. **Get apply instructions**

   ```bash
   openspec instructions apply --change "<name>" --json
   ```

   Read all `contextFiles` (proposal, design, specs, tasks).

4. **Read context** — read `openspec/config.yaml` to understand domain mapping and mandatory steps.

5. **Implement tasks one by one**

   For each incomplete task:
   - Announce: "Implementing: [task name]"
   - Follow `docs/openspec-tasks-mandatory-steps.md` for mandatory steps
   - Apply domain agent spec (`ai-specs/agents/backend-developer.md` or `frontend-developer.md`)
   - Mark task complete in `tasks.md` when done
   - Confirm before moving to the next task

6. **When all tasks complete**

   > "All tasks complete. Run `/opsx:archive <name>` to finalize."
