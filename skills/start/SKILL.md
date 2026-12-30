---
name: start
description: Turn bahamut on for this project. Use only when the user types /bahamut:start or explicitly asks to activate bahamut.
disable-model-invocation: true
allowed-tools: Read, Write, Bash, Glob, AskUserQuestion, Skill
---

# bahamut: start

Turns bahamut on for the current project. Once on, a SessionStart hook gives Claude the bahamut rules in every new conversation in this project, so the user never has to type the other bahamut commands.

Write every message to the user in the user's language. This file stays in English.

## Steps

1. **Find the project root.** Run `git rev-parse --show-toplevel`. If it fails (not a git repository), use the current directory.

2. **If `<root>/.bahamut.json` does not exist, create it:**

   ```json
   {"version": 1, "activatedAt": "YYYY-MM-DD", "language": "<BCP 47 tag>"}
   ```

   - `activatedAt`: today's date.
   - `language`: the language the user is writing in (for example `en`, `pt-BR`).

   Then tell the user, in one line, that bahamut is on and applies to every new conversation in this project. Remind them to commit `.bahamut.json` so the setting travels with the repository.

3. **If `.bahamut.json` already exists, do not rewrite it.** Keep `activatedAt` as it is. Tell the user bahamut was already on since that date, and list the specs (`specs/spec-*.md`) with their status:
   - status = the value after `Status:` on the first line that starts with `> Status:`, up to `·` or the end of the line;
   - no such line → `no status`;
   - no files → say there are no specs yet.

4. **Apply the bahamut rules for the rest of this conversation** (the same rules the hook gives every new conversation):
   - When the user asks to build a new project or a new feature that has no spec in specs/, run the bahamut:interview-me skill before writing any code. Do not wait for the user to type /interview-me.
   - Small changes, bug fixes, refactors and questions go straight ahead, with no interview.
   - In this project, bahamut:interview-me takes priority over any other brainstorming or planning skill for new requests without a spec. Other skills can still run after the spec exists.
   - Reply in the user's language.

5. **Only when step 2 created the file, and `specs/` has no `spec-*.md` file,** ask with AskUserQuestion whether they want to start the project interview now. If yes, invoke the `bahamut:interview-me` skill. If no, stop here: the interview will run on its own when they ask for something new.
