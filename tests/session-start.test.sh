#!/usr/bin/env bash
# Tests for hooks/session-start. Run: bash tests/session-start.test.sh
set -u

HOOK="$(cd "$(dirname "$0")/.." && pwd)/hooks/session-start"
FAIL=0
TMPS=()
cleanup() { rm -rf "${TMPS[@]}"; }
trap cleanup EXIT

newdir() { local d; d="$(mktemp -d)"; TMPS+=("$d"); printf '%s' "$d"; }
activate() { printf '{"version": 1, "activatedAt": "2026-12-30", "language": "en"}\n' > "$1/.bahamut.json"; }
run_hook() { OUT="$(CLAUDE_PROJECT_DIR="$1" bash "$HOOK")"; CODE=$?; }
context() { printf '%s' "$OUT" | python3 -c 'import json,sys; d=json.load(sys.stdin)["hookSpecificOutput"]; assert d["hookEventName"]=="SessionStart"; print(d["additionalContext"])' 2>/dev/null; }
check() { if [ "$2" = 0 ]; then echo "ok - $1"; else echo "not ok - $1"; FAIL=1; fi; }

# sem_ativacao
d="$(newdir)"; run_hook "$d"
[ -z "$OUT" ] && [ "$CODE" = 0 ]; check sem_ativacao $?

# ativado_sem_specs
d="$(newdir)"; activate "$d"; run_hook "$d"
ctx="$(context)" && [ "$CODE" = 0 ] && [[ "$ctx" == *"bahamut is active in this project"* ]] && [[ "$ctx" == *"No specs yet"* ]]; check ativado_sem_specs $?

# ativado_com_specs
d="$(newdir)"; activate "$d"; mkdir -p "$d/specs"
printf '# Login\n\n> Status: approved · Created: 2026-12-01 · Updated: 2026-12-02\n' > "$d/specs/spec-login.md"
run_hook "$d"
ctx="$(context)" && [[ "$ctx" == *"spec-login.md (approved)"* ]]; check ativado_com_specs $?

# subpasta_git
d="$(newdir)"; git -C "$d" init -q; activate "$d"; mkdir -p "$d/src/app"
run_hook "$d/src/app"
ctx="$(context)" && [[ "$ctx" == *"bahamut is active"* ]]; check subpasta_git $?

# nome_com_aspas
d="$(newdir)"; activate "$d"; mkdir -p "$d/specs"
printf '> Status: draft\n' > "$d/specs/spec-a\"b.md"
run_hook "$d"
ctx="$(context)" && [[ "$ctx" == *'spec-a"b.md (draft)'* ]]; check nome_com_aspas $?

# nome_com_barra_invertida
d="$(newdir)"; activate "$d"; mkdir -p "$d/specs"
printf '> Status: draft\n' > "$d/specs/spec-a\\b.md"
run_hook "$d"
ctx="$(context)" && [[ "$ctx" == *'spec-a\b.md (draft)'* ]]; check nome_com_barra_invertida $?

# spec_sem_status
d="$(newdir)"; activate "$d"; mkdir -p "$d/specs"
printf '# No status here\n' > "$d/specs/spec-x.md"
run_hook "$d"
ctx="$(context)" && [[ "$ctx" == *"spec-x.md (no status)"* ]]; check spec_sem_status $?

# fora_do_git_subpasta: outside git, a subfolder is its own root (no walking up)
d="$(newdir)"; activate "$d"; mkdir -p "$d/sub"
run_hook "$d/sub"
[ -z "$OUT" ] && [ "$CODE" = 0 ]; check fora_do_git_subpasta $?

# so_arquivos_spec: only specs/spec-*.md count as specs
d="$(newdir)"; activate "$d"; mkdir -p "$d/specs"
printf '# notes\n' > "$d/specs/notes.md"
run_hook "$d"
ctx="$(context)" && [[ "$ctx" == *"No specs yet"* ]] && [[ "$ctx" != *"notes.md"* ]]; check so_arquivos_spec $?

# nome_com_controle: a spec name with a control character is skipped, JSON stays valid
d="$(newdir)"; activate "$d"; mkdir -p "$d/specs"
printf '> Status: draft\n' > "$d/specs/spec-a$(printf '\033')b.md"
printf '> Status: draft\n' > "$d/specs/spec-ok.md"
run_hook "$d"
ctx="$(context)" && [[ "$ctx" == *"spec-ok.md (draft)"* ]] && [[ "$ctx" != *"spec-a"* ]]; check nome_com_controle $?

# status_com_controle: control characters in a status value are removed
d="$(newdir)"; activate "$d"; mkdir -p "$d/specs"
printf '> Status: dr\001aft\n' > "$d/specs/spec-c.md"
run_hook "$d"
ctx="$(context)" && [[ "$ctx" == *"spec-c.md (draft)"* ]]; check status_com_controle $?

exit "$FAIL"
