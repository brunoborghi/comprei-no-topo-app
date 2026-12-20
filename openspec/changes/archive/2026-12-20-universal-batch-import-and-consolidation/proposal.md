# Proposal

## Why

O estudo de um extrato real de 1.682 movimentações revelou gargalos bloqueantes no fluxo atual de importação (envio sequencial 1 por 1 que estoura rate limit, leitura truncada em 250 transações no Firestore, hardcode de moeda BRL que distorce Stocks EUA, descarte de ordens idênticas no mesmo dia por falta de `externalId`, aliases de classe não normalizados e descarte de eventos corporativos com `totalBrl == 0`). Precisamos de um motor de importação **universal** capaz de importar **qualquer CSV/XLSX/JSON** de corretoras ou consolidadores com fidelidade total, usando detectores determinísticos plugáveis quando o formato for conhecido (começando pelo Investidor10) e IA Gemini + heurística local para qualquer outro layout.

## What Changes

- **Invariante Movimentações-Only (Fonte Única de Verdade)**:
  - A importação aceita **exclusivamente movimentações** (compras, vendas, conversões e eventos corporativos). Posições consolidadas e proventos **nunca** são importados de arquivos externos — são sempre calculados pela plataforma a partir das movimentações e dos dados de mercado.
  - Arquivos consolidados contendo `tipo_registro` (ex.: `carteira_investidor10_completa.csv`) filtram apenas linhas `tipo_registro = movimentacao`; arquivos exclusivos de posições ou proventos são recusados com aviso claro ao usuário.
- **Motor Universal de Importação em Lote na API `.NET 10` (`comprei-no-topo-api`)**:
  - Remover o truncamento de 250 transações na leitura do Firestore (`FirestorePortfolioRepository.GetSnapshotAsync`) e suportar lotes chunked em `POST /api/v1/portfolio/import` (até 1.000 transações por lote ou múltiplas chamadas idempotentes).
  - Estender `PortfolioTransaction` com `externalId` (opcional), `currency` (`BRL`/`USD`) e `eventFactor` (opcional, para splits/grupamentos/bonificações).
  - Aprimorar `PortfolioConsolidationEngine`: deduplicação por `externalId` quando presente (preservando ordens idênticas executadas no mesmo dia), suporte a `currency` (`BRL`/`USD`), normalização de aliases de `AssetClass` (`Tesouro Direto` → `Tesouro`, `Outros` → `Previdência / Outros`, `Stocks` / `REITs` → `Stocks EUA`, `ETFs Internacionais` → `ETFs` em `USD`, `Ações` → `Ações BR`), clamp seguro (`>= 0`) para resgates de Renda Fixa com rendimento e replay cronológico de eventos corporativos (`Desdobramento`, `Grupamento`, `Bonificação`).
- **Pipeline de Importação Universal em 2 Níveis no Flutter (`comprei-no-topo-app`)**:
  - Criar registry extensível de detectores de formato (`ImportPresetDetector`) — Nível 1 determinístico (zero IA) para formatos conhecidos, iniciando com o preset **Investidor10** (strip de BOM UTF-8, filtragem `tipo_registro == movimentacao`, rejeição de CSVs exclusivos de posições/proventos, mapeamento de `id_movimentacao`, `moeda`, `classe_ativo`, `tipo_operacao` incluindo `Conversão` via `efeito_na_quantidade = Saída/Entrada`, `quantidade` fracionária precisa, `fator_multiplicador`, `vencimento` do Tesouro e curva `pct_cdi` da Renda Fixa); Nível 2 automático via Gemini (`/api/v1/ai/analyze-import`) + fallback heurístico local para **qualquer outro CSV/XLSX**.
  - Estender `ImportPreviewRowEntity` com `currency`, `externalId` e `eventFactor` (não descartando mais linhas válidas de split/bonificação com `totalBrl == 0`).
  - Refatorar `SmartImportBloc._onCommit` para enviar em lotes via `POST /api/v1/portfolio/import` (chunks de 400 transações) em vez de 1 requisição por linha, recarregando `PortfolioBloc` ao concluir.
  - Adicionar normalização universal de aliases de `AssetClass` (incluindo `REITs`, `ETFs`, `ETFs Internacionais`, `BDRs`, `Tesouro Direto`, `Cripto` e `Outros`) consistente com o contrato.

## Capabilities

### New Capabilities
<!-- Nenhuma nova capability; evolui a capability `portfolio-api-and-persistence` cobrindo importação universal em lote, multi-moeda e eventos corporativos. -->

### Modified Capabilities
- `portfolio-api-and-persistence`: Adiciona requisitos normativos para importação universal em lote (qualquer CSV/XLSX com presets plugáveis + IA), deduplicação via `externalId`, preservação de moeda (`BRL`/`USD`), normalização de classes e replay de eventos corporativos na consolidação.

## Impact

- **Repositório `comprei-no-topo-api`**: `CompreiNoTopo.Domain` (`PortfolioEntities`, `PortfolioConstants`, `PortfolioConsolidationEngine`), `CompreiNoTopo.Application` (`PortfolioDtos`, `ImportPortfolioUseCase`), `CompreiNoTopo.Infrastructure` (`FirestorePortfolioRepository`) e novos testes xUnit em `CompreiNoTopo.Tests`.
- **Repositório `comprei-no-topo-app`**: `lib/features/ai_import_export/` (`ImportPresetDetector` registry + `Investidor10PresetDetector`, `ImportPreviewRowEntity`, `SmartImportBloc`), `lib/features/portfolio/` (`PortfolioApiDataSource`, `PortfolioRepository`, `AssetClass` normalization) e testes unitários/widget cobrindo tanto o preset Investidor10 quanto CSVs genéricos de qualquer origem.
