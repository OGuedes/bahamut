# Ativação do maestro por projeto — desenho

Data: 2026-12-29 · Tamanho: mudança pequena · Versão alvo: 0.3.0

## Intenção
O usuário quer digitar um único comando do maestro num projeto e, a partir daí, não precisar mais chamar as outras skills do plugin com `/`: o Claude as usa sozinho na hora certa. Hoje a única outra skill é `interview-me`; o painel (etapa 2) e a orquestração (etapa 3) entram na mesma regra depois.

## Objetivos
- `/maestro:start` liga o maestro no projeto, uma vez só.
- Em toda conversa nova num projeto ligado, o Claude recebe as regras do maestro sem ação do usuário.
- Com o maestro ligado, pedido de projeto ou funcionalidade nova sem spec em `specs/` dispara a entrevista (`interview-me`) antes de qualquer código.

## Não-objetivos
- Painel e orquestração (etapas 2 e 3).
- Disparar em projetos onde o maestro não foi ligado.

## Antiobjetivos (seria falha mesmo funcionando)
- Interromper ajustes, correções ou perguntas com uma entrevista.
- Deixar instruções órfãs no projeto depois de desinstalar o plugin.
- Brigar com a skill de brainstorming do superpowers fora dos projetos ligados.

## Abordagens consideradas
1. **Arquivo `.maestro.json` + hook `SessionStart` do plugin — escolhida.** Isolado, some junto com o plugin, e o arquivo serve depois para fases e prazos do painel.
2. Escrever as regras no `CLAUDE.md` do projeto. Sem hook, mas mistura texto do plugin com o do usuário e deixa regras órfãs ao desinstalar.
3. Hook `UserPromptSubmit` que avalia cada mensagem. Agressivo demais; interromperia pedidos pequenos.

Também decidido: ativação **por projeto** (não por conversa).

## Desenho
- **Skill `start`** (`skills/start/SKILL.md`, chamada como `/maestro:start`):
  - primeira vez: cria `.maestro.json` na raiz do projeto (raiz do git ou diretório atual) com `version`, `activatedAt` e `language`; avisa que ligou; se não houver spec em `specs/`, oferece começar a entrevista;
  - já ligado: mostra a situação (specs em `specs/` e o status de cada uma).
- **Skill `stop`** (`/maestro:stop`): pede confirmação e apaga `.maestro.json`. *(Nome por analogia ao `start`: decisão do Claude.)*
- **Hook `SessionStart`** (`hooks/hooks.json` + script bash, sem Node): se existir `.maestro.json` na raiz do projeto, injeta como contexto as regras do maestro e a lista de specs; senão, não faz nada.
- **Regras do maestro** (texto injetado pelo hook e também aplicado pela `start` na conversa em que é chamada):
  - projeto ou funcionalidade nova sem spec em `specs/` → usar `interview-me` antes de codar;
  - ajuste, correção, pergunta → seguir direto;
  - nesses projetos, `interview-me` tem prioridade sobre o brainstorming para pedidos novos sem spec.
- `/interview-me` manual continua funcionando.

## Escolhas do Claude (o usuário pode mudar)
- `.maestro.json` é versionado no git.
- A linha de metadados da spec passa a ter rótulos e valores fixos em inglês (`> Status: draft | approved · Created: YYYY-MM-DD · Updated: YYYY-MM-DD`), com tradução opcional ao lado — sugestão da revisão da etapa 1.
- Versão 0.3.0.

## Para quem for construir
- Confirmar na documentação oficial o formato de hooks em plugin (`hooks/hooks.json`, `${CLAUDE_PLUGIN_ROOT}`, saída `additionalContext` do `SessionStart`) e o nome do comando de uma skill de plugin.
- Testar: hook em projeto com e sem `.maestro.json`; `start` em projeto novo e já ligado; `stop`; `claude plugin validate`.
