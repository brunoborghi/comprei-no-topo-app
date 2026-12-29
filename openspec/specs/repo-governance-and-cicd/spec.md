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

#### Scenario: Deploy de código já verificado no Pull Request
- **GIVEN** um merge em `main` com conteúdo idêntico ao do Pull Request, cuja última CI terminou com sucesso
- **WHEN** a esteira de deploy é executada
- **THEN** a verificação não é repetida e o deploy prossegue

#### Scenario: Deploy sem verificação comprovada
- **GIVEN** um commit com conteúdo diferente do Pull Request, sem CI aprovada ou cuja consulta falhou
- **WHEN** a esteira de deploy é executada
- **THEN** a verificação completa é executada e o deploy só prossegue se ela for aprovada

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

### Requirement: Reconciliação integrada, custo e liberação
A liberação SHALL exigir evidência de reconciliação, isolamento, custo e reversão por domínio e manter explícitos os impedimentos externos.

#### Scenario: A versão candidata diverge do oráculo, vaza dado privado ou requer despesa nova
- **WHEN** a versão candidata diverge do oráculo, vaza dado privado ou requer despesa nova
- **THEN** o domínio afetado não é liberado e há versão anterior ou modo seguro para recuperação

#### Scenario: Uma dependência externa ou validação fiscal não está disponível
- **WHEN** uma dependência externa ou validação fiscal não está disponível
- **THEN** o relatório distingue impedido, executado e aprovado por plataforma e produto, sem fechar o item por suposição

#### Scenario: Retorno ao contrato anterior
- **WHEN** uma geração de projeção falha após registrar uma tentativa confirmada
- **THEN** a reversão preserva a operação, mantém o acesso ao recibo e impede confirmação duplicada

### Requirement: Rastreabilidade da homologação integrada por versão
A homologação SHALL preservar os identificadores dos checklists da etapa 2, das fases de UX e dos riscos registrados após os ensaios, com decisão separada por domínio e plataforma.

#### Scenario: Uma evidência cobre múltiplas tarefas
- **WHEN** um ensaio satisfaz mais de uma pendência
- **THEN** o relatório referencia todas as origens atendidas e conserva abertas as verificações restantes

#### Scenario: Ausência de dependência externa
- **WHEN** faltam ambiente autenticado, dispositivo, fonte, documento ou revisão independente
- **THEN** o escopo permanece impedido com motivo e condição de retomada, sem herdar aprovação de outro ambiente

### Requirement: Medição comparável e proteção contra promoção insegura
A candidata SHALL ter integridade, custo, desempenho e reversão avaliados com as mesmas massas e critérios predefinidos.

#### Scenario: Comparação de recuperação e consumo
- **WHEN** uma nova implementação é comparada com a recuperação segmentada da 23
- **THEN** a evidência separa tempo por fase, indisponibilidade, alocações, pico de memória e operações de armazenamento, discriminando medição e estimativa

#### Scenario: Divergência ou falha de reversão
- **WHEN** existe divergência fora da tolerância, exposição privada, nova despesa sem aprovação ou recuperação não demonstrada
- **THEN** a promoção fica bloqueada e o modo seguro mantém os recibos e as transferências admitidas

### Requirement: Independência dos aceites financeiro, fiscal e visual
Cada frente SHALL comprovar suas próprias condições antes da publicação.

#### Scenario: Rentabilidade e apuração fiscal com dados incompletos
- **WHEN** a cobertura por ativo e competência é parcial ou faltam documentos fiscais
- **THEN** a ausência permanece explícita, as estimativas gerenciais ficam fora do IRPF e o resultado técnico não encerra o aceite financeiro ou fiscal

#### Scenario: Evidência de widget ou navegador
- **WHEN** só existem testes locais ou em navegador
- **THEN** a homologação autenticada e a de aparelho nativo permanecem separadas, com perfis, temas e variantes ainda não exercitados identificados
