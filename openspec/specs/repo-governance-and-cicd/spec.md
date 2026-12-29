# repo-governance-and-cicd Specification

## Purpose
Define as esteiras do `comprei-no-topo-app` (Render Static Site e APK Android), a proteção da branch `main` e as condições da homologação do app. As regras do repositório da API estão na especificação de mesmo nome em `comprei-no-topo-api`.

## Requirements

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

### Requirement: Validação automática de CI em Pull Requests para main
Os repositórios `comprei-no-topo-app` e `comprei-no-topo-web` MUST executar um workflow dedicado de CI em eventos `pull_request` direcionados à branch `main`, sem disparar deploys de produção durante a validação do PR.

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

#### Scenario: Deploy de código já verificado no Pull Request
- **GIVEN** um merge em `main` com conteúdo idêntico ao do Pull Request, cuja última CI terminou com sucesso
- **WHEN** a esteira de deploy é executada
- **THEN** a verificação não é repetida e o deploy prossegue

#### Scenario: Deploy sem verificação comprovada
- **GIVEN** um commit com conteúdo diferente do Pull Request, sem CI aprovada ou cuja consulta falhou
- **WHEN** a esteira de deploy é executada
- **THEN** a verificação completa é executada e o deploy só prossegue se ela for aprovada

### Requirement: Proteção da branch main via GitHub Rulesets
A branch `main` dos repositórios `comprei-no-topo-app` e `comprei-no-topo-web` MUST ser protegida por um GitHub Ruleset que bloqueia `force-push`, bloqueia exclusão da branch e exige integração via Pull Request com status check de CI aprovado.

#### Scenario: Tentativa de force-push ou exclusão da branch main
- **GIVEN** o Ruleset ativo na branch `main`
- **WHEN** ocorre uma tentativa de `git push --force` ou exclusão da branch `main`
- **THEN** o GitHub rejeita a operação preservando o histórico linear e íntegro da branch

#### Scenario: Merge de Pull Request em fluxo de desenvolvedor solo
- **GIVEN** um Pull Request aberto em uma branch de trabalho (`feat/*`, `fix/*`, `refactor/*` ou `chore/*`) contra `main` com o status check de CI verde
- **WHEN** o mantenedor realiza o merge do Pull Request
- **THEN** o merge é permitido sem exigir aprovação de um segundo revisor e dispara normalmente a esteira de CD de `main`

### Requirement: Evidência de qualidade das jornadas
A homologação SHALL distinguir aprovação, falha e cenário não executado por versão.

#### Scenario: Regressão crítica
- **WHEN** há gravação involuntária, sucesso falso ou exposição de dado mascarado
- **THEN** a expansão é interrompida e a correção é retestada com evidência anonimizada

#### Scenario: Medição autorizada
- **WHEN** a equipe compara dois ciclos semanais antes e depois por plataforma e versão
- **THEN** ativação, recuperação, abandono e mediana do tempo de registro têm denominadores documentados, sem valores, ticker, arquivo, identificadores pessoais ou texto livre

### Requirement: Contratos e mapa das leituras
O inventário e o verificador SHALL distinguir contrato publicado, caminho físico, alias e observação de runtime, com testes de compatibilidade reproduzíveis.

#### Scenario: Uma rota versionada existe e seu alias atende o cliente anterior
- **WHEN** uma rota versionada existe e seu alias atende o cliente anterior
- **THEN** ambas são testadas e a divergência conhecida tem responsável e plano de saída

#### Scenario: Uma coleção lógica aponta para caminho físico diferente ou um campo muda de unidade
- **WHEN** uma coleção lógica aponta para caminho físico diferente ou um campo muda de unidade
- **THEN** o verificador sinaliza a diferença sem criar coleção ou aceitar conversão implícita

#### Scenario: Compatibilidade das rotas de carteira
- **WHEN** a API inclui POST reconcile e PUT valuation mas a cópia do app os omite
- **THEN** o inventário registra ambos com caminho, autenticação, versão e cliente, sem criar caminhos duplicados

### Requirement: Rastreabilidade da homologação integrada por versão
A homologação SHALL preservar os identificadores dos checklists da etapa 2, das fases de UX e dos riscos registrados após os ensaios, com decisão separada por domínio e plataforma.

#### Scenario: Uma evidência cobre múltiplas tarefas
- **WHEN** um ensaio satisfaz mais de uma pendência
- **THEN** o relatório referencia todas as origens atendidas e conserva abertas as verificações restantes

#### Scenario: Ausência de dependência externa
- **WHEN** faltam ambiente autenticado, dispositivo, fonte, documento ou revisão independente
- **THEN** o escopo permanece impedido com motivo e condição de retomada, sem herdar aprovação de outro ambiente

### Requirement: Independência dos aceites financeiro, fiscal e visual
Cada frente SHALL comprovar suas próprias condições antes da publicação.

#### Scenario: Rentabilidade e apuração fiscal com dados incompletos
- **WHEN** a cobertura por ativo e competência é parcial ou faltam documentos fiscais
- **THEN** a ausência permanece explícita, as estimativas gerenciais ficam fora do IRPF e o resultado técnico não encerra o aceite financeiro ou fiscal

#### Scenario: Evidência de widget ou navegador
- **WHEN** só existem testes locais ou em navegador
- **THEN** a homologação autenticada e a de aparelho nativo permanecem separadas, com perfis, temas e variantes ainda não exercitados identificados
