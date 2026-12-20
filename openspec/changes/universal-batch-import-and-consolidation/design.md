# Design

## Context

Veja `proposal.md` para a motivação derivada do estudo de um CSV real com 1.682 movimentações. O objetivo é tornar o importador do **Comprei no Topo** verdadeiramente **universal** (qualquer CSV/XLSX/JSON) e resiliente para históricos longos (1.500+ operações multi-moeda e multi-classe).

## Goals / Non-Goals

**Goals:**
- Garantir que **qualquer CSV/XLSX** possa ser importado via modelo canônico único + envio em lotes (`POST /api/v1/portfolio/import`).
- Introduzir um registry extensível de presets determinísticos (`ImportPresetDetector`), com `Investidor10PresetDetector` como primeiro preset plugável (zero acoplamento no core).
- Corrigir os 6 bloqueadores identificados: truncamento `Limit(250)` no Firestore, envio 1-a-1 no `SmartImportBloc`, deduplicação de ordens idênticas no mesmo dia (`externalId`), moeda `USD` hardcoded como `BRL`, normalização de aliases de classe e replay de splits/grupamentos/bonificações com `totalBrl == 0`.
- Preservar a UX responsiva do `SmartImportExportSheet` nos 3 breakpoints (`<768px`, `768px–1199px`, `>=1200px`) e temas Obsidian Dark / Editorial Light, exibindo progresso do lote (ex.: `Lote 2/5`).

**Non-Goals:**
- **Importar arquivos de Posições ou Proventos** (`carteira_investidor10_posicoes.csv`, `carteira_investidor10_proventos.csv`, `carteira_investidor10_proventos_mensais.csv` ou linhas `posicao`/`provento` do arquivo completo) — posições consolidadas e proventos são sempre derivados pela plataforma com base nas movimentações e nos dados de mercado.
- Buscar cotação histórica do dólar (PTAX) por data exata de cada compra USD nesta onda (usar taxa USD/BRL vigente ou informada na linha para `balanceBrl`, preservando `avgPrice` e `currency = USD` fiéis na moeda original).
- Criar novos presets além do Investidor10 nesta onda (o registry já fica aberto para adicionar B3/CEI, XP, StatusInvest etc. em 1 arquivo cada).

## Decisions

### 1. Arquitetura de Mapeamento em 2 Níveis (`ImportPresetRegistry` + IA)
- **Decisão**: Criar interface `ImportPresetDetector` em `lib/features/ai_import_export/domain/services/import_preset_detector.dart`:
  - `String get id`, `String get displayName`
  - `bool matches(List<ParsedSheetData> sheets)`
  - `List<ImportPreviewRowEntity> parseRows(List<ParsedSheetData> sheets, PortfolioSnapshot existingSnapshot)`
  - No `SmartImportBloc._onFileSelected`:
    1. Se `parsed.isNativeBackup` → fluxo nativo JSON (zero IA).
    2. Senão, consultar `ImportPresetRegistry.match(parsed.sheets)` → se encontrar preset (ex.: `Investidor10PresetDetector`), gera `ImportPreviewRowEntity` diretamente com 100% de determinismo (zero IA).
    3. Senão (qualquer outro CSV/XLSX) → chama `/api/v1/ai/analyze-import` (Gemini) com fallback heurístico local, produzindo o mesmo `List<ImportPreviewRowEntity>`.
- **Benefício**: O resto do sistema (`SmartImportBloc._onCommit`, `PortfolioApiDataSource`, API `.NET 10`) é 100% agnóstico à origem do arquivo.

### 2. Deduplicação com `externalId` + Multiplicidade Segura
- **Decisão**: Em `PortfolioConsolidationEngine.BuildDeduplicationKey(tx)`:
  - Se `!string.IsNullOrWhiteSpace(tx.ExternalId)` → chave é `ext:{tx.ExternalId.Trim().ToLowerInvariant()}` (garante que duas compras idênticas no mesmo dia com `id_movimentacao` diferentes jamais colidam, e que reimportar o mesmo arquivo ignore 100% das linhas já importadas).
  - Se `ExternalId` for nulo (CSVs genéricos sem ID) → mantém chave composta `date|type|ticker|qty|price|total`, mas em `DeduplicateTransactions` conta ocorrências (`Dictionary<string, int>`) em vez de `HashSet`, preservando múltiplas ordens idênticas dentro do mesmo lote enquanto ignora as que já existem no banco!

### 3. Remoção do Truncamento no Firestore + Batch Chunked
- **Decisão**:
  - `FirestorePortfolioRepository.GetSnapshotAsync`: remover `.Limit(250)` das transações (usar `.Limit(5000)` como teto de segurança alto).
  - `ImportPortfolioUseCase`: aceitar até `1000` transações por requisição (além de chunking interno no `SmartImportBloc` em lotes de `400` transações por `POST /api/v1/portfolio/import`, mantendo cada requisição rápida e dentro do timeout do Cloud Run).

### 4. Multi-moeda (`BRL`/`USD`), Aliases de Classe e Eventos Corporativos
- **Decisão**:
  - Adicionar `string Currency = "BRL"`, `string? ExternalId = null`, `double? EventFactor = null` em `PortfolioTransaction` e `AddTransactionRequest` (com defaults retrocompatíveis).
  - Normalização de `AssetClass`: `Tesouro Direto` → `Tesouro`; `Outros` / `Previdência` / `Previdência Privada` → `Previdência / Outros`; `Stocks` / `Ações EUA` / `REITs` → `Stocks EUA`; `Ações` → `Ações BR`; `ETFs` / `ETF` / `ETFs Internacionais` → `ETFs` (preservando `currency = USD` quando aplicável).
  - Replay em `PortfolioConsolidationEngine`:
    - `Desdobramento`: se `eventFactor > 0` → `qty *= eventFactor`; senão fallback `qty += tx.Quantity` (mantendo `investedBrl` inalterado e recalculando `avgPrice = investedBrl / qty`).
    - `Grupamento`: se `eventFactor > 0 && eventFactor < 1` (convenção `qty_after / qty_before`) → `qty *= eventFactor`; senão se `eventFactor > 1` → `qty /= eventFactor`; senão fallback `qty = max(0, qty - |tx.Quantity|)` (mantendo `investedBrl` inalterado).
    - `Bonificação`: `qty += tx.Quantity`; se `tx.TotalBrl > 0` soma custo fiscal em `investedBrl`, senão preserva `investedBrl` inalterado.
    - Resgates/Vendas (incluindo Renda Fixa com rendimento): aplicar clamp `qty = max(0, qty - soldQty)` e zerar `investedBrl` quando `qty <= 1e-8`, evitando quantidades negativas quando o valor resgatado supera o principal aplicado.

### 5. Dicionário & Regras de Interpretação do Preset Investidor10 (Movimentações-Only)
Baseado em `LEIA-ME_dicionario_de_colunas.md`:
- **Formato do arquivo**: CSV UTF-8 com BOM (remover `\uFEFF` da primeira célula do cabeçalho), separador vírgula `,`, separador decimal ponto `.`, sem separador de milhar, datas `AAAA-MM-DD`, campos vazios tratados como ausentes.
- **Filtro Movimentações-Only**:
  - Se existir a coluna `tipo_registro` (`carteira_investidor10_completa.csv`), importar **apenas** linhas com `tipo_registro == "movimentacao"`, ignorando `posicao`, `provento`, `meta_classe`, `meta_carteira` e `provento_mensal`.
  - Se o arquivo possuir cabeçalhos exclusivos de posições (`preco_medio`, `saldo`, `sinal_compra`) ou proventos (`data_com`, `data_pagamento`, `valor_liquido`) sem coluna `tipo_operacao`, lançar aviso/erro amigável orientando o usuário a importar o arquivo de **movimentações** (pois posições e proventos são calculados pela plataforma).
- **Mapeamento de `tipo_operacao` + `efeito_na_quantidade`**:
  - `Compra` → `Compra`
  - `Venda` → `Venda`
  - `Conversão` + `efeito_na_quantidade == "Saída"` → `Venda` (preservando origem/nota `"Conversão"`)
  - `Conversão` + `efeito_na_quantidade == "Entrada"` → `Compra` (preservando origem/nota `"Conversão"`)
  - `Desdobramento` → `Desdobramento` (`eventFactor = fator_multiplicador`, `quantity = quantidade` adicional como fallback)
  - `Grupamento` → `Grupamento` (`eventFactor = fator_multiplicador`, `quantity = |quantidade|` retirada como fallback)
  - `Bonificação` → `Bonificação` (`quantity = quantidade` recebida)
- **Precisão fracionária**: usar sempre a coluna `quantidade` (derivada de `total ÷ preço` com precisão estendida) e ignorar `quantidade_exibida_investidor10` (arredondada em 2 casas).
- **Convenções por classe (`classe_ativo`)**:
  - `Ações BR`, `FIIs`, `BDRs`, `ETFs`, `Cripto` → mapeamento direto (`BRL`).
  - `Stocks EUA`, `REITs`, `ETFs Internacionais` → moeda `USD` preservada em `currency`.
  - `Renda Fixa` (caixinhas/RDB Nubank) → `quantidade = valor em R$`, `preco_unitario = 1`, extração da curva/indexador em `nome_ativo` (ex.: `100% CDI`, `120% CDI`).
  - `Tesouro Direto` → normalizado para `Tesouro`, `quantidade = títulos`, `preco_unitario = PU`, preservando `vencimento` (`AAAA-MM-DD`) nas observações/metadados.
  - `Outros` (ex.: `PREV-IFM-B3` Previdência) → normalizado para `Previdência / Outros`, `quantidade = 1` por aporte e `preco_unitario = valor do aporte`.

## Risks / Trade-offs

- **[Leitura de 1.682+ documentos de transações no Firestore]** → Uma leitura única de ~1.700 docs pequenos no Firestore Native em `us-west2` leva ~250–400ms e custa fração mínima da cota gratuita diária (50k leituras/dia).
- **[Duplicação se o usuário cancelar no meio de 5 chunks]** → Como cada transação leva `externalId`, reenviar o mesmo arquivo é 100% idempotente (os chunks já gravados são ignorados sem duplicar nada).

## Migration Plan

1. **API `.NET 10` (PR em `comprei-no-topo-api`, branch `feat/universal-batch-import-engine`)**:
   - Atualizar `Domain` (`PortfolioEntities`, `PortfolioConstants`, `PortfolioConsolidationEngine`), `Application` (`PortfolioDtos`, `ImportPortfolioUseCase`) e `Infrastructure` (`FirestorePortfolioRepository`).
   - Cobrir com testes xUnit (ordens iguais no mesmo dia com `externalId`, reimportação idempotente, `USD`, aliases de classe e `Desdobramento`/`Grupamento`/`Bonificação`).
2. **APP Flutter (PR em `comprei-no-topo-app`, branch `feat/universal-batch-import-flutter`)**:
   - Criar `ImportPresetDetector` + `ImportPresetRegistry` + `Investidor10PresetDetector`.
   - Atualizar `ImportPreviewRowEntity`, `SmartImportBloc` (envio em chunks de 400 via `POST /api/v1/portfolio/import` + recarga do `PortfolioBloc`) e normalização de `AssetClass`/`CurrencyCode`.
   - Cobrir com testes unitários (Investidor10 + CSV genérico desconhecido + chunking).
