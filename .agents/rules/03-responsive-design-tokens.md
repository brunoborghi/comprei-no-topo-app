---
name: responsive-design-tokens
description: Identidade visual Flutter do Comprei no Topo (a linha e o alfinete, Grafite Sóbrio & Claro, design-tokens.json gerado do tema, tipografia em duas vozes, contraste AA, zero Material 3 genérico, ícones Lucide e responsividade Android/iOS/Web).
---

# Regra 03 — Identidade Visual Flutter, Tipografia, Contraste e Responsividade

> O Flutter lidera a identidade visual. `openspec/contracts/design-tokens.json` (5.1.0) é gerado do tema e traz todos os valores. Esta regra explica como usá-los. Em widgets, leia `context.cnt`, `context.cntText`, `context.cntDensity`, `context.cntChart` e as constantes de `lib/core/theme/cnt_tokens.dart`.

A identidade é **a linha e o alfinete**, de `CntPinChart`: a linha do patrimônio, o alfinete da compra, o nível do topo tracejado e o ponto de chegada. O logotipo (`CntBrandMark`) segue o mesmo desenho, sem moldura e sem gradiente, com as cores do tema.

---

## 1. Tipografia em duas vozes

- **`Bricolage Grotesque`** é a voz de display, a partir de `16px`: `hero`, `display`, `pageTitle`, `sectionTitle` e os cartazes das páginas narrativas (`posterXl`, `poster`, `posterSm`, `lead`, `figure` e `heading`). No máximo um valor por tela usa `hero`. Não usar em tabela, eixo, botão, campo ou selo.
- **`IBM Plex Sans`** é a voz de texto e de dados, sempre com `FontFeature.tabularFigures()`: `kpi`, `kpiSm`, `body`, `bodyStrong`, `label`, `labelStrong`, `caption`, `overline` e `axis`.
- **`IBM Plex Mono`** só em `kbd` (`⌘K`) e no eixo interno do TradingView.
- O arquivo embarcado da Bricolage é recortado (239 KB, latim e latim estendido), com os eixos `wght` 400–800, `wdth` 96–100 e `opsz` 12–96. Fora dessas faixas o desenho não existe. O Flutter não ajusta `opsz` sozinho: para outro corpo, use `atSize`. O peso vem do eixo, e `copyWith(fontWeight:)` não o muda.
- A fonte não tem setas. Setas são ícones desenhados.
- `11px` só em `axis` e `kbd`. `overline` tem `12px` em todas as larguras.
- `hero`, `display` e os cartazes usam `CntTextStyles.displayScaler`, com teto de 130%.
- Os estilos ficam em cache por tema, largura e densidade. Não montar `TextStyle` nem escrever `fontSize:` em widget.

---

## 2. Cor e contraste WCAG AA

| Papel | Grafite Sóbrio (padrão) | Claro |
| :--- | :--- | :--- |
| `chrome` (barras lateral e inferior) | `#08080B` | `#E7E7EC` |
| `canvas` (página e cabeçalho) | `#0E0E12` | `#F5F5F8` |
| `card` | `#19191E` | `#FFFFFF` |
| `elevated` | `#212127` | `#F0F0F3` |
| `textPrimary` / `textSecondary` / `textTertiary` | `#F1F1F4` / `#B9BAC2` / `#91919B` | `#1A1A21` / `#54545E` / `#6D6E77` |
| `primary` / `primaryButtonBg` | `#AF97FF` / `#7B3AEC` | `#5D25B8` / `#6725CC` |
| `positive` / `negative` | `#4BDBA0` / `#FF7686` | `#006D49` / `#B6143F` |
| `warning` / `info` | `#F7C243` / `#55C4FE` | `#795A00` / `#00668E` |

- A moldura é clara no tema claro. O painel da marca na entrada continua grafite, por `CntColors.graphite`.
- Texto 4,5:1 e marca 3:1 em todo par, nos quatro temas. `test/tool/palette_check_test.dart` confere.
- Sobre `elevated`, `caption` e textos em `textTertiary` usam `textSecondary`.
- Verde e rosa são de ganho e perda. Classe de ativo vem de `assetClassColor`, índice de `benchmarkColor` e mapa de `sequential`, `diverging` ou `gainLoss`.
- Cor nunca é o único sinal: variação tem sinal e seta, série tem traço, estado tem texto.
- Depois de mudar um token: `flutter test tool/design/publish_tokens.dart`.

**Travessia:** é a única página com fundo violeta e gradiente, por `CntJourneyScope` e `CntStage` (um palco por aba). O cabeçalho acompanha a página, e a barra lateral continua neutra. Em alto contraste valem as cores do tema.

---

## 3. Consistência de Componentes (Zero Material 3 Genérico)

1. **Profundidade só no que flutua:** card, seção, tabela e moldura são flat, com borda `1px`. Tooltip, menu, aviso, painel, diálogo e folha usam `CntElevation.raised` ou `floating`, que desenham a própria sombra. `elevation: 0` e `surfaceTintColor: Colors.transparent` em todo tema do Material. Sem `BackdropFilter`.
2. **Componentes do sistema (`lib/core/widgets/`):**
   - Cards de seção: `CntSectionCard` (raio `CntRadius.card`, borda `1px cnt.borderSubtle`).
   - Cards KPI: `CntKpiCard` (raio `CntRadius.card`, valor em `kpi`).
   - Botões: estilos de `CntActionStyles` (principal, secundário, texto, discreto, ícone e perigo), raio `CntRadius.control`, alvo de `44dp`. Uma ação principal por região.
   - Abas / toggles: `CntSegmentedTabs` (trilho `cnt.elevated`, aba ativa `cnt.card`) e `CntUnderlineTabs` — **PROIBIDO** usar `SegmentedButton` com checkmark ou `FilterChip` do Material 3.
   - Drawers laterais (Conta/Ajustes, Detalhes de Ativo/Evento): `showCntRightDrawer` (metade da janela, entre `560` e `960px`, à direita; folha inferior de raio `CntRadius.overlay` abaixo de `768px`).
   - Tabelas e listas editoriais: **SEMPRE alinhadas à esquerda em largura total (`double.infinity`)** com colunas `Expanded(flex: ...)` no desktop e cards empilhados no mobile — **PROIBIDO** centralizar linhas de tabela ou notícias no meio da tela!
3. **Ícones Lucide (`lucide_icons_flutter`):** obrigatório em todo o app (`strokeWidth: 1.75` inativo / `2.0` ativo). Proibido `Icons.*` arredondados do Material.
4. **Proibido valor literal** de cor, fonte, raio, duração ou espaço fora da escala. `node tool/design/literals_check.cjs` compara com o inventário, que só diminui.
5. **Foco:** um só desenho, `CntFocusRing`, de 2 px afastado 2 px.
6. **Cantos:** de 10 a 24 são superelípticos, pelas decorações do tema. Selo, barra e pílula são circulares.
7. **Visões e tabela:** `LensCubit` (Técnica ou Fundamentos) reordena blocos e colunas. A visão não esconde dado; a pessoa pode, no modo Organizar. `BenchCubit` liga a tabela densa de Meus ativos a partir de `1200px`, só com rolagem vertical.
8. **Blocos organizáveis:** a tela passa `arrange` e `blocks` a `CntPageScaffold`, e a superfície da feature declara `id`, título, larguras (terço, meia, dois terços, inteira) e menor largura útil. Aviso, frase de abertura, valor principal e a lista que ocupa o resto da tela são fixos. Ordem e largura padrão ficam na superfície, e não na página.

---

## 4. Geometria Exata do Shell & Privacidade Inline

| Breakpoint | Navegação | Header | Conteúdo Principal |
| :--- | :--- | :--- | :--- |
| `< 768px` (Mobile) | `CntMobileBottomBar` `64px` em `cnt.chrome` (5 abas flat: `Início`, `Ativos`, `Proventos`, `Mercado`, `Mais` -> BottomSheet `24px`) | `56px` `cnt.canvas`, título em `pageTitle` + `[Buscar] [Olho] [+]` | Cards empilhados sobre `cnt.canvas` |
| `768px – 1199px` (Tablet) | `CntDesktopSidebar` recolhida (`76px`) em chrome | `64px` `cnt.canvas`, título + subtítulo + ações | Padding `24px H`, grid 2 colunas |
| `>= 1200px` (Desktop / Wide) | `CntDesktopSidebar` `252px` (recolhível `76px`) em chrome, 3 grupos, rodapé Perfil + Nuvem | `64px` `cnt.canvas`, título + `· Grupo` + subtítulo + `[Buscar... ⌘K] [Cotações] [Olho] [+ Registrar]` (sem duplicar barra de ações dentro da página!) | Full-width fluido (inclusive `>1440px`), padding `24–40px H` |

- Com valores ocultos, a máscara (`R$ •••••`, sempre cinco pontos) cobre só dinheiro e quantidade da pessoa. Percentuais ficam visíveis: peso, resultado, rentabilidade, desvio da meta e correlação, além de cotações, P/L, P/VP, DY e Focus. A exceção é a proporção que revela uma quantidade, como a do Magic Number.
