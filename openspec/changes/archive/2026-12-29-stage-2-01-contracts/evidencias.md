# Evidências de contratos e consumo · 23/12/2026

Escopo de stage-2-01-contracts. Bases locais API 5407c46, app f13e7c0 e Web 99404cd, incluindo alterações locais preexistentes. Os hashes dos contratos revisados estão em [reference.json](../../../../tool/contracts/reference.json). Sem implantação, alteração de dados, execução da change seguinte ou contratação de serviços.

## Resultado e critérios

| Evidência | O que foi verificado |
|---|---|
| [65 combinações de método e rota](contratos.csv) | 41 operações publicadas, 24 aliases .NET adicionais, 24 rotas Express de API e descoberta. Node e alias são conjuntos diferentes. A coluna de versão registra info.version do documento que expõe a rota exata |
| [756 linhas de campos](campos.csv) | Propriedades de esquemas nomeados, subcampos e coleções, por origem. Tipo, obrigatório, nulo explícito, enum e unidade declarada. Célula vazia de unidade significa ausência de declaração. Referências e alternativas permanecem separadas. Os objetos inline das operações também entram nas assinaturas |
| [Medição](medição-base.md) e [amostras](benchmark.json) | 20 cenários, 600 observações, tempos e bytes locais. Chamadas observadas no repositório simulado e modelo de documentos retornados. Sem telemetria de produção |
| [Exceções](../../../../tool/contracts/exceptions.json) | Responsável por função e saída proposta, com revisão até 31/03/2027, prazo escolhido nesta implementação. O prazo não libera novos deltas. Cada mudança de assinatura exige nova revisão |

O [OpenAPI público](https://comprei-no-topo-api-dotnet10-213953763714.us-west2.run.app/openapi/v1.json) retornou 3.1.1, info.version 3.0.0. Comparação profunda de paths e components.schemas contra WebApplicationFactory local passou. SHA-256 do par em JSON com chaves ordenadas `2bcf929dcc0ab3a59acc574924b0d80f67d8cf164acdbdf3d9ab8009c4dcf0ce`. Não inclui host nem identidade de quem está executando. As políticas vêm do EndpointDataSource local. A coincidência dos dois objetos não prova configuração, autorização ou banco do deployment.

## Reprodução das diferenças e decisões

- O YAML Flutter passou de 37 a 40 caminhos. POST /api/v1/portfolio/reconcile e PUT /api/v1/portfolio/assets/{ticker}/valuation já eram chamados por portfolio_api_datasource.dart com AllowlistedInvestor. PUT /api/v1/admin/market/catalog/{ticker} exige AdminInvestor e não apresentou literal consumidor na busca estática. O teste remove as três entradas em memória, identifica as lacunas e restaura a cópia sem duplicar rotas. Antes de atribuir uso a um método, conferir o chamador, pois a busca de clientes associa literais pelo caminho.
- GET /api/market/calendar e GET /api/v1/market/calendar responderam 401 sem credenciais no host de teste. A verificação compara todas as políticas de alias. Macro, treasury, investor-flow, financials e dumps/status são aliases de intelligence. A ingestão antiga aponta para admin. A descoberta e a emissão OAuth seguem em aberto no YAML do app. Não inferir acesso anônimo de no-policy. A sincronização oficial valida admin ou X-Sync-Secret no handler. Nenhum segredo foi coletado.
- O OpenAPI gerado omite detalhes de resposta. Por exemplo, a criação de transação usa Results.Created e a cópia Flutter documenta 201. O contrato de GET carteira ganhou PortfolioSnapshot e resumo opcional. A configuração de segurança da sincronização e a nulabilidade de yieldCurve foram corrigidas. O Web serve sua cópia própria em serverAuth.ts. Preservamos o YAML Web e o contrato Firestore Web porque representam a superfície Node e privada, sem anunciar as rotas exclusivas da API .NET.
- O contrato Firestore do app mantém os identificadores lógicos de snapshots e catálogo junto aos caminhos físicos e separa os limites da API. Os leitores por titular continuam ativos. O teste troca o caminho compartilhado pelo lógico e exige falha. A troca de BRL para centavos altera a assinatura mesmo com o mesmo tipo. Não há criação de coleção nem conversão automática.
- Os três projetos têm automação local por repositório. A CI da API já executa a suíte xUnit. A CI Web compara as rotas estáticas, caminhos de clientes, banco e arquivos revisados em tools/surface.json. A CI Flutter fixa o parser YAML, compara os contratos e clientes com a referência integrada e executa testes negativos. A comparação simultânea entre checkouts exige o modo workspace abaixo. As verificações locais não dependem de credenciais Cloud Run.
- A varredura estática cobre literais /api/ e declarações app.get/post/put/patch/delete nos arquivos server*.ts. Rotas montadas por concatenação, proxies, código externo e comportamento em produção exigem verificação própria. “Sem literal cliente” não autoriza excluir código. Mudanças editoriais em arquivos Web monitorados também podem disparar revisão.

## Autoridade, unidade e precedência

| Campo ou conjunto | Fonte e prioridade de leitura | Limite de interpretação |
|---|---|---|
| ownerId | Identidade autenticada do servidor, depois caminho users/{uid} e conferência de ownerId no acesso direto | Não aceitar UID arbitrário do corpo como autoridade. Convidado fica local |
| transactions, assets, customProducts, priceAlerts, corporateEventOverrides | PortfolioRepositoryImpl usa fetchPortfolio se a API está disponível por injeção. Caminho direto alternativo lê Firestore. Web lê via portfolioSync.ts | Livro de movimentos precede projeções para reconstrução. Não juntar listas dos dois caminhos nem considerar ausência fora do limite como exclusão |
| classTargets | Mapa por classe no documento de usuário. FirestorePortfolioRepository projeta no GET. Flutter e Web também possuem leitores diretos | Preservar escala numérica atual. Não reinterpretar fração e percentual por heurística |
| cerradoNotes | CerradoNotesRepositoryImpl lê preferências por titular e grava em users/{uid} e cache local. Web lê e escreve o perfil | Ausente em PortfolioSnapshot. Não apagar ao salvar metas. Conflito entre aparelhos não resolvido aqui |
| consolidatedSummary, monthlyHistory, classSummaries, monthlyProfitability, dividendsSummary | users/{uid}/consolidated/summary quando existe. GetPortfolioUseCase recalcula em memória se ausente com movimentos | Não há verificação de revisão neste GET. Resumo quente pode cobrir mais linhas que o histórico retornado. Sem movimentos e sem resumo, null |
| totalBalanceBrl, totalInvestedBrl, totalProfitBrl, manualBalanceBrl | Valores em reais do contrato .NET. Avaliação manual pode ser nula. clearManualBalance explícito | Não inferir centavos. No teste de compras inteiras o investido deve ser exatamente N × 10, inclusive no recorte com ativos integrais |
| totalProfitPct, rateValue | PortfolioConsolidationEngine calcula lucro sobre investido × 100 e arredonda a duas casas. rateValue depende de curveType | Não estender essa unidade automaticamente a curvas, benchmarks ou TWR |
| snapshotKey, summary de mercado | API em /market/shared/snapshots/{snapshotId}. Web e MarketSnapshotsFirestoreDatasource usam /users/{uid}/marketSnapshots/{snapshotId} | Escopos distintos. Sem mescla, fallback entre titulares ou remoção do caminho privado |
| ticker e catálogo | /market/shared/catalog/{ticker} para o catálogo compartilhado. Eventos e fechamentos em corporateEvents e monthlyCloses sob /market/shared | /market/catalog e /market/snapshots são nomes lógicos. Os documentos possuem origens e validades próprias |
| financials | DadosDeMercadoService.GetCvmFinancialsAsync verifica dump, cache de processo e provedor configurado | /market/financials/{ticker} é projeção lógica sem repositório físico identificado. Não provisionar pela documentação |
| databaseId | Flutter EnvConfig, Web firebase-applet-config.json e os dois contratos indicam o mesmo banco nomeado por padrão. FirestoreDbFactory prioriza FIRESTORE_DATABASE_ID, depois Firestore:DatabaseId e por fim (default) | Confirmar valores efetivos por ambiente antes de operações de dados. O fallback da API não comprova divergência implantada |

## Validação e reversão

1. API, SDK 10.0.405, build Release sem restore concluído com zero erros. dotnet test CompreiNoTopo.sln -c Release --no-build passou 92/92. O build sinalizou NU1510 e NU1903 para Microsoft.OpenApi 2.0.0 no grafo de dependências ([aviso do build](https://github.com/advisories/GHSA-v5pm-xwqc-g5wc)). Avaliar atualização separadamente. Nenhuma dependência de runtime foi trocada.
2. Flutter, flutter analyze --no-pub sem problemas e flutter test --no-pub --dart-define=PHASE2_LIMITS=true com 1.450 testes aprovados. Web, npm run lint (tsc --noEmit) e node tools/contract-surface.cjs passaram. Sem alteração visual ou funcional. Homologação em dispositivos, autenticação real e testes da fase UX permanecem fora desta entrega.
3. App, Node 22 com js-yaml 5.6.1 disponível pela instalação Web ou NODE_PATH da CI. Executar os comandos abaixo. O teste offline e a comparação integrada passaram, assim como os cinco testes de regressão. openspec validate stage-2-01-contracts --strict passou. Revisão de diffs nos três projetos e git diff --check nos arquivos rastreados alterados, sem erros de whitespace. Workflows remotos não executados.

```powershell
node tool/contracts/check.cjs
node --test tool/contracts/check.test.cjs
New-Item -ItemType Directory -Force build | Out-Null
Invoke-WebRequest 'https://comprei-no-topo-api-dotnet10-213953763714.us-west2.run.app/openapi/v1.json' -OutFile build/stage01-public.json
node tool/contracts/check.cjs --workspace build/stage01-public.json
openspec validate stage-2-01-contracts --strict
```

Para reproduzir o snapshot da API, definir CONTRACT_CAPTURE com caminho absoluto de candidato antes do teste ContractBaselineTests. A comparação com tests/CompreiNoTopo.Tests/contracts.runtime.json continua obrigatória. No Web, node tools/contract-surface.cjs --candidate envia a proposta para stdout. No app, node tool/contracts/check.cjs --candidate build/stage01-public.json escreve os três candidatos em build. Revisar diferenças de campo, consumidor, unidade, autenticação e exceção antes de promover. O CSV e as referências precisam entrar juntos na revisão.

O ensaio removeu as três entradas em memória e restaurou assinaturas e inventário originais. A mutação de política do alias macro também foi rejeitada. Em caso de classificação errada, restaurar em conjunto os trechos contratuais anteriores, o mapeamento de aliases e suas referências no PR, preservando mudanças locais alheias. Reexecutar a comparação integrada. Nenhum rollback de banco, deploy ou migração é necessário.

## Atualização pela change 02

A referência ativa foi regenerada após a introdução de coverage, HTTP 409 e paginação interna. O inventário ativo tem 771 linhas de campo. Os números anteriores e o benchmark desta página descrevem a coleta original. Ver [mudanças e custos](../2026-12-29-stage-2-02-portfolio-coverage/evidencias.md).
