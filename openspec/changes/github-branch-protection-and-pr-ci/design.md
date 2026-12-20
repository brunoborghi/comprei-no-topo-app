# Design

## Context

Veja `proposal.md` para a motivação. Hoje os workflows de CD (`deploy-cloudrun.yml` e `deploy-web-render.yml`) rodam diretamente em `push` na `main`, mas não existem workflows de `pull_request` nem Rulesets protegendo `main`. Isso impede exigir status checks antes do merge e permite pushes diretos em produção.

## Goals / Non-Goals

**Goals:**
- Separar claramente **CI de Pull Request** (`ci-pr.yml`, sem credenciais de deploy) de **CD de produção** (`deploy-*.yml`, apenas em `push: main`).
- Proteger `main` nos três repositórios com **GitHub Rulesets** compatíveis com fluxo de desenvolvedor solo (PR obrigatório + CI verde + sem force-push/delete + `0` aprovações externas obrigatórias).
- Padronizar a experiência de contribuição com `.github/pull_request_template.md` e documentação/script PowerShell reproduzível para aplicar e auditar os Rulesets.

**Non-Goals:**
- Criar ambiente de staging / preview deployments por PR nesta onda.
- Exigir aprovação de terceiros ou assinatura GPG obrigatória de commits.
- Alterar código de aplicação Flutter, `.NET 10` ou protótipo Web (apenas arquivos `.github/` e documentação operacional).

## Decisions

### 1. Workflows dedicados `ci-pr.yml` com nomes de status check estáveis
- **Decisão**: Criar `.github/workflows/ci-pr.yml` em cada um dos 3 repositórios, com `concurrency` cancelando runs antigos do mesmo PR (`cancel-in-progress: true`) e `permissions: contents: read` (princípio do menor privilégio — zero acesso a WIF, Secret Manager ou branch `deploy/web`):
  - `comprei-no-topo-api`: job name **`CI (.NET 10 Build & Test)`** (`dotnet restore` → `dotnet build -c Release --no-restore` → `dotnet test` condicional).
  - `comprei-no-topo-app`: job name **`CI (Flutter Analyze & Test)`** (`flutter pub get` → `flutter analyze` → `flutter test`).
  - `comprei-no-topo-web`: job name **`CI (Web TypeCheck)`** (`npm ci` → `npm run lint`).
- **Alternativa considerada**: Reusar `deploy-cloudrun.yml` e `deploy-web-render.yml` adicionando gatilho `pull_request` com `if: github.event_name == 'push'` nos steps de deploy. Rejeitada porque mistura permissões (`id-token: write` / `contents: write`) em código de PR e polui o nome do status check com "Deploy".

### 2. GitHub Rulesets em vez de Branch Protection clássico
- **Decisão**: Usar **GitHub Rulesets** (`protect-main`) mirando `~DEFAULT_BRANCH` (`main`) com:
  - `deletion`: bloqueada.
  - `non_fast_forward`: bloqueado (sem force-push).
  - `pull_request`: `required_approving_review_count: 0`, `dismiss_stale_reviews_on_push: false`, `require_code_owner_review: false`, `required_review_thread_resolution: false`.
  - `required_status_checks`: `strict_required_status_checks_policy: true` exigindo o respectivo job name (`CI (.NET 10 Build & Test)`, `CI (Flutter Analyze & Test)` ou `CI (Web TypeCheck)`).
  - `enforcement: active`.
- **Alternativa considerada**: Branch Protection Rules legado. Rulesets são o padrão moderno do GitHub, têm API REST limpa (`POST /repos/{owner}/{repo}/rulesets`) e permitem exportar/auditar JSON facilmente.

### 3. Bootstrap dos Rulesets via `gh api` (PowerShell) ou UI
- **Decisão**: Documentar e disponibilizar o payload/comandos PowerShell para aplicar os Rulesets via GitHub CLI (`gh api`) — com alternativa passo a passo na UI do GitHub caso `gh` não esteja autenticado ou o repositório seja privado no plano GitHub Free (onde Rulesets em repositórios privados podem exigir GitHub Pro; se for o caso, o fallback é manter `ci-pr.yml` ativo + convenção de PR ou tornar o repo elegível).
- **Impacto cross-platform (Web/Mobile/Tablet)**: `ci-pr.yml` em `comprei-no-topo-app` executa toda a suíte `flutter test` (incluindo testes responsivos dos 3 breakpoints `<768px`, `768px–1199px`, `>=1200px` e temas Obsidian Dark / Editorial Light) antes de qualquer merge em `main`.

## Risks / Trade-offs

- **[Plano GitHub Free em repositórios privados não libera Branch Rulesets]** → Verificar o plano/visibilidade durante a aplicação; se a API retornar `403 Upgrade to GitHub Pro`, manter os workflows `ci-pr.yml` ativos como gate visual obrigatório no PR e registrar a limitação sem bloquear o fluxo.
- **[Status check nunca roda se o workflow `ci-pr.yml` ainda não existir na `main`]** → Primeiro fazer merge/push do `ci-pr.yml` na `main`, abrir um PR de teste para o GitHub registrar o nome do check e só então ativar o Ruleset exigindo aquele check.
- **[Commit direto na `main` por engano durante automações]** → Com o Ruleset ativo, o próprio GitHub rejeita pushes diretos, obrigando abertura de branch (`feat/*`, `fix/*`, `refactor/*`, `chore/*`) + PR.

## Migration Plan

1. Adicionar `.github/workflows/ci-pr.yml` e `.github/pull_request_template.md` nos repositórios (`api`, `app` e `web`).
2. Validar a sintaxe YAML dos 3 novos workflows e rodar `flutter analyze` + `flutter test` em `comprei-no-topo-app`.
3. Enviar os workflows para `main` (último push direto antes de ativar a trava).
4. Aplicar o Ruleset `protect-main` nos 3 repositórios (via `gh api` ou UI do GitHub) e validar com um PR de teste.
5. **Rollback**: desativar (`enforcement: disabled`) ou remover o Ruleset nas configurações do repositório no GitHub.
