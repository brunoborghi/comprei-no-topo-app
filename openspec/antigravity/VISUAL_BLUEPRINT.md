# VISUAL_BLUEPRINT.md — Anatomia visual do Comprei no Topo

> O Flutter lidera a identidade. Este guia descreve o shell, os cards e a Visão Geral na paleta vigente **Grafite Sóbrio / Papel Quente**, publicada em `openspec/contracts/design-tokens.json`. A leitura de `openspec/_web_ref/src/` continua obrigatória para não omitir função; a paridade pixel a pixel com o protótipo web não dita mais a paleta.

---

## 1. Estética Geral (Grafite Sóbrio / Papel Quente)

- **Tema escuro (`Grafite Sóbrio`):** canvas `#101114`, surface `#16171C`, card `#1C1D24`, elevated `#262830`, chrome `#0C0D10`. CTA `#7C3AED` com texto `#FFFFFF`. Acento `#A78BFA`.
- **Tema claro (`Papel Quente`):** canvas `#F4F1EA`, surface `#FBF8F2`, card `#FFFCF7`, elevated `#EBE6DC`. Chrome e sidebar permanecem grafite `#16141A`. CTA `#5B2BB8` com texto `#FFFFFF`.
- **Superfícies:** cards flat com borda `1px`, `elevation: 0`, `surfaceTintColor: Colors.transparent`. Sem sombra pesada.
- **Tipografia:** `IBM Plex Sans` + `FontFeature.tabularFigures()` em KPIs, tabelas, moedas, porcentagens e legendas, via `context.cntText`. `IBM Plex Mono` fica só no badge `⌘K` e no eixo interno do TradingView.
- **Piso de tipo:** texto de UI não usa `11px`. Esse tamanho fica reservado a eixos compactos de gráfico (`chartAxis`). Micro de UI começa em `12px`.
- **Ícones:** `lucide_icons_flutter`. Não substituir por `Icons.*` do Material.
- **Anti-pill:** status (`Confirmado`, `Recebido`, `Parcial`, `Anunciado`) são texto colorido, sem pílula Material 3.
- **Alvo de toque:** controles interativos, inclusive header e fechar de `Mais`, medem pelo menos `44x44dp`.

---

## 2. Shell Desktop / Web (`>= 1200px`) e Tablet (`768–1199px`)

```text
┌───────────────────┬──────────────────────────────────────────────────────────────────────┐
│ SIDEBAR (252px)   │ HEADER (64px, chrome grafite, sem linha sob o header)               │
│ chrome grafite    │ Visão Geral · Carteira        [Buscar... ⌘K] [Cotações] [👁] [+ Lançar]│
│                   │ Painel executivo, saúde...                                           │
├───────────────────┼──────────────────────────────────────────────────────────────────────┤
│ Comprei no Topo   │ MAIN SCROLLABLE CANVAS (papel ou grafite, padding 24 / 40 wide)      │
│                   │                                                                      │
│ Carteira          │  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐                 │
│ ▸ Visão Geral     │  │ KPI 1    │ │ KPI 2    │ │ KPI 3    │ │ KPI 4    │  (grid 4 cols)  │
│   Meus Ativos     │  └──────────┘ └──────────┘ └──────────┘ └──────────┘                 │
│   Proventos e Ext │                                                                      │
│   Risco e Metas   │  ┌────────────────────────────────────┐ ┌──────────────────────────┐ │
│                   │  │ Evolução Patrimonial               │ │ Saúde e Risco            │ │
│ Mercado e Notícias│  │ Syncfusion, animationDuration: 0   │ │ Vol / Sharpe / beta      │ │
│   Mercado ao Vivo │  │                                    │ │ mesmo serviço de Risco   │ │
│   Notícias e Focus│  └────────────────────────────────────┘ └──────────────────────────┘ │
│   Explorar Ativos │                                                                      │
│                   │  ┌─────────────────────────┐ ┌─────────────────────────────────────┐ │
│ Planejamento      │  │ Altas e Baixas do Dia   │ │ Top posições da carteira            │ │
│   Simulador FIRE  │  └─────────────────────────┘ └─────────────────────────────────────┘ │
│   Imposto de Renda│                                                                      │
├───────────────────┤                                                                      │
│ Conta autenticada │                                                                      │
│ Nuvem / sessão    │                                                                      │
└───────────────────┴──────────────────────────────────────────────────────────────────────┘
```

### Detalhes da Sidebar (`CntDesktopSidebar`)
- **Largura:** `252px` expandida (`>=1200px`), `76px` recolhida (ou tablet `768–1199px`), transição `200ms`.
- **Fundo:** chrome grafite (`#0C0D10` no escuro, `#16141A` no claro). O header e a faixa da marca **não** desenham linha de borda entre chrome e conteúdo.
- **Cabeçalho:** `64px`, `CntBrandMark` + `"Comprei no Topo"`. Recolher com alvo `44x44dp`.
- **Grupos:** Carteira, Mercado e Notícias, Planejamento. Item ativo usa `primarySoft`; inativo usa `chromeMuted`.
- **Rodapé:** conta autenticada. A copy vigente não usa modo visitante.

### Detalhes do Header (`CntTopHeader`)
- **Altura:** `64px` desktop/tablet, `56px` mobile.
- **Fundo:** chrome grafite, sem hairline inferior.
- **Esquerda:** título `headerTitle` + grupo; subtítulo em `label` no desktop.
- **Direita, alvos `44x44dp`:**
  1. Busca com um único nome semântico `Buscar ativo ou seção`.
  2. Cotações no desktop.
  3. Privacidade `44x44`.
  4. CTA `+ Lançar` `44` de altura, fundo `primaryButtonBg`, texto branco.

---

## 3. Shell Mobile (`< 768px`)

- Sem `NavigationBar` do Material 3. `CntMobileBottomBar` customizada:
  - Altura `64px` + safe area inferior.
  - Chrome grafite.
  - Cinco destinos:
    1. `Início`
    2. `Ativos`
    3. `Proventos`
    4. `Mercado`
    5. `Mais` — bottom sheet com `Explorar`, `Risco`, `Notícias`, `FIRE`, `IR` e ações rápidas. O fechar mede `44x44dp`.
  - Rótulo da barra em `13px`. Ativo usa acento, sem pílula oval.

---

## 4. Anatomia da Visão Geral

1. **Faixa de 4 KPIs (`ExecutiveKpiStrip`):**
   - Grid 4 / 2 / 1 colunas conforme o viewport.
   - Card `cnt.card`, borda `1px`, padding `16px`.
   - Quarto KPI: `Score Fundamentalista`. Sem fundamento, o valor é `—`.
   - Valores pessoais mascaram com privacidade; DY público permanece visível.

2. **Evolução patrimonial + saúde:**
   - `CntSectionCard` flat.
   - Gráficos `syncfusion_flutter_charts` com `animationDuration: 0` e `RepaintBoundary`.
   - Volatilidade, Sharpe e beta vêm do mesmo serviço de `Risco e Metas`.

3. **Alocação:**
   - Donut e cards de classe ocupam a largura útil, alinhados à esquerda.
   - Pesos mascaram com privacidade.

---

## 5. Catálogo Widgetbook

O catálogo em `lib/widgetbook/` sobe sem login, Firebase ou Cloud Run. Cada uma das 9 seções tem estados **vazio**, **populado** e **privacidade** da própria seção. `Meus Ativos` mostra filtros e linhas de posição; não reutiliza a faixa de KPIs da Visão Geral.
