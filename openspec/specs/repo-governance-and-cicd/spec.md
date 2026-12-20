# repo-governance-and-cicd Specification

## Purpose

Define a segregação operacional entre os repositórios `comprei-no-topo-api`, `comprei-no-topo-app` e `comprei-no-topo-web`, bem como o comportamento das esteiras automatizadas de CI/CD para Cloud Run, Render Static Site e distribuição de APK Android.

## Requirements

### Requirement: Segregação de responsabilidades entre repositórios
O ecossistema Comprei no Topo MUST manter o backend `.NET 10` exclusivamente na raiz do repositório `comprei-no-topo-api`, remover `backend-dotnet/` do repositório `comprei-no-topo-web` e preservar `comprei-no-topo-app` como cliente Flutter multiplataforma independente.

#### Scenario: Repositório API isolado e compilável
- **GIVEN** o conteúdo migrado de `backend-dotnet/` na raiz de `comprei-no-topo-api`
- **WHEN** o build `.NET 10` é executado na raiz de `comprei-no-topo-api`
- **THEN** o projeto compila e publica sem depender de arquivos de `comprei-no-topo-web`

#### Scenario: Protótipo Web sem backend .NET duplicado
- **GIVEN** o repositório `comprei-no-topo-web` após a limpeza
- **WHEN** sua árvore de diretórios é inspecionada
- **THEN** o diretório `backend-dotnet/` não existe e o protótipo conceitual permanece funcional de forma independente

### Requirement: Deploy automático da API .NET 10 no Google Cloud Run via WIF
A esteira de CI/CD de `comprei-no-topo-api` MUST autenticar no projeto GCP `comprei-no-topo-api` exclusivamente via Workload Identity Federation (sem chaves JSON estáticas), validar o build `.NET 10` e implantar o serviço no Cloud Run (`us-west2`) preservando segredos no Secret Manager e o contrato de `openspec/contracts/openapi.yaml`.

#### Scenario: Deploy disparado por push na branch main
- **GIVEN** um commit integrado na branch `main` de `comprei-no-topo-api` com credenciais WIF configuradas
- **WHEN** o workflow de deploy é executado
- **THEN** o build `.NET 10` é validado, o deploy no Cloud Run `us-west2` conclui com sucesso e `GET /api/health` responde `200 OK`

#### Scenario: Bloqueio de deploy em falha de build
- **GIVEN** um commit em `comprei-no-topo-api` com erro de compilação ou teste
- **WHEN** o workflow de CI/CD é executado
- **THEN** a etapa de build falha e o deploy no Cloud Run não é iniciado

#### Scenario: Política CORS e segredos preservados no Cloud Run
- **GIVEN** a aplicação Flutter Web hospedada no Render e os segredos gerenciados no Secret Manager
- **WHEN** o deploy do serviço Cloud Run é concluído
- **THEN** `CORS_ALLOWED_ORIGINS` autoriza a origem HTTPS do Render sem wildcard `*`, `FIREBASE_PROJECT_ID` permanece `manifest-camera-vlhpf` e nenhum segredo é gravado em código ou logs

### Requirement: Deploy automático da aplicação Flutter Web no Render Static Site
A esteira Web de `comprei-no-topo-app` MUST validar o código Flutter (`analyze` e `test`), compilar o bundle release com `API_BASE_URL` apontando para o Cloud Run e publicar o artefato estático na branch dedicada `deploy/web` para publicação contínua em um Render Static Site com fallback SPA.

#### Scenario: Publicação Web em push na branch main
- **GIVEN** um commit na branch `main` de `comprei-no-topo-app` com `API_BASE_URL` configurado
- **WHEN** o workflow Web é executado e `flutter analyze` e `flutter test` passam
- **THEN** o bundle `build/web` é publicado na branch `deploy/web` e o Render Static Site atualiza a aplicação sem cold start

#### Scenario: Bloqueio de publicação Web em falha de qualidade
- **GIVEN** um commit em `comprei-no-topo-app` com erro no `flutter analyze` ou falha no `flutter test`
- **WHEN** o workflow Web é executado
- **THEN** a branch `deploy/web` não é atualizada

#### Scenario: Roteamento SPA em rotas profundas no Render
- **GIVEN** a aplicação Flutter Web publicada no Render Static Site com regra de rewrite `/* -> /index.html`
- **WHEN** o usuário recarrega ou acessa diretamente uma rota interna do `GoRouter`
- **THEN** o servidor retorna `index.html` com status `200 OK` e a aplicação carrega sem erro `404` nos breakpoints Mobile (`<768px`), Tablet (`768px–1199px`) e Desktop (`>=1200px`)

### Requirement: Esteira separada para geração e assinatura de APK Android
A esteira Android de `comprei-no-topo-app` MUST operar de forma independente da esteira Web, sendo disparada por tags de versão `v*` ou execução manual, assinando o APK release com keystore estável via segredos de CI (com fallback seguro para debug local) e disponibilizando o arquivo `.apk` para download direto.

#### Scenario: Geração de APK via tag de versão
- **GIVEN** uma tag semântica `v*` enviada para `comprei-no-topo-app` e a keystore configurada nos Secrets do repositório
- **WHEN** o workflow Android é executado
- **THEN** o APK release assinado é compilado com `--dart-define=API_BASE_URL`, anexado à GitHub Release correspondente à tag e também salvo como Actions Artifact

#### Scenario: Execução manual da esteira Android
- **GIVEN** um disparo manual (`workflow_dispatch`) do workflow Android
- **WHEN** o usuário escolhe apenas gerar o artefato ou atualizar uma release
- **THEN** o APK release é compilado e disponibilizado conforme a opção selecionada sem disparar o deploy Web no Render

#### Scenario: Proteção de credenciais de assinatura Android
- **GIVEN** o repositório `comprei-no-topo-app` em ambiente local e de CI
- **WHEN** o desenvolvedor trabalha localmente sem `key.properties` ou o repositório é versionado no Git
- **THEN** arquivos `*.jks`, `*.keystore` e `key.properties` são ignorados pelo `.gitignore` e o build local continua funcionando com fallback seguro para assinatura debug
