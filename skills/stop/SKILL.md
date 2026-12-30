---
name: stop
description: Turn bahamut off for this project. Use only when the user types /bahamut:stop or explicitly asks to deactivate bahamut.
disable-model-invocation: true
allowed-tools: Read, Bash, AskUserQuestion
---

# bahamut: stop

Turns bahamut off for the current project by deleting `.bahamut.json`.

Write every message to the user in the user's language. This file stays in English.

## Steps

1. **Find the project root.** Run `git rev-parse --show-toplevel`. If it fails (not a git repository), use the current directory.

2. **If `<root>/.bahamut.json` does not exist,** tell the user bahamut is already off in this project and stop.

3. **If it exists,** ask with AskUserQuestion to confirm turning bahamut off. If they decline, change nothing.

4. **On confirmation,** run:

   ```bash
   rm -- "<root>/.bahamut.json"
   ```

   Then tell the user:
   - `specs/` was not touched; their specs are still there;
   - the bahamut rules stop applying from the next conversation (this one already has them loaded);
   - `/bahamut:start` turns it back on, and they may want to commit the deletion.
