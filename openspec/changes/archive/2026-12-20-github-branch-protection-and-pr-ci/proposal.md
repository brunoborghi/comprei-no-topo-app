# Proposal

## Why

Atualmente a branch `main` dos três repositórios (`comprei-no-topo-api`, `comprei-no-topo-app` e `comprei-no-topo-web`) está sem proteção de branch e sem esteira de validação prévia em Pull Requests. Como todo `push` em `main` já dispara deploys automáticos de produção (Cloud Run e Render), qualquer commit direto sem validação prévia cria risco imediato de regressão antes das refatorações estruturais das próximas ondas (Clean Architecture `.NET 10`, Persistência da Carteira e Clean Architecture Flutter).

## What Changes

- **CI de Pull Request dedicado nos 3 repositórios**:
  - `comprei-no-topo-api`: adicionar `.github/workflows/ci-pr.yml` disparado em `pull_request` para `main` (`dotnet restore`, `dotnet build -c Release`, `dotnet test` quando houver projetos de teste) com job nomeado de forma estável para status check obrigatório.
  - `comprei-no-topo-app`: adicionar `.github/workflows/ci-pr.yml` disparado em `pull_request` para `main` (`flutter pub get`, `flutter analyze`, `flutter test`) com job nomeado de forma estável para status check obrigatório.
  - `comprei-no-topo-web`: adicionar `.github/workflows/ci-pr.yml` disparado em `pull_request` para `main` (`npm ci` + `npm run lint` / `tsc --noEmit`).
- **Proteção da branch `main` via GitHub Rulesets (perfil dev solo)**:
  - Bloquear `force-push` e exclusão da branch `main`.
  - Exigir Pull Request antes de integrar na `main` (com `0` aprovações externas obrigatórias para não travar fluxo solo) e exigir status check de CI verde + branch atualizada antes do merge.
- **Governança de branches e PRs**:
  - Padronizar nomenclatura de branches (`feat/*`, `fix/*`, `refactor/*`, `chore/*`), template de Pull Request (`.github/pull_request_template.md`) e script PowerShell reproduzível para aplicar/auditar os Rulesets via GitHub CLI (`gh api`).

## Capabilities

### New Capabilities
<!-- Nenhuma nova capability; esta mudança expande a governança existente de repositórios e CI/CD. -->

### Modified Capabilities
- `repo-governance-and-cicd`: Adiciona requisitos normativos para validação obrigatória em Pull Requests (`ci-pr.yml`) e proteção da branch `main` via GitHub Rulesets nos três repositórios.

## Impact

- **Repositório `comprei-no-topo-api`**: adição de `.github/workflows/ci-pr.yml` e `.github/pull_request_template.md`.
- **Repositório `comprei-no-topo-app`**: adição de `.github/workflows/ci-pr.yml`, `.github/pull_request_template.md` e documentação/script de Rulesets em `README.md`.
- **Repositório `comprei-no-topo-web`**: adição de `.github/workflows/ci-pr.yml`.
- **GitHub (configuração de repositório)**: criação de Ruleset `protect-main` na branch `main` dos 3 repositórios (`brunoborghi/comprei-no-topo-api`, `brunoborghi/comprei-no-topo-app`, `brunoborghi/comprei-no-topo-web`).
