# Spec Delta

## ADDED Requirements

### Requirement: Validação automática de CI em Pull Requests para main
Cada repositório do ecossistema (`comprei-no-topo-api`, `comprei-no-topo-app` e `comprei-no-topo-web`) MUST executar um workflow dedicado de CI em eventos `pull_request` direcionados à branch `main`, sem disparar deploys de produção durante a validação do PR.

#### Scenario: Pull Request válido na API .NET 10
- **GIVEN** um Pull Request aberto contra `main` em `comprei-no-topo-api`
- **WHEN** o workflow `ci-pr.yml` é executado
- **THEN** `dotnet restore`, `dotnet build -c Release` e `dotnet test` (quando houver projetos de teste) são executados e reportam status check verde sem acionar deploy no Cloud Run

#### Scenario: Pull Request válido no APP Flutter
- **GIVEN** um Pull Request aberto contra `main` em `comprei-no-topo-app`
- **WHEN** o workflow `ci-pr.yml` é executado
- **THEN** `flutter analyze` e `flutter test` são executados e reportam status check verde sem publicar na branch `deploy/web` nem gerar APK

#### Scenario: Pull Request válido no protótipo Web
- **GIVEN** um Pull Request aberto contra `main` em `comprei-no-topo-web`
- **WHEN** o workflow `ci-pr.yml` é executado
- **THEN** a verificação de tipos TypeScript (`npm run lint`) é executada e reporta status check verde

#### Scenario: Bloqueio de merge em falha de CI no Pull Request
- **GIVEN** um Pull Request com erro de compilação, análise estática ou teste falhando
- **WHEN** o workflow `ci-pr.yml` conclui com erro
- **THEN** o status check obrigatório falha e o GitHub bloqueia o merge na branch `main`

### Requirement: Proteção da branch main via GitHub Rulesets
A branch `main` dos repositórios `comprei-no-topo-api`, `comprei-no-topo-app` e `comprei-no-topo-web` MUST ser protegida por um GitHub Ruleset que bloqueia `force-push`, bloqueia exclusão da branch e exige integração via Pull Request com status check de CI aprovado.

#### Scenario: Tentativa de force-push ou exclusão da branch main
- **GIVEN** o Ruleset ativo na branch `main`
- **WHEN** ocorre uma tentativa de `git push --force` ou exclusão da branch `main`
- **THEN** o GitHub rejeita a operação preservando o histórico linear e íntegro da branch

#### Scenario: Merge de Pull Request em fluxo de desenvolvedor solo
- **GIVEN** um Pull Request aberto em uma branch de trabalho (`feat/*`, `fix/*`, `refactor/*` ou `chore/*`) contra `main` com o status check de CI verde
- **WHEN** o mantenedor realiza o merge do Pull Request
- **THEN** o merge é permitido sem exigir aprovação de um segundo revisor e dispara normalmente a esteira de CD de `main`
