# Ativação do bahamut por projeto — Plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `/bahamut:start` liga o bahamut num projeto (cria `.bahamut.json`); daí em diante um hook `SessionStart` passa as regras do bahamut ao Claude em toda conversa nova, e pedidos novos sem spec disparam a `interview-me` sozinhos.

**Architecture:** Duas skills novas (`start`, `stop`) em Markdown e um hook `SessionStart` em bash puro que lê `.bahamut.json` na raiz do projeto e imprime JSON com `hookSpecificOutput.additionalContext`. Sem `.bahamut.json`, o hook não imprime nada.

**Tech Stack:** Plugin do Claude Code (skills em Markdown, `hooks/hooks.json`), bash 5 sem dependências externas (nem `jq`, nem Node), teste em bash.

**Spec:** `docs/superpowers/specs/2026-12-29-bahamut-ativacao-design.md`

## Global Constraints

- Arquivos do plugin em inglês; a saída para o usuário no idioma dele (regra já existente na `interview-me`).
- Hook em bash puro: não usar `jq`, `node` nem `python`. Usar `printf`, não heredoc (bash 5.3 trava com heredoc em hooks; ver obra/superpowers#571).
- Raiz do projeto = `git -C "$dir" rev-parse --show-toplevel`, senão o próprio diretório; `dir` = `${CLAUDE_PROJECT_DIR:-$PWD}`.
- Arquivo de ativação: `.bahamut.json` na raiz, versionado no git. Conteúdo: `{"version": 1, "activatedAt": "YYYY-MM-DD", "language": "<BCP 47>"}`.
- Comandos: `/bahamut:start` e `/bahamut:stop` (skills `start` e `stop` do plugin `bahamut`).
- Linha de metadados da spec, rótulos e valores fixos em inglês: `> Status: draft | approved · Created: YYYY-MM-DD · Updated: YYYY-MM-DD` (tradução opcional depois, entre parênteses).
- Versão do plugin: `0.3.0` em `plugin.json` e `marketplace.json`.
- Commits em Conventional Commits, em português, sem linha de coautoria (fluxo-git do usuário). Trabalho na branch `feature/ativacao-por-projeto`.

## Review Focus

- Projeto sem `.bahamut.json` → o hook não imprime nada e sai com código 0 (nunca quebra a abertura da sessão).
- Conversa aberta numa subpasta do projeto → o hook acha o `.bahamut.json` na raiz do git.
- Nome de spec com aspas ou barra invertida → o JSON impresso continua válido.
- Pasta fora de um repositório git → usa o próprio diretório como raiz.
- `/bahamut:start` num projeto já ligado → não sobrescreve `activatedAt`; só mostra a situação.

---

### Task 1: Hook `SessionStart`

**Files:**
- Create: `hooks/hooks.json`
- Create: `hooks/session-start` (executável)
- Test: `tests/session-start.test.sh` (executável)

**Interfaces:**
- Produces: script `hooks/session-start` sem argumentos; lê `CLAUDE_PROJECT_DIR` (ou `PWD`); stdout vazio ou um objeto JSON `{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"<texto>"}}`; sempre `exit 0`.
- O texto de `additionalContext` começa com a linha `bahamut is active in this project.` — a Task 2 repete essas mesmas regras.

- [ ] **Step 1: Escrever o teste que falha** — `tests/session-start.test.sh`, bash com `set -u`, cria pastas temporárias com `mktemp -d` e roda `CLAUDE_PROJECT_DIR=<pasta> hooks/session-start`. Casos (cada um imprime `ok - <nome>` ou `not ok - <nome>` e o script sai com 1 se algum falhar):
  - `sem_ativacao`: pasta vazia → stdout vazio, código 0.
  - `ativado_sem_specs`: pasta com `.bahamut.json` → stdout é JSON válido (`python3 -m json.tool` no teste é permitido), `hookEventName` = `SessionStart`, `additionalContext` contém `bahamut is active in this project.` e `No specs yet`.
  - `ativado_com_specs`: `specs/spec-login.md` com a linha `> Status: approved · Created: 2026-12-01 · Updated: 2026-12-02` → contexto contém `spec-login.md (approved)`.
  - `subpasta_git`: `git init` na pasta, `.bahamut.json` na raiz, `CLAUDE_PROJECT_DIR` = `<pasta>/src/app` → contexto contém `bahamut is active`.
  - `nome_com_aspas`: spec `specs/spec-a"b.md` → stdout continua JSON válido.
  - `spec_sem_status`: spec sem linha de status → aparece como `(no status)`.

- [ ] **Step 2: Rodar e ver falhar**
  Run: `bash tests/session-start.test.sh`
  Expected: `not ok` nos casos ativados (o script ainda não existe).

- [ ] **Step 3: Implementar `hooks/session-start`**
  Bash com `set -u` (sem `-e`, para nunca falhar a sessão). Acha a raiz; se não houver `.bahamut.json`, `exit 0`. Monta o texto, escapa para JSON (`\` → `\\`, `"` → `\"`, quebra de linha → `\n`, tab → `\t`) com expansão de parâmetros do bash e imprime com `printf`. Status de cada spec: valor depois de `Status:` na primeira linha que começa com `> Status:`, até `·` ou fim da linha, sem espaços; ausente → `no status`. Texto exato (as linhas de spec substituem `{SPECS}`; sem specs, `{SPECS}` = `- No specs yet in specs/.`):

  ```text
  bahamut is active in this project (.bahamut.json found). Follow these rules for the whole session:
  - When the user asks to build a new project or a new feature that has no spec in specs/, run the bahamut:interview-me skill before writing any code. Do not wait for the user to type /interview-me.
  - Small changes, bug fixes, refactors and questions go straight ahead, with no interview.
  - In this project, bahamut:interview-me takes priority over any other brainstorming or planning skill for new requests without a spec. Other skills can still run after the spec exists.
  - Reply in the user's language.
  Specs in specs/:
  {SPECS}
  ```
  Primeira linha do contexto precisa conter `bahamut is active in this project` (o teste confere isso).

- [ ] **Step 4: Escrever `hooks/hooks.json`**

  ```json
  {
    "hooks": {
      "SessionStart": [
        {
          "matcher": "startup|clear|compact",
          "hooks": [
            { "type": "command", "command": "\"${CLAUDE_PLUGIN_ROOT}/hooks/session-start\"" }
          ]
        }
      ]
    }
  }
  ```

- [ ] **Step 5: Rodar e ver passar**
  Run: `chmod +x hooks/session-start tests/session-start.test.sh && bash tests/session-start.test.sh && claude plugin validate .`
  Expected: só linhas `ok - ...` e `✔ Validation passed`.

- [ ] **Step 6: Commit**
  `git add hooks tests && git commit -m "feat: adiciona hook que liga as regras do bahamut no início da sessão"`

### Task 2: Skills `start` e `stop`

**Files:**
- Create: `skills/start/SKILL.md`
- Create: `skills/stop/SKILL.md`

**Interfaces:**
- Consumes: o texto das regras da Task 1 (copiar as quatro regras, sem a lista de specs).
- Produces: comandos `/bahamut:start` e `/bahamut:stop`.

- [ ] **Step 1: Escrever `skills/start/SKILL.md`** — frontmatter: `name: start`, `description: Turn bahamut on for this project. Use only when the user types /bahamut:start or explicitly asks to activate bahamut.`, `disable-model-invocation: true`, `allowed-tools: Read, Write, Bash, Glob, AskUserQuestion, Skill`. Corpo em inglês, no idioma do usuário na saída:
  1. Achar a raiz (`git rev-parse --show-toplevel`, senão o diretório atual).
  2. Se não existe `.bahamut.json`: criar com `version: 1`, `activatedAt` = data de hoje, `language` = idioma do usuário; dizer em uma linha que o bahamut está ligado e que vale para toda conversa nova neste projeto; lembrar de commitar `.bahamut.json`.
  3. Se já existe: não reescrever; mostrar `activatedAt` e a lista de specs com status (mesma regra de status da Task 1).
  4. Aplicar as quatro regras do bahamut no resto desta conversa (texto copiado da Task 1).
  5. Se `specs/` não tem nenhuma `spec-*.md`: perguntar com AskUserQuestion se quer começar a entrevista agora; se sim, chamar a skill `bahamut:interview-me`.

- [ ] **Step 2: Escrever `skills/stop/SKILL.md`** — frontmatter: `name: stop`, `description: Turn bahamut off for this project. Use only when the user types /bahamut:stop or explicitly asks to deactivate bahamut.`, `disable-model-invocation: true`, `allowed-tools: Read, Bash, AskUserQuestion`. Corpo: achar a raiz; sem `.bahamut.json` → dizer que já está desligado; com → confirmar com AskUserQuestion e apagar com `rm -- "<raiz>/.bahamut.json"`; dizer que `specs/` não foi tocada e que as regras deixam de valer a partir da próxima conversa.

- [ ] **Step 3: Verificar**
  Run: `claude plugin validate . && claude plugin details bahamut@bahamut`
  Expected: `✔ Validation passed`; inventário com `Skills (3)  interview-me, start, stop` (ou ordem equivalente) e `Hooks (1)`.

- [ ] **Step 4: Commit**
  `git add skills/start skills/stop && git commit -m "feat: adiciona comandos /bahamut:start e /bahamut:stop"`

### Task 3: Linha de status fixa, versão e READMEs

**Files:**
- Modify: `skills/interview-me/SKILL.md` (parágrafo da linha de metadados, Phase 5 "Output Location")
- Modify: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`
- Modify: `README.md`, `README.pt-BR.md`

- [ ] **Step 1:** Em `SKILL.md`, trocar "labels in the user's language are fine, values keep this format" por: labels and values stay exactly in English, in this format, because the bahamut hook and dashboard parse them; a translation may follow in parentheses at the end of the line.
- [ ] **Step 2:** Versão `0.3.0` nos dois manifestos.
- [ ] **Step 3:** Nos dois READMEs, nova seção logo depois de "O que já funciona"/"What works today": como ligar (`/bahamut:start`), o que passa a acontecer sozinho, como desligar (`/bahamut:stop`), e que o `.bahamut.json` vai para o git. Na tabela de etapas, marcar a ativação como pronta. Atualizar a árvore de pastas com `hooks/`, `skills/start/`, `skills/stop/`, `tests/`.
- [ ] **Step 4: Verificar**
  Run: `claude plugin validate . && grep -n 'Status:' skills/interview-me/SKILL.md && bash tests/session-start.test.sh`
  Expected: validação passa; a linha de status aparece com rótulos em inglês; testes `ok`.
- [ ] **Step 5: Commit**
  `git add -A && git commit -m "docs: documenta a ativação por projeto e fixa a linha de status da spec (0.3.0)"`

### Task 4: Teste de ponta a ponta

- [ ] **Step 1:** `claude plugin details bahamut@bahamut` mostra 3 skills e 1 hook (o plugin lê da pasta `~/projetos/bahamut`, então já está atualizado).
- [ ] **Step 2:** Numa pasta temporária com `git init` e `.bahamut.json`, rodar `CLAUDE_PLUGIN_ROOT=~/projetos/bahamut CLAUDE_PROJECT_DIR=<pasta> ~/projetos/bahamut/hooks/session-start` e conferir o JSON.
- [ ] **Step 3:** Rodar `claude -p "Which project rules are active in this session? Answer in one line."` dentro dessa pasta e conferir que a resposta cita o bahamut (prova de que o hook roda numa sessão real). Repetir numa pasta sem `.bahamut.json` e conferir que não cita.
- [ ] **Step 4:** Registrar o resultado no PR. O teste interativo de `/bahamut:start` (que faz perguntas) fica com o usuário, numa sessão nova.
