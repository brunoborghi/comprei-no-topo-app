# VISUAL_BLUEPRINT.md — Anatomia visual do Comprei no Topo

> O Flutter lidera a identidade. Este guia descreve o shell, os cards e a Visão Geral nos temas **Grafite Sóbrio** e **Claro**. Os valores são os de `openspec/contracts/design-tokens.json`, gerado do tema. O protótipo web foi retirado do escopo e não é fonte.

---

## 1. Estética Geral

- **Identidade:** a linha e o alfinete, de `CntPinChart`. A linha do patrimônio, o alfinete da compra, o nível do topo tracejado e o ponto de chegada. O gradiente fica só no logotipo.
- **Tema escuro (`Grafite Sóbrio`):** chrome `#08080B`, canvas `#0E0E12`, surface `#131318`, card `#19191E`, elevated `#212127`. CTA `#7B3AEC` com texto `#FFFFFF`. Acento `#AF97FF`.
- **Tema claro (`Claro`):** chrome `#E7E7EC`, canvas `#F5F5F8`, card e surface `#FFFFFF`, elevated `#F0F0F3`. CTA `#6725CC` com texto `#FFFFFF`. Acento `#5D25B8`. O painel da marca na entrada continua grafite.
- **Superfícies:** cards flat com borda `1px` e raio `16`. Só camadas flutuantes têm sombra, por `CntElevation`.
- **Tipografia em duas vozes:** `Bricolage Grotesque` para display a partir de `16px` (valor principal e títulos). `IBM Plex Sans` com `FontFeature.tabularFigures()` no restante. As duas via `context.cntText`. `IBM Plex Mono` fica só no badge `⌘K` e no eixo interno do TradingView.
- **Fonte embarcada:** a Bricolage é recortada para latim e latim estendido, com 239 KB e os eixos `wght` 400–800, `wdth` 96–100 e `opsz` 12–96.
- **Piso de tipo:** texto de UI começa em `12px`. `11px` fica em eixo de gráfico, rótulo de grupo no computador e tecla de atalho.
- **Ícones:** `lucide_icons_flutter`. Não substituir por `Icons.*` do Material.
- **Anti-pill:** status (`Confirmado`, `Recebido`, `Parcial`, `Anunciado`) são texto colorido, sem pílula Material 3.
- **Alvo de toque:** controles interativos, inclusive header e fechar de `Mais`, medem pelo menos `44x44dp`.

---

## 2. Shell Desktop / Web (`>= 1200px`) e Tablet (`768–1199px`)

```text
┌───────────────────┬──────────────────────────────────────────────────────────────────────┐
│ SIDEBAR (252px)   │ HEADER (64px, canvas, sem linha sob o header)                       │
│ chrome do tema    │ Visão Geral · Carteira        [Buscar... ⌘K] [Cotações] [👁] [+ Lançar]│
│                   │ Painel executivo, saúde...                                           │
├───────────────────┼──────────────────────────────────────────────────────────────────────┤
│ Comprei no Topo   │ MAIN SCROLLABLE CANVAS (canvas do tema, padding 24 / 40 wide)         │
│                   │                                                                      │
│ Carteira          │  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐                 │
│ ▸ Visão Geral     │  │ KPI 1    │ │ KPI 2    │ │ KPI 3    │ │ KPI 4    │  (grid 4 cols)  │
│   Meus Ativos     │  └──────────┘ └──────────┘ └──────────┘ └──────────┘                 │
│   Proventos e Ext │                                                                      │
│   Risco e Metas   │  ┌────────────────────────────────────┐ ┌──────────────────────────┐ │
│                   │  │ Evolução Patrimonial               │ │ Saúde e Risco            │ │
│ Mercado e Notícias│  │ fl_chart, sem animação reativa     │ │ Vol / Sharpe / beta      │ │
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
- **Largura:** `252px` expandida (`>=1200px`), `76px` recolhida (ou tablet `768–1199px`), transição `320ms`. A escolha de recolher fica no aparelho.
- **Fundo:** `chrome` (`#08080B` no escuro, `#E7E7EC` no claro). O header e a faixa da marca **não** desenham linha de borda entre chrome e conteúdo.
- **Cabeçalho:** `64px`, `CntBrandMark` + `"Comprei no Topo"`. Recolher com alvo `44x44dp`.
- **Grupos:** Carteira, Mercado e Notícias, Planejamento. Item ativo usa `chromeActiveBg`, ícone e barra de `2x20px` em `chromeActiveBar`; inativo usa `chromeMuted`. A barra desliza na troca.
- **Rodapé:** conta autenticada. A copy vigente não usa modo visitante.

### Detalhes do Header (`CntTopHeader`)
- **Altura:** `64px` desktop/tablet, `56px` mobile.
- **Fundo:** `canvas`, sem hairline inferior.
- **Esquerda:** título em `pageTitle`; subtítulo em `caption` no desktop.
- **Direita, alvos `44x44dp`:**
  1. Busca com um único nome semântico `Buscar ativo ou seção`.
  2. Cotações no desktop.
  3. Privacidade `44x44`.
  4. CTA `+ Registrar`, desenho de `40` e alvo de `44`, fundo `primaryButtonBg`, texto branco.

---

## 3. Shell Mobile (`< 768px`)

- Sem `NavigationBar` do Material 3. `CntMobileBottomBar` customizada:
  - Altura `64px` + safe area inferior.
  - Fundo `chrome` do tema.
  - Cinco destinos:
    1. `Início`
    2. `Ativos`
    3. `Proventos`
    4. `Mercado`
    5. `Mais` — bottom sheet com `Explorar`, `Risco`, `Notícias`, `FIRE`, `IR` e ações rápidas. O fechar mede `44x44dp`.
  - Rótulo da barra em `caption`. Ativo tem um traço de `2x16px` acima do ícone, que desliza na troca, sem pílula oval.

---

## 4. Anatomia da Visão Geral

1. **Faixa de 4 KPIs (`ExecutiveKpiStrip`):**
   - Grid 4 / 2 / 1 colunas conforme o viewport.
   - Card `cnt.card`, borda `1px`, padding `16px`.
   - Quarto KPI: `Score Fundamentalista`. Sem fundamento, o valor é `—`.
   - Valores pessoais mascaram com privacidade; DY público permanece visível.

2. **Evolução patrimonial + saúde:**
   - `CntSectionCard` flat.
   - Gráficos em `fl_chart`, sem animação reativa e com `RepaintBoundary`.
   - Volatilidade, Sharpe e beta vêm do mesmo serviço de `Risco e Metas`.

3. **Alocação:**
   - Donut e cards de classe ocupam a largura útil, alinhados à esquerda.
   - Pesos mascaram com privacidade.

---

## 5. Catálogo Widgetbook

O catálogo em `lib/widgetbook/` sobe sem login, Firebase ou Cloud Run. Cada uma das 9 seções tem estados **vazio**, **populado** e **privacidade** da própria seção. `Meus Ativos` mostra filtros e linhas de posição; não reutiliza a faixa de KPIs da Visão Geral.
