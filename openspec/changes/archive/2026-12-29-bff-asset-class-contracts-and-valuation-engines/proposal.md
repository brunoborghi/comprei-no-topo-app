# Proposal: Contratos BFF por Classe de Ativo e Precisão dos Motores de Valuação

## Why

O aplicativo hoje trata todas as classes de ativo com um contrato plano único e lógica de apresentação hardcoded no frontend Flutter, fazendo com que Renda Fixa, Previdência, Tesouro Direto, ETFs e Cripto exibam métricas e abas inaplicáveis de ações (Quantidade, PM, Valuation Bazin/Graham, Checklist com DY fictício de 5,5%, DRE e Proventos). Além disso, existem distorções críticas de cálculo no backend que afetam a confiabilidade patrimonial: o motor de Renda Fixa usa CDI constante sem feriados ANBIMA (divergindo em milhares de reais do extrato real), Previdência fica travada no saldo manual pré-preenchido sem aplicar a curva composta, Tesouro Direto (como `TESOURO-IPCA45`) não resolve o PU de resgate (`0,00%`), Stocks EUA misturam custo em USD com saldo em BRL (`+699,57%`), e a variação diária em Renda Variável aparece dentro do bloco de PM em vez de junto ao preço principal.

A premissa arquitetural é **BFF-first**: o backend `.NET 10` deve calcular e entregar o contrato exato de métricas, moedas, rendimentos (bruto + líquido) e capacidades de exibição por classe de ativo, tornando o frontend Flutter puramente declarativo e livre de gambiarras locais.

## What Changes

- **Contrato BFF segregado por classe de ativo (`displayProfile` + capacidades explícitas):**
  - `equities_br` (Ações BR): preço BRL + variação diária no header, Score/DY, Qtd/PM, Retorno, YoC, abas `Valuation/Checklist/IA`, `Múltiplos & DRE 5 Anos`, `Proventos & Extrato`.
  - `fii` (FIIs): preço BRL + variação diária no header, Score/DY, Qtd/PM, Retorno, YoC, abas `Valuation/Checklist/IA`, `Raio-X FII`, `Proventos & Extrato`.
  - `equities_intl` (Stocks EUA e BDRs): preço nativo (`US$`/`R$`) + variação diária + câmbio no header, posição BRL + nativa, PM/Atual na moeda nativa, abas `Valuation/Checklist/IA`, `Múltiplos`, `Proventos & Extrato`.
  - `etf` (ETFs): perfil enxuto — preço nativo + variação diária no header (sem Score Bazin/Graham), Posição, PM vs Atual, Retorno, Custo, aba `Extrato & Proventos`.
  - `fixed_income` (Renda Fixa e Previdência / Outros): sem preço unitário, sem Qtd, sem PM, sem Score, sem Valuation/Checklist/IA/DRE/Proventos. Exibe Saldo Bruto e Líquido estimado, Valor Aplicado, **Rendimento Bruto & Líquido (`R$` e `%`)**, badge da curva contratada e aba única `Extrato de Movimentações`.
  - `treasury` (Tesouro Direto): PU Atual no header (sem Score), Saldo Atual (Bruto e Líquido), Cotas, PU Médio vs PU Atual, Rendimento (`R$` e `%`), Valor Aplicado, aba única `Extrato de Movimentações`.
  - `crypto` (Cripto): preço + variação diária no header (sem Score), Qtd/PM, Posição BRL, Retorno (`R$` e `%`), Custo, Gráfico ao Vivo e aba única `Extrato de Movimentações`.
- **Motor de Renda Fixa & Previdência com série histórica real do BCB (SGS 12 / 433):**
  - Substituir a taxa CDI constante e contagem simplificada de dias úteis pela série histórica diária real do CDI (BCB SGS 12, que já exclui feriados ANBIMA) e IPCA mensal (BCB SGS 433), com cache compartilhado no backend.
  - Calcular e expor no contrato BFF **ambos** os valores: **Bruto** (`grossBalanceBrl`, `grossProfitBrl`, `grossProfitPct`) e **Líquido de IR regressivo estimado** (`estimatedIrBrl`, `estimatedIrRatePct`, `netBalanceBrl`, `netProfitBrl`, `netProfitPct`), respeitando isenção de IR para LCI/LCA/CRI/CRA.
  - Em `PUT /api/v1/portfolio/assets/{ticker}/valuation`, permitir limpeza explícita de `manualBalanceBrl` (`clearManualBalance: true`) e remover o pré-preenchimento automático do campo opcional de saldo no modal Flutter, permitindo que a curva composta atue sobre todas as movimentações de Previdência e Renda Fixa.
- **Resolução resiliente de PU do Tesouro Direto:**
  - Combinar a API do Tesouro Direto com o dataset oficial de Dados Abertos do **Tesouro Transparente (CKAN)** para cobrir 100% dos títulos (inclusive títulos suspensos para venda / apenas resgate, como `TESOURO-IPCA45`), com cache compartilhado no Firestore (`/market/snapshots/treasury`).
- **Separação estrita USD vs BRL para Stocks EUA:**
  - Separar no motor de consolidação e no contrato `PortfolioAsset` os valores em moeda nativa (`avgPrice`, `currentPrice`, `investedNative`, `balanceNative`, `currency`) dos valores convertidos em BRL (`investedBrl`, `balanceBrl`, `fxRate`), eliminando a distorção de retorno (`+699,57%`) e corrigindo a formatação `US$` no Raio-X.
- **Variação diária (`dailyChangePct`) vinda do BFF e posicionada no cabeçalho:**
  - Persistir/expor `dailyChangePct` no `PortfolioAsset` a partir do `ILiveQuoteProvider` e renderizá-la ao lado do preço principal no header do Raio-X, removendo-a do bloco `Preço médio vs Atual`.

## Capabilities

### New Capabilities

*(Nenhuma nova capability top-level; os requisitos estendem e refinam as capabilities existentes de API/consolidação e Raio-X/curvas.)*

### Modified Capabilities

- `portfolio-api-and-persistence`: Estende o contrato `PortfolioAsset` com `displayProfile`, flags de capacidades por classe, campos nativos vs BRL para multi-moeda, `dailyChangePct`, saldo/rendimento bruto e líquido de IR, motor histórico CDI/IPCA (BCB SGS 12/433), limpeza explícita de `manualBalanceBrl` e resolução resiliente de PU do Tesouro Direto (Tesouro Transparente CKAN).
- `assets-and-custom-curves`: Alinha o Raio-X de ativos no Flutter para ser 100% dirigido pelo `displayProfile` e campos calculados do BFF (eliminando cálculos e fallbacks inventados no cliente), posiciona a variação diária junto ao preço principal, corrige formatação `US$` vs `R$` e corrige o modal de curva de Previdência/RF para não pré-preencher saldo manual.

## Impact

- **Backend `.NET 10` (`comprei-no-topo-api`):**
  - `CompreiNoTopo.Domain/Entities/PortfolioEntities.cs` (novo `AssetDisplayProfile`, campos nativos/BRL, bruto/líquido IR e `DailyChangePct` em `PortfolioAsset`).
  - `CompreiNoTopo.Domain/Services/FixedIncomeYieldEngine.cs` (motor diário com série histórica CDI/IPCA + cálculo de IR regressivo por lote/posição).
  - `CompreiNoTopo.Domain/Services/PortfolioConsolidationEngine.cs` (consolidação multi-moeda USD/BRL, aplicação de curva composta em Previdência, preenchimento do `AssetDisplayProfile`).
  - `CompreiNoTopo.Infrastructure/Market/TreasuryPriceService.cs` (coleta BCB SGS 12/433 + fallback Tesouro Transparente CKAN + cache compartilhado).
  - `CompreiNoTopo.Application/DTOs/PortfolioDtos.cs` & `PortfolioUseCases.cs` (`ClearManualBalance`, `DailyChangePct` no `ReconcilePortfolioUseCase`).
  - `CompreiNoTopo.Tests/` (testes unitários de regressão para RF histórico, IR bruto/líquido, Previdência, Tesouro IPCA45, Stocks USD/BRL e perfis por classe).
- **App Flutter (`comprei-no-topo-app`):**
  - `lib/features/portfolio/domain/entities/portfolio_asset_entity.dart` & `data/models/portfolio_asset_model.dart` (mapeamento dos novos campos do BFF).
  - `lib/features/assets/presentation/widgets/security_raiox_pane.dart` (renderização declarativa por `displayProfile`, remoção de fallbacks locais `dy = 5.5` / `lpa` / `vpa`, variação do dia no header, formatação `US$`, modal de curva sem pré-preenchimento de saldo manual).
  - `openspec/contracts/openapi.yaml` e `openspec/contracts/firestore-contract.json` (atualização dos contratos).
