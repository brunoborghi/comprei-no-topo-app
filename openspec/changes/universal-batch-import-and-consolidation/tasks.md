# Tasks

## 1. Motor Universal de Importação & Consolidação na API `.NET 10` (`comprei-no-topo-api`)

- [x] 1.1 Criar branch `feat/universal-batch-import-engine` em `comprei-no-topo-api`, adicionar `Currency`, `ExternalId` e `EventFactor` em `PortfolioTransaction`/`AddTransactionRequest` e normalização de aliases de `AssetClass` (`Tesouro Direto`, `Outros`, `Stocks`, `REITs`, `Ações`, `ETFs`, `ETFs Internacionais`) em `PortfolioConstants`
- [x] 1.2 Atualizar `PortfolioConsolidationEngine` com deduplicação via `externalId` (preservando múltiplas ordens iguais no mesmo dia), suporte a `Currency` (`BRL`/`USD`), clamp seguro (`>= 0`) para resgates de Renda Fixa com rendimento e replay de eventos corporativos (`Desdobramento`, `Grupamento` com `fator_multiplicador < 1` ou `> 1`, `Bonificação`); adicionar testes xUnit cobrindo cada caso em `CompreiNoTopo.Tests`
- [x] 1.3 Remover o truncamento `Limit(250)` em `FirestorePortfolioRepository.GetSnapshotAsync` (elevar para `Limit(5000)` e persistir `currency`/`externalId`/`eventFactor`) e elevar limite de `ImportPortfolioUseCase` para `1000` transações por requisição; validar com testes xUnit

## 2. Pipeline Universal em 2 Níveis + Batch Import no Flutter (`comprei-no-topo-app`)

- [x] 2.1 Criar branch `feat/universal-batch-import-flutter` em `comprei-no-topo-app` e implementar `ImportPresetDetector` + `ImportPresetRegistry` + `Investidor10PresetDetector` (strip de BOM UTF-8, filtro `tipo_registro == movimentacao` + rejeição explicativa de CSVs exclusivos de posições/proventos, mapeamento determinístico de `id_movimentacao`, `moeda`, `classe_ativo`, `tipo_operacao` incluindo `Conversão` via `efeito_na_quantidade = Saída/Entrada`, `quantidade` fracionária precisa, `fator_multiplicador`, `vencimento` do Tesouro e curva `pct_cdi` da Renda Fixa) mantendo fallback automático para Gemini IA + heurística local em qualquer outro CSV/XLSX
- [x] 2.2 Estender `ImportPreviewRowEntity` e `PortfolioTransactionEntity` com `currency`, `externalId` e `eventFactor`, normalizar aliases em `AssetClass.fromContract` e refatorar `SmartImportBloc._onCommit` para enviar em chunks de até 400 transações via `POST /api/v1/portfolio/import` (sem descartar eventos corporativos com `totalBrl == 0`); adicionar testes unitários cobrindo Investidor10 (incluindo `Conversão`, filtro `tipo_registro`, rejeição de posições/proventos), CSV genérico e envio em chunks

## 3. Verificação Integrada & Pull Requests

- [x] 3.1 Executar `flutter analyze --no-pub` (0 erros/warnings) e `flutter test --no-pub` (100% verde) em `comprei-no-topo-app`, conferir `git status` nos dois repositórios e abrir PRs para validar `CI (.NET 10 Build & Test)` e `CI (Flutter Analyze & Test)`

## Workflow follow-up

- Fazer merge dos PRs na API e no APP após os checks de CI ficarem verdes e arquivar a change (`openspec-archive-change universal-batch-import-and-consolidation`).
- Testar a importação real do arquivo `carteira_investidor10_movimentacoes.csv` (1.682 linhas) na carteira zerada!
