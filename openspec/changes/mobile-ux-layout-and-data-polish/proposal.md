# Proposal: Polimento de UX Mobile, Correções de Layout e Consistência de Dados

## Why

Uma auditoria visual em dispositivo Android (`< 768px`, temas Obsidian Dark e Editorial Light) revelou quebras concretas de layout (dois `RenderFlex` overflows visíveis, recorte horizontal no Comparador de Ativos e cards desalinhados), uma inconsistência de dados no fallback offline de índices (`IFIX` exibindo `47` em vez de `~3.348`), mistura de separador decimal `.` e `,`, além de problemas de ergonomia mobile (FAB redundante sobrepondo texto, excesso de rolagem vertical em Proventos e sliders espremidos). Corrigir esses 13 pontos em uma única janela elimina todas as falhas visuais de produção e eleva a legibilidade e confiança do app mobile mantendo paridade 1:1 com Desktop e Tablet.

## What Changes

- **Raio-X do Ativo (`Meus Ativos`)**:
  - Corrigir overflow horizontal de `75px` no cabeçalho do ativo (`ticker`, preço, score e DY 12m).
  - Evitar truncamento em `Preço médio vs Atual` no mobile.
  - Garantir largura total (`stretch`) nos cards `Preço Teto (Bazin)` e `Valor Patrimonial / Graham`.
  - **Remover** o FAB flutuante `+ Lançar em <TICKER>` que sobrepunha o Checklist Fundamentalista e duplicava as ações já existentes no cabeçalho e na AppBar.
- **Explorar Ativos (Comparador) & Simulador FIRE**:
  - Remover o wrapper `SingleChildScrollView` + `SizedBox(width: 680)` que distorcia e cortava os cards mobile do Comparador de Ativos nas duas bordas.
  - Ajustar `CntSegmentedTabs` no Simulador FIRE (`Conserv. | Base | Otimista`) para preencher uniformemente a cápsula sem espaço vazio à direita e alinhar os sliders às margens dos rótulos.
- **Risco e Metas**:
  - Corrigir overflow horizontal de `49px` no seletor de cenários do `Simulador de Estresse (Stress Test)` no mobile.
  - Melhorar a `Matriz de Correlação entre Classes` com rótulos curtos legíveis (sem truncamentos como `Tesou...` / `Previdênci...`) e scroll horizontal seguro.
  - Melhorar ergonomia do `Rebalanceamento (Diagrama do Cerrado)` no mobile: slider em largura total para ajuste preciso da nota e hierarquia visual clara no botão `+ Aportar` entre ativos com aporte sugerido e ativos acima do peso alvo.
- **Proventos e Extrato**:
  - Compactar os 4 KPIs principais no topo da tela em grade `2x2` no mobile (mantendo `Provisionados` em faixa compacta logo abaixo) para trazer o gráfico mensal para a primeira dobra.
  - Corrigir os 3 cards de fluxo (`Aportes & Compras`, `Retiradas & Vendas`, `Fluxo Líquido`) em `Extrato & Fluxos` para ocupar 100% da largura disponível em layout `2+1` no mobile.
- **Mercado ao Vivo**:
  - Corrigir o gerador de velas de fallback offline para respeitar escalas realistas de índices e criptos (`IFIX`, `IBOV`, `BTC`, etc.) em coerência com o carrossel de índices.
  - Evitar corte abrupto do seletor `Cand...` na barra de controles do gráfico no mobile.
- **Visão Geral & Design System (`pt_BR`)**:
  - Reorganizar o layout dos itens de `Últimas Notícias e Fatos Relevantes` no mobile posicionando a tag de categoria acima do título para alinhamento uniforme.
  - Compactar os controles no cabeçalho de `Evolução Patrimonial` no mobile (Dark e Light).
  - Padronizar formatação `pt_BR` com vírgula decimal em todos os percentuais exibidos (`YoC`, `DY`, `FIRE`, `P/VP`).

## Capabilities

### New Capabilities
<!-- Nenhuma nova capability: todas as melhorias estendem capabilities duráveis já existentes. -->

### Modified Capabilities
- `shell-and-design-system`: Comportamento responsivo de `CntSegmentedTabs` (scroll horizontal seguro quando exceder a largura e opção de distribuição uniforme `expand`), alinhamento de sliders e reforço de formatação decimal `pt_BR`.
- `assets-and-custom-curves`: Ergonomia do Raio-X mobile sem overflow no cabeçalho, leitura completa de `Preço médio vs Atual`, cards de valuation em largura total e remoção do FAB redundante sobreposto.
- `dividends-and-ledger`: Grade `2x2` de KPIs principais no mobile acima da dobra e cards de resumo de fluxo em largura total (`2+1`) em `Extrato & Fluxos`.
- `explore-fire-and-tax`: Renderização nativa dos cards mobile do Comparador sem container horizontal fixo (`680px`) e seletor de cenários do Simulador FIRE preenchido uniformemente com sliders alinhados.
- `live-market-and-news-focus`: Fallback offline de velas coerente com a escala real de índices/ativos (ex.: `IFIX`, `IBOV`, `BTC`) e barra de timeframe/tipo de gráfico sem corte abrupto no mobile.
- `risk-and-cerrado`: Seletor do Simulador de Estresse sem overflow no mobile, Matriz de Correlação sem truncamentos e Rebalanceamento com slider ergonômico e hierarquia de CTA.
- `portfolio-overview`: Alinhamento uniforme dos títulos de notícias no mobile e controles compactos no cabeçalho de `Evolução Patrimonial`.

## Impact

- **UI / Design System (`lib/core/widgets/`, `lib/core/utils/`)**: `CntSegmentedTabs`, estilos de slider e helpers de formatação percentual `pt_BR`.
- **Features afetadas (`lib/features/`)**:
  - `assets/presentation/pages/assets_page.dart` e `assets/presentation/widgets/security_raiox_pane.dart`
  - `dividends/presentation/pages/dividends_ledger_page.dart`
  - `explore_fire_tax/presentation/pages/explore_page.dart` e `fire_simulator_page.dart`
  - `market_news/data/repositories/live_market_repository_impl.dart` e `market_news/presentation/pages/live_market_page.dart`
  - `risk_cerrado/presentation/pages/risk_cerrado_page.dart`
  - `portfolio/presentation/widgets/overview_sections.dart` e `portfolio_overview_page.dart`
- **Sem impacto em contratos**: Nenhuma alteração em `firestore-contract.json` ou `openapi.yaml`; 100% compatível com `design-tokens.json` (Obsidian Dark e Editorial Light).
