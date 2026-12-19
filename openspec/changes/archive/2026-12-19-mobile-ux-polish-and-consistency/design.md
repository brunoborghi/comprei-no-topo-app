# Design

## Context

Veja `proposal.md` para a motivação completa originada da análise do vídeo `comprei-no-topo-app.mp4` (Android, 1080×2340, claro e escuro).

No estado atual do código:
- `CntSectionCard` (`lib/core/widgets/cnt_primitives.dart`) usa `Row(children: [Expanded(title/subtitle), action])` em todos os viewports, fazendo títulos colapsarem letra por letra quando `action` excede ~55% da largura mobile.
- `lib/` possui 340 ocorrências de `fontSize:` inline (118 delas `<= 11px`) herdadas de uma interpretação literal da paridade 1:1 com o protótipo web desktop.
- `AppShell` (`lib/core/widgets/app_shell.dart`) renderiza `CntMobileBottomBar` dentro de um `Column` no `body` com `SafeArea(bottom: false)` e abre `_showMoreSheet` (e outros sheets) com `padding` inferior fixo (`20px`) sem `SafeArea(top: false)` / `viewPadding.bottom`, fazendo itens finais ficarem ocultos atrás da barra do sistema Android.
- Cálculos de Beta e meta FIRE estão duplicados/divergentes entre `portfolio`, `risk_cerrado`, `dividends` e `explore_fire_tax`, e há 127 chamadas diretas a `toStringAsFixed(` gerando mistura de `.` e `,`.

## Goals / Non-Goals

**Goals:**
- Estabelecer o modelo de governança **Camada 1 (Contrato 1:1) + Camada 2 (UX Adaptativa por Dispositivo)** preservando 100% da fidelidade no Desktop (`>= 1200px`) e entregando ergonomia nativa no Mobile (`< 768px`) e Tablet (`768px–1199px`), nos temas `Obsidian Dark` e `Editorial Light`.
- Resolver os problemas estruturais na camada core (`CntSectionCard`, `CntTextStyles`, `AppShell`/sheets, `CntFormat`) para multiplicar o impacto por todas as 9 seções.
- Garantir consistência matemática 100% entre telas para Beta, Sharpe, meta FIRE e cotações de índices (`IFIX`).
- Evitar regressões via testes de widget em viewport `360x800` (Mobile), `834x1194` (Tablet) e `1440x900` (Desktop).

**Non-Goals:**
- Alterar schema Firestore (`openspec/contracts/firestore-contract.json`) ou endpoints HTTP (`openspec/contracts/openapi.yaml`).
- Adicionar tradução automática de manchetes via IA (`/api/ai/*`) nesta mudança (mantemos o feed real atual, melhorando legibilidade de tickers e estados de carregamento).
- Redesenhar o layout Desktop (`>= 1200px`), que continua espelhando `openspec/_web_ref/src/`.

## Decisions

### 1. Revisão do Gate "1:1 Web" → Contrato 1:1 + UX Adaptativa por Dispositivo
- **Decisão:** Separar o que é contrato inviolável (Firestore, OpenAPI, cálculos de domínio, paleta Obsidian/Editorial, `IBM Plex Sans` tabular, superfícies flat `elevation: 0` + borda `1px`, ícones Lucide e paridade funcional) do que é ergonomia por breakpoint (escala tipográfica, empilhamento de cabeçalhos, compactação de toolbars, layout de tabelas e sheets/pickers nativos).
- **Comportamento por breakpoint:**
  - **Mobile (`< 768px`):** escala tipográfica mobile, `CntSectionCard` empilhado, KPIs `2x2` na Home, toolbars enxutas + overflow `⋯`, cards/colunas fixas em tabelas, `SafeArea` completo em bottom bar e sheets.
  - **Tablet (`768px–1199px`):** `NavigationRail` recolhida (`76px`), grid 2 colunas, headers horizontais quando `action` for compacta (ou `Wrap` quando exceder largura).
  - **Desktop (`>= 1200px` / `> 1440px`):** paridade direta com `openspec/_web_ref/src/` (sidebar `252px`, headers horizontais, tabelas full-width alinhadas à esquerda, `CntRightDrawer` `460px`).
- **Alternativa considerada:** Manter exceções pontuais apenas para fonte. Rejeitada porque deixaria o mesmo conflito aberto para toolbars, tabelas e bottom sheets em futuras mudanças.

### 2. `CntSectionCard` Responsivo
- **Decisão:** Em `CntSectionCard.build`, quando `MediaQuery.sizeOf(context).width < 768` e `action != null`, renderizar `Column` com `title/subtitle` em largura total, `SizedBox(height: 12)` e `action` abaixo (alinhada à esquerda com `Wrap`/largura fluida conforme o widget filho). Em `>= 768px`, manter o `Row` horizontal atual com `Flexible`/`Expanded` protegido por largura mínima do título.
- **Alternativa considerada:** Corrigir página a página. Rejeitada porque 8+ telas compartilham o mesmo primitivo e novas ações dinâmicas (como `Resetar`/`Salvar`) reintroduziriam o bug.

### 3. Escala Tipográfica Mobile em `design-tokens.json` e `CntTextStyles`
- **Decisão:** Adicionar bloco `mobileScale` (ou propriedades `mobilePx`) em `openspec/contracts/design-tokens.json` e expor estilos responsivos em `CntTextStyles`:
  - `body`: `14px` (desktop) → `14.5–15px` (mobile)
  - `label`: `12px` (desktop) → `13px` (mobile)
  - `caption`/`secondary`: `12px` mínimo no mobile (banir `10px`/`11px` em texto de leitura; reservar `11px` apenas para eixos internos de gráfico).
  - `kpiValue`: `24px` (desktop) → `18–20px` (mobile na grade `2x2` com `FittedBox(fit: BoxFit.scaleDown)` para nunca quebrar valores grandes).
- **Migração:** Substituir os `fontSize:` inline `<= 12` nas features pelos estilos pré-computados de `context.cntText` (mantendo zero chamadas `GoogleFonts.*()` em `build()`).

### 4. `SafeArea` Android Edge-to-Edge na Bottom Bar e Bottom Sheets
- **Decisão:**
  - Mover `CntMobileBottomBar` para `Scaffold.bottomNavigationBar` no layout mobile e aplicar `SafeArea(top: false)` (combinando `MediaQuery.viewPaddingOf(context).bottom` como fallback mínimo) para que a aba `Mais` e as demais nunca colidam com a barra de 3 botões ou gestos do Android.
  - Criar wrapper reutilizável `CntBottomSheetContainer` (usado por `_showMoreSheet`, `AccountSheet`, `QuickComposer`, `ImportExport`, `CustomProducts`) com `SafeArea(top: false)` + `MediaQuery.viewInsetsOf(context).bottom` (teclado) + `padding` inferior mínimo de `20px`.
  - Abrir `Lançamento Rápido` sobre a `rootNavigator` (`useRootNavigator: true`) para cobrir a bottom bar enquanto o formulário estiver aberto.

### 5. Fonte Única de Verdade (Beta, Meta FIRE, IFIX) e `CntFormat`
- **Decisão:**
  - **Beta & Sharpe:** Extrair/reusar o mesmo serviço de cálculo de risco em `domain/` consumido tanto por `PortfolioOverviewBloc` quanto por `RiskCerradoBloc`, garantindo valores e semântica de cor idênticos.
  - **Meta FIRE:** Definir constante/estado padrão único (ex.: `R$ 8.000/mês`, SWR `4%`, alvo `R$ 2,4M`) compartilhado via repositório/cubit de preferências entre `Visão Geral`, `Proventos` e `Simulador FIRE` — qualquer ajuste no simulador reflete imediatamente nos demais cards.
  - **IFIX & troca de ticker:** Inspecionar o mapeamento do índice `IFIX` no datasource/BLoC de `Mercado ao Vivo` para usar o campo de pontos correto (igual à Home) e emitir estado `isLoadingSymbol` ao selecionar novo ticker (exibindo shimmer no preço/variação até a chegada dos dados).
  - **`CntFormat`:** Centralizar `brl()`, `percent()`, `decimal()`, `multiple()`, `points()`, `dateBr()` (`dd/MM/yyyy`) e `plural()` em `lib/core/utils/cnt_format.dart` usando `NumberFormat`/`DateFormat('pt_BR')`, substituindo os `toStringAsFixed(` de UI.

### 6. Ergonomia Mobile nas Telas Analíticas
- **Visão Geral:** `KpiGrid` em `2` colunas no mobile (`< 768px`), `2` no tablet e `4` no desktop; intervalo dinâmico de labels no eixo X do Syncfusion para eliminar colisão `Mar/26Abr/26`.
- **Mercado ao Vivo:** Consolidar controles mobile em 2 faixas compactas (Ações principais: `Raio-X`, `+ Lançar`, `⋯` com intervalo `15s/30s`, `Desenho`, `Tela cheia`; Faixa 2: períodos `1D..5A` + tipo/indicadores em scroll horizontal), trazendo o gráfico TradingView acima da dobra.
- **Explorar (Screener, FIIs, Comparador, Alertas):**
  - Screener/FIIs: botão compacto inline ao lado das métricas (`Comparar` outline vs `No Comparador` preenchido/ativo com ícone check); estado vazio explícito `CntEmptyState` com botão `Limpar filtros`.
  - Comparador mobile: layout em cards por métrica (ou coluna esquerda fixa + valores sem recorte de troféu).
  - Alertas: campos full-width em coluna no mobile com rótulo humano (`Preço cair para ou abaixo de`).
- **Proventos & Extrato:** Heatmap com células vazias neutras (sem `N/D`), coluna `Recebido` fixa à direita ou exibida no cabeçalho de cada ativo no mobile; ícones/cores distintos por categoria no extrato (`Compra/Aporte`, `Rendimento/Dividendo`, `Venda/Retirada`); botão `+ Registrar` no header da seção em vez de repetido solto em cada aba.
- **Lançamento Rápido & Import/Export:** Date picker nativo (`showDatePicker` formatado em `dd/MM/yyyy`); no Export, linhas clicáveis com ação secundária discreta (eliminando 5 CTAs roxos sólidos).
- **Contraste & Polimento:** Substituir ripple Material no segmentado do FIRE por `CntPressable`; aumentar visibilidade da borda/trilho do `Switch` desligado em `Obsidian Dark`; ocultar badge numérico de `Notícias Reais` enquanto `isLoading` for `true`; mapear `^GSPC` → `S&P 500`, `^IXIC` → `Nasdaq`, `^BVSP` → `Ibovespa`, `NG=F` → `Gás Natural`.

## Risks / Trade-offs

- **[Grade 2×2 na Home apertar valores milionários]** → Mitigação: usar `FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft)` nos valores dos 4 KPIs e testar com valores de 7+ dígitos (`R$ 12.345.678,90`) em `360x800`.
- **[Refatoração ampla de `fontSize:` inline tocar muitos arquivos]** → Mitigação: executar por onda começando pelos primitivos (`CntSectionCard`, `CntTextStyles`, `CntKpiCard`, `CntFilterBar`) e validar cada onda com `flutter analyze` e `flutter test`.
- **[Android edge-to-edge variar entre API 30–34 e API 35+]** → Mitigação: usar `SafeArea(top: false)` combinado com `Scaffold.bottomNavigationBar` e `useRootNavigator: true` nos sheets, testando com `MediaQueryData(padding: EdgeInsets.only(bottom: 48))` nos testes de widget.
