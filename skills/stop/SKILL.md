---
name: stop
description: Turn throne off for this project. Use only when the user types /throne:stop or explicitly asks to deactivate throne.
disable-model-invocation: true
allowed-tools: Read, Bash, AskUserQuestion
---

# throne: stop

Turns throne off for the current project by deleting `.throne.json`.

Write every message to the user in the user's language. This file stays in English.

## Steps

1. **Find the project root.** Run `git rev-parse --show-toplevel`. If it fails (not a git repository), use the current directory.

2. **If `<root>/.throne.json` does not exist,** tell the user throne is already off in this project and stop.

3. **If it exists,** ask with AskUserQuestion to confirm turning throne off. If they decline, change nothing.

4. **On confirmation,** run:

   ```bash
   rm -- "<root>/.throne.json"
   ```

   Then tell the user:
   - `specs/` was not touched; their specs are still there;
   - the throne rules stop applying from the next conversation (this one already has them loaded);
   - `/throne:start` turns it back on, and they may want to commit the deletion.
