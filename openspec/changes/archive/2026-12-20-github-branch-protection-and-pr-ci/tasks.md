# Tasks

## 1. Workflows de CI para Pull Request (`ci-pr.yml`)

- [x] 1.1 Criar `.github/workflows/ci-pr.yml` em `comprei-no-topo-api` (gatilho `pull_request` em `main`, `permissions: contents: read`, job `CI (.NET 10 Build & Test)` executando `dotnet restore`, `dotnet build -c Release --no-restore` e `dotnet test` condicional) e validar sintaxe YAML
- [x] 1.2 Criar `.github/workflows/ci-pr.yml` em `comprei-no-topo-app` (gatilho `pull_request` em `main`, `permissions: contents: read`, job `CI (Flutter Analyze & Test)` executando `flutter pub get`, `flutter analyze` e `flutter test`) e validar sintaxe YAML
- [x] 1.3 Criar `.github/workflows/ci-pr.yml` em `comprei-no-topo-web` (gatilho `pull_request` em `main`, `permissions: contents: read`, job `CI (Web TypeCheck)` executando `npm ci` e `npm run lint`) e validar sintaxe YAML

## 2. Template de Pull Request e Documentação de Governança

- [x] 2.1 Criar `.github/pull_request_template.md` em `comprei-no-topo-api` e `comprei-no-topo-app` com checklist de resumo, impacto em contratos/OpenSpec e verificação local; confirmar presença dos arquivos
- [x] 2.2 Documentar em `comprei-no-topo-app/README.md` a convenção de branches (`feat/*`, `fix/*`, `refactor/*`, `chore/*`), o fluxo de PR e os comandos PowerShell (`gh api`) + passo a passo via UI para ativar o Ruleset `protect-main` nos 3 repositórios

## 3. Verificação Integrada

- [x] 3.1 Validar sintaxe YAML de todos os workflows em `comprei-no-topo-api`, `comprei-no-topo-app` e `comprei-no-topo-web`, executar `flutter analyze --no-pub` e `flutter test --no-pub` em `comprei-no-topo-app` e conferir `git status` coerente nos três repositórios

## Workflow follow-up

- Enviar os workflows `ci-pr.yml` para `main` nos 3 repositórios e aplicar o Ruleset `protect-main` via `gh api` (ou Settings → Rules → Rulesets no GitHub).
- Arquivar a change (`openspec-archive-change github-branch-protection-and-pr-ci`) após confirmar a proteção ativa.
