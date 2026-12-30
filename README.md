# bahamut

🇺🇸 **English** · 🇧🇷 [Português](README.pt-BR.md)

A [Claude Code](https://code.claude.com) plugin for planning and tracking software projects, in English or Portuguese.

The idea is simple: before any code is written, bahamut interviews you about the project and writes a **spec**. In the next stages it will show project progress on a dashboard and split the work across subagents, each running on the model best suited to the task.

The name comes from Bahamut, the king of dragons and the strongest summon in Final Fantasy: fitting for a plugin that will summon subagents. Before v0.4.0 the plugin was called throne (and, earlier, maestro).

## What works today (stage 1)

**Project interview** — the `interview-me` skill:

- reads a free-text idea, a file, or a GitHub issue;
- talks in your language (English, Portuguese, or another) and asks one question at a time, with options to pick from, pushing back when something looks risky or contradictory;
- can run an optional red-team pass, an agent that attacks the design to find gaps before you code;
- saves the result under `specs/` in your project:
  - `specs/spec-<name>.md` — the spec, in the interview language;
  - `specs/.spec-<name>.interview.json` — interview state, so you can resume later;
- with `--verify`, compares an existing spec against the current code and reports drift.

Usage, inside Claude Code, from your project folder:

```text
/interview-me a to-do list app with login
/interview-me docs/idea.md
/interview-me #42
/interview-me --verify specs/spec-todo-app.md
```

## Turn it on per project

Run this once, inside Claude Code, in your project folder:

```text
/bahamut:start
```

It creates a `.bahamut.json` file at the project root. From then on, every new conversation in that project starts with the bahamut rules loaded, so you don't have to type the commands yourself:

- ask for a new project or a new feature that has no spec in `specs/`, and the interview starts on its own before any code is written;
- small changes, bug fixes and questions go straight ahead, with no interview;
- `/interview-me` still works by hand whenever you want it.

Commit `.bahamut.json` so the setting travels with the repository. To turn it off, run `/bahamut:stop`: it deletes `.bahamut.json` and leaves `specs/` alone. Projects without `.bahamut.json` are never affected.

## Roadmap

| Stage | What it is | Status |
|---|---|---|
| 1. Interview | Pre-coding interview that writes a spec to `specs/` | ✅ done |
| 1b. Activation | `/bahamut:start` turns bahamut on per project; the interview then runs on its own | ✅ done |
| 2. Dashboard | HTML page with overall progress, per-phase percentage, deadlines, what is in prototype, specs, skills and plugins in use, and what each subagent is doing | 🗓️ in design |
| 3. Orchestration | Splits work across subagents, each on the best-fit model (Opus, Fable, Sonnet, Haiku) | 🗓️ in design |

The dashboard will read `specs/`, which is why the interview already saves everything there.

## Installation

The repository is private for now: installing from GitHub requires access to it and a logged-in `gh`.

Inside Claude Code:

```text
/plugin marketplace add OGuedes/bahamut
/plugin install bahamut@bahamut
```

Or from a terminal:

```bash
claude plugin marketplace add OGuedes/bahamut
```

```bash
claude plugin install bahamut@bahamut
```

From a local clone:

```bash
claude plugin marketplace add ~/projetos/bahamut
```

To uninstall:

```bash
claude plugin uninstall bahamut@bahamut
```

## Layout

```text
bahamut/
├── .claude-plugin/
│   ├── plugin.json         # plugin manifest
│   └── marketplace.json    # this repo is also the marketplace
├── hooks/
│   ├── hooks.json          # registers the SessionStart hook
│   └── session-start       # loads the bahamut rules when .bahamut.json exists
├── skills/
│   ├── interview-me/       # interview skill (adapted, MIT by Sorbh)
│   │   ├── SKILL.md
│   │   ├── STYLE_PRESETS.md
│   │   ├── VERIFY.md
│   │   └── LICENSE
│   ├── start/              # /bahamut:start
│   └── stop/               # /bahamut:stop
├── tests/
│   └── session-start.test.sh
├── LICENSE
├── README.md               # English
└── README.pt-BR.md         # Portuguese
```

## Credits and references

- **[Sorbh/interview-me](https://github.com/Sorbh/interview-me)** (MIT, © 2026 Saurabh Kumar) — the interview skill is **copied** from here and adapted: it replies in the user's language and saves specs under `specs/`. The original license notice is kept in [`skills/interview-me/LICENSE`](skills/interview-me/LICENSE).
- **[hoangsonww/Claude-Code-Agent-Monitor](https://github.com/hoangsonww/Claude-Code-Agent-Monitor)** (MIT) — **inspiration** for the dashboard: capturing agent activity through hooks. No code copied.
- **[Yeachan-Heo/oh-my-claudecode](https://github.com/Yeachan-Heo/oh-my-claudecode)** (MIT) — **inspiration** for orchestration: the rule for which model takes which task. No code copied.
- **[ruvnet/ruflo](https://github.com/ruvnet/ruflo)** (MIT) — **inspiration** for agent swarms; possible optional integration later. No code copied.

## License

[MIT](LICENSE) © 2026 OGuedes. The `skills/interview-me/` directory contains work derived from interview-me, also MIT.
