# ios-workflow-claude

[English](README.md) · **Português brasileiro**

Slash-commands, skills e workflows reutilizáveis do Claude Code, extraídos de projetos iOS / backend reais. Empacotados como três plugins instaláveis - registre o marketplace e instale via `/plugin install` o que precisar.

![demo](docs/assets/demo.gif)

Sem configuração por projeto: os comandos resolvem valores específicos do projeto (scheme do app, chave do Jira, arquivos de feature-flag, ...) em tempo de execução, detectando-os, inferindo do git, ou perguntando.

> O GIF acima é reproduzível - veja [`docs/assets/demo.tape`](docs/assets/demo.tape). Instale o [VHS](https://github.com/charmbracelet/vhs) (`brew install vhs`) e rode `vhs docs/assets/demo.tape`.

---

## Por que isso existe

Existem bons kits de Claude Code para iOS, e bons kits para automação de workflow. Não existe nenhum que faça as duas coisas.

| Kit | O que cobre | O que não cobre |
|---|---|---|
| [keskinonur/claude-code-ios-dev-guide](https://github.com/keskinonur/claude-code-ios-dev-guide) (705⭐) | Agent de arquitetura iOS, specialist SwiftUI, reviewer Swift | Jira, PRs via `gh`, stacked PRs, Apollo→native, cleanup de feature-flag, playbook de perf, fixer SwiftLint |
| [schovi/claude-schovi](https://github.com/schovi/claude-schovi) (MIT) | Auto-detect de Jira, `/review`, `/publish` | Qualquer coisa de iOS |
| [kylehughes/apple-platform-build-tools](https://github.com/kylehughes/apple-platform-build-tools-claude-code-plugin) (57⭐) | Wrapper de `xcodebuild` / simctl / devicectl, subagent builder | Automação de workflow |
| **`ios-workflow-claude`** (este repo) | **A interseção.** Pipeline de migração Swift 6, remoção do Apollo SDK→native, stacked PRs ≤600 linhas, abertura de PR via Jira, orchestrator de build Xcode, playbook de perf com pattern matching concreto, fixer SwiftLint | - |

Duas coisas aqui que não achei em nenhum outro lugar público:

- Um **pipeline completo de migração Swift 6** (`/swift6-check` → `/swift6-fix` uma categoria por vez → `/swift6-status`). A maioria dos kits te dá um reviewer Swift que sinaliza issues; este aqui roda o loop até acabar.
- Um **padrão generalizável de remoção de SDK** (`/apollo-*`). Cinco comandos construídos pra remover Apollo iOS, mas o padrão - investigar um repo → migrar para uma substituição baseada em protocolo com testes obrigatórios → self-review → stacked PRs - mapeia pra qualquer troca de SDK: Realm → SwiftData, Combine → async/await, networking custom → URLSession.

**Zero configuração por projeto** também é raro - em vez de um sistema de templates que você faz fork e edita na mão, cada comando resolve valores específicos do projeto (scheme, chave do Jira, arquivos de flag) em tempo de execução, detectando-os, inferindo do git ou do nome da branch, ou perguntando.

**Não é pra você se:** você não trabalha com iOS, não usa Jira, ou seu time não despacha código via PRs do GitHub revisados via `gh`. O plugin `xcode-build-suite` é a parte mais agnóstica de stack - instala só ele se otimização de build do Xcode é tudo que você quer.

---

## O que tem aqui

### `commands/` - slash commands

| Comando | O que faz | Aciona em |
|---|---|---|
| `swift6-check` / `swift6-fix` / `swift6-status` | Migração de concorrência Swift 6: scan → fix uma categoria por vez → tracking de progresso. | Codebases Swift indo de 5 → 6 |
| `apollo-check` / `apollo-migrate` / `apollo-review` / `apollo-status` / `apollo-tasks` | Pipeline de remoção do Apollo iOS SDK: investigar um repo → migrar pra `GraphQLClientProtocol` nativo com testes obrigatórios → self-review → PR. O padrão generaliza pra **qualquer remoção de SDK** (Realm → SwiftData, Combine → async/await, etc.). | Projetos iOS no Apollo |
| `feature-flag-check` / `feature-flag-remove` / `feature-flag-completed` / `feature-flag-status` | Cleanup de feature-flag: tracear a cadeia de dependências → remover código morto → testes → post no Slack/Notion. | Qualquer codebase com flags |
| `code-review` | Aplica padrões de DRY / SOLID / naming / formatação nos arquivos modificados. | Depois da implementação, antes do PR |
| `stacked-prs` | Divide uma branch em commits semânticos e PRs upstream stacked de ≤600 linhas cada. | Branches grandes com múltiplas preocupações |
| `verified-pr` | Gate: full build local + testes passando **antes** de abrir um PR. Use quando o CI não roda testes em PRs. | Projetos iOS |
| `create-pr-from-staged-changes` | Abre um PR direto a partir das mudanças staged (pula os gates de build/test). | PRs rápidos |
| `request-review` | Re-request review em um PR existente. | PRs existentes |
| `update-jira` | Atualiza uma task do Jira com link/status do PR. | Workflows orientados a Jira |
| `perf-investigate` | Playbook de investigação de performance / leak (Time Profiler + memgraph). | "App tá lento", "suspeita de leak" |
| `bump` | Bump da versão do app / build number em todos os targets do Xcode. | Pré-release iOS |
| `open-pr` | PR opener opinionated: detecta ticket do Jira a partir da branch, anexa screenshots de evidência, transiciona o status no Jira. | Workflows orientados a Jira |
| `review-pr` | Code review amigável em uma branch ou número de PR - posta comentários inline via `gh`. | Revisando PR de colegas |

### `skills/` - skills invocadas pelo modelo

| Skill | O que faz |
|---|---|
| `create-tasks` | Transforma notas de reunião / specs / descrições de feature em tasks do Jira com sequenciamento, dependências e critérios de aceitação. |
| `xcode-build-orchestrator` + `xcode-build-benchmark` + `xcode-compilation-analyzer` + `xcode-project-analyzer` + `xcode-build-fixer` | Otimização ponta-a-ponta de tempo de build do Xcode: benchmark → analyze (compile / project / SPM) → recommend → apply com aprovação → re-benchmark. |
| `spm-build-analysis` | Auditoria de dependências SwiftPM, plugins, variantes de módulo, overhead de CI. |
| `content` | Vira trabalho técnico recente (bug fix / release / case study) em rascunhos de LinkedIn / Twitter / Instagram. Salva em `/content/drafts/`. Atua tanto reativamente (`/content linkedin <tópico>`) quanto proativamente (sugere ao final de sessões content-worthy). |
| `knowledge` | Busca federada + lifecycle para docs `.md` em `~/Desktop/knowledge/`, no repo atual, e no diretório de memory do Claude. Subcomandos: `stale`, `drafts`, `related`, `suggest`, `new`, `index`. |
| `local-fast` / `local-smart` | Delega tarefas de baixo risco / reasoning pesado a um LLM local via ollama. **Requer:** `bin/qwen-task.sh` + `bin/dots-task.sh` colocados em `.claude/bin/` do projeto, mais ollama com os modelos referenciados puxados. Veja [`bin/`](bin/) para os scripts wrapper. |

### `agents/` - subagents especializados

Solta em `.claude/agents/` (ou `~/.claude/agents/`) e eles ficam disponíveis via a tool Agent.

| Agent | Use pra |
|---|---|
| `ios-code-reviewer` | Code review de Swift / iOS - proativamente depois de features, refactors, ou antes de PRs. Retorna findings priorizados com rationale. |
| `ios-test-writer` | Geração de suite de XCTest com mocking apropriado. Aciona em "write tests", "add coverage", ou após novas features. |
| `swiftlint-fixer` | Checa + corrige violações do SwiftLint contra o `.swiftlint.yml` do projeto. |

### Plugins de terceiros (recomendados - instalar via marketplace)

Esses são entregues como plugins do Claude Code. Não copie eles aqui - instale via marketplace pra receber atualizações upstream. Veja [`docs/PLUGINS.md`](docs/PLUGINS.md) para os passos de instalação em um comando.

- `ios-swift-skills` (Patrick Serrano, MIT) - SwiftUI performance audit, profiling de app nativo via `xctrace`, expert em Swift concurrency, refactor de SwiftUI view, padrões SwiftUI, Liquid Glass (iOS 26+), agent debugger iOS, changelog de release na App Store, empacotamento SPM macOS
- `memorydetective` (Apache 2.0) - Playbooks disciplinados de investigação de perf + leak iOS via MCP
- `codex` (OpenAI, Apache 2.0) - Delega tasks travadas / second-opinion ao Codex CLI (`/codex:setup`, `/codex:rescue`)
- `code-review` (oficial) - Comando genérico de code review
- `security-guidance` (oficial) - `/security-review` pra mudanças pendentes
- `pr-review-toolkit` (oficial) - `/review` de PR + subagents (simplifier, comment-analyzer, type-design)

### Built into Claude Code (sem instalação)

Disponível out of the box - só invocar. Veja [`docs/BUILTINS.md`](docs/BUILTINS.md) pra descrições curtas.

- `/init` - inicializa o `CLAUDE.md` a partir do codebase atual
- `/loop` - roda um prompt / slash command em intervalos ou auto-pacing
- `/schedule` - agents remotos agendados estilo cron
- `claude-api` - build/debug de apps com o SDK Anthropic (caching, migração de modelo)
- Skills: `update-config` (hooks/permissões/env), `keybindings-help`, `fewer-permission-prompts`, `simplify`, `init`

---

## Quickstart

```text
# Dentro do Claude Code, uma vez: registre este repo como marketplace
/plugin marketplace add carloshpdoc/ios-workflow-claude

# Depois instale os plugins que quiser
/plugin install xcode-build-suite@carloshpdoc-plugins   # otimizador de tempo de build do Xcode
/plugin install ios-workflow@carloshpdoc-plugins        # comandos iOS + agents
/plugin install claude-utilities@carloshpdoc-plugins    # content, knowledge, create-tasks
```

Os novos slash commands aparecem no tab-completion do Claude Code imediatamente. Não há **etapa de configuração** - valores específicos do projeto (scheme do app, chave do Jira, arquivos de feature-flag, ...) são detectados automaticamente a partir do projeto, inferidos do git/nome da branch, ou solicitados em tempo de execução.

## Instalação

### Instalar via o marketplace de plugins (recomendado)

Este repo é um marketplace de plugins do Claude Code (`.claude-plugin/marketplace.json`) que entrega três plugins independentes. Registre uma vez, depois instale só os plugins que precisar:

```text
/plugin marketplace add carloshpdoc/ios-workflow-claude
/plugin install xcode-build-suite@carloshpdoc-plugins
/plugin install ios-workflow@carloshpdoc-plugins
/plugin install claude-utilities@carloshpdoc-plugins
```

| Plugin | O que você recebe | Stack |
|---|---|---|
| `xcode-build-suite` | Benchmark de build → análise de compile/project/SPM → recomendar → aplicar → re-benchmark | Qualquer projeto Xcode |
| `ios-workflow` | Migração Swift 6, remoção Apollo→native, stacked PRs, abertura de PR via Jira, cleanup de feature-flag, playbook de perf, fixer SwiftLint, agents de code-review / test-writer iOS | iOS + Jira + GitHub PRs |
| `claude-utilities` | `content` (trabalho → rascunhos LinkedIn/Twitter), `knowledge` (busca federada de docs), `create-tasks` (notas → tickets Jira) | Cross-stack |

Rode `/plugin` pra ver os plugins instalados. Reinicie o Claude Code se os novos comandos não aparecerem no tab-completion.

### Sem configuração por projeto

Versões anteriores copiavam arquivos em cada projeto e substituíam tokens `{{PLACEHOLDER}}` via um script `bootstrap.sh`. Essa etapa **acabou** - plugins não podem fazer templating no momento da instalação, e não precisam. Os comandos agora resolvem valores específicos do projeto em tempo de execução:

| Valor | Como é resolvido |
|---|---|
| Scheme do app / target de teste | `xcodebuild -list -json`; se ambíguo, pergunta |
| Chave do projeto Jira | inferida do nome da branch (`feature/KEY-123-...`); caso contrário, pergunta |
| Repo / owner do GitHub | `gh repo view` / `git remote get-url origin` |
| Host / board / cloud / assignee do Jira | descoberto via Atlassian MCP, ou pergunta |
| Enum de feature-flag / arquivos, tokens de fonte | encontrado buscando no codebase; caso contrário, pergunta |

Nada pra editar, nada pra re-executar quando os valores mudam.

### Fork local (desenvolvimento)

Para hackear nos plugins, clone o repo e adicione-o como marketplace local:

```text
/plugin marketplace add /path/to/ios-workflow-claude
```

As skills `local-fast` / `local-smart` e os scripts wrapper em `bin/` **não** fazem parte de nenhum plugin (dependem de um runtime local de LLM pessoal). Copie-os para `~/.claude/` manualmente se quiser - veja a seção local-fast / local-smart abaixo.

---

## Layout

```
ios-workflow-claude/
├── .claude-plugin/
│   └── marketplace.json     # manifesto do marketplace (3 plugins em ./plugins)
├── plugins/
│   ├── xcode-build-suite/
│   │   ├── .claude-plugin/plugin.json
│   │   └── skills/          # 6 Xcode build-optimization skills
│   ├── ios-workflow/
│   │   ├── .claude-plugin/plugin.json
│   │   ├── commands/        # slash commands (.md per command)
│   │   └── agents/          # specialized subagents (Agent tool)
│   └── claude-utilities/
│       ├── .claude-plugin/plugin.json
│       └── skills/          # content, knowledge, create-tasks
├── skills/                  # NOT plugins: local-fast / local-smart (personal runtime)
├── bin/                     # helper scripts for local-fast / local-smart
├── docs/
│   ├── PLUGINS.md           # third-party plugin install steps
│   └── BUILTINS.md          # Claude Code built-in commands cheat sheet
└── README.md
```

## Setup para local-fast / local-smart (opcional)

Essas duas skills delegam pra LLMs locais via [ollama](https://ollama.com). Se você não usar, pula essa seção.

```bash
# 1. Instala ollama e puxa os modelos referenciados pelos wrappers
brew install ollama
ollama pull qwen3.5:35b-a3b-coding-nvfp4   # usado pelo local-fast
ollama pull dots.llm1                       # usado pelo local-smart

# 2. Solta os scripts wrapper em .claude/bin/ do seu projeto
mkdir -p .claude/bin
cp ~/Development/ios-workflow-claude/bin/*.sh .claude/bin/
chmod +x .claude/bin/*.sh
```

Se preferir modelos locais diferentes, edita os scripts em `bin/` - são wrappers de 3 linhas em volta de `ollama run <modelo>`.

## Licença

Os comandos, skills e agents em `plugins/` são liberados sob Apache 2.0 - veja [LICENSE](LICENSE).

Plugins de terceiros documentados em `docs/PLUGINS.md` mantêm suas próprias licenças (MIT para `ios-swift-skills`, Apache 2.0 para `codex` e `memorydetective`, licença Anthropic para o set oficial `claude-plugins-official`).
