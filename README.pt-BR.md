# maestro

🇺🇸 [English](README.md) · 🇧🇷 **Português**

Plugin do [Claude Code](https://code.claude.com) para planejar e acompanhar projetos, em português ou inglês.

A ideia é simples: antes de escrever código, o maestro entrevista você sobre o projeto e escreve uma **spec** (especificação). Depois, nas próximas etapas, ele vai mostrar o andamento do projeto num painel e dividir o trabalho entre subagentes, cada um no modelo de IA mais adequado à tarefa.

## O que já funciona (etapa 1)

**Entrevista de projeto** — a skill `interview-me`:

- lê uma ideia em texto, um arquivo ou uma issue do GitHub;
- conversa no seu idioma (português, inglês ou outro) e faz perguntas uma de cada vez, com opções para escolher, e questiona quando algo parece arriscado ou contraditório;
- pode rodar um "red team" opcional, um agente que ataca o design para achar falhas antes de você codar;
- salva o resultado em `specs/` no seu projeto:
  - `specs/spec-<nome>.md` — a spec, no idioma da entrevista;
  - `specs/.spec-<nome>.interview.json` — o estado da entrevista, para retomar depois;
- com `--verify`, compara uma spec antiga com o código atual e aponta o que mudou.

Como usar, dentro do Claude Code, na pasta do seu projeto:

```text
/interview-me quero um app de lista de tarefas com login
/interview-me docs/ideia.md
/interview-me #42
/interview-me --verify specs/spec-lista-de-tarefas.md
```

## Etapas planejadas

| Etapa | O que é | Situação |
|---|---|---|
| 1. Entrevista | Entrevista antes de codar, que gera uma spec em `specs/` | ✅ pronta |
| 2. Painel | Página HTML com barra de progresso geral, porcentagem por fase, prazos, o que está em protótipo, specs, skills e plugins usados e o que cada subagente está fazendo | 🗓️ em design |
| 3. Orquestração | Divide o trabalho entre subagentes, cada um no modelo mais adequado (Opus, Fable, Sonnet, Haiku) | 🗓️ em design |

O painel vai ler a pasta `specs/`, por isso a entrevista já salva tudo lá.

## Como instalar

O repositório é privado por enquanto: para instalar pelo GitHub você precisa ter acesso a ele e estar logado no `gh`.

No Claude Code:

```text
/plugin marketplace add OGuedes/maestro
/plugin install maestro@maestro
```

Ou no terminal:

```bash
claude plugin marketplace add OGuedes/maestro
```

```bash
claude plugin install maestro@maestro
```

Para testar a partir de uma cópia local (por exemplo, depois de clonar):

```bash
claude plugin marketplace add ~/projetos/maestro
```

Para remover:

```bash
claude plugin uninstall maestro@maestro
```

## Estrutura

```text
maestro/
├── .claude-plugin/
│   ├── plugin.json         # manifesto do plugin
│   └── marketplace.json    # este repositório também é o marketplace
├── skills/
│   └── interview-me/       # skill de entrevista (adaptada, MIT de Sorbh)
│       ├── SKILL.md
│       ├── STYLE_PRESETS.md
│       ├── VERIFY.md
│       └── LICENSE
├── LICENSE
├── README.md           # inglês
└── README.pt-BR.md     # português
```

## Créditos e referências

- **[Sorbh/interview-me](https://github.com/Sorbh/interview-me)** (MIT, © 2026 Saurabh Kumar) — a skill de entrevista foi **copiada** daqui e adaptada: responde no idioma de quem usa e salva as specs em `specs/`. O aviso de licença original está em [`skills/interview-me/LICENSE`](skills/interview-me/LICENSE).
- **[hoangsonww/Claude-Code-Agent-Monitor](https://github.com/hoangsonww/Claude-Code-Agent-Monitor)** (MIT) — **inspiração** para o painel: captura da atividade dos agentes por hooks. Nenhum código copiado.
- **[Yeachan-Heo/oh-my-claudecode](https://github.com/Yeachan-Heo/oh-my-claudecode)** (MIT) — **inspiração** para a orquestração: a regra de qual modelo pega cada tarefa. Nenhum código copiado.
- **[ruvnet/ruflo](https://github.com/ruvnet/ruflo)** (MIT) — **inspiração** para enxames de agentes; possível integração opcional no futuro. Nenhum código copiado.

## Licença

[MIT](LICENSE) © 2026 OGuedes. A pasta `skills/interview-me/` contém trabalho derivado de interview-me, também MIT.
