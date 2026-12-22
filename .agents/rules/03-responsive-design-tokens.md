---
name: responsive-design-tokens
description: Identidade visual Flutter do Comprei no Topo (Grafite Sóbrio & Papel Quente, design-tokens.json publicado pelo Flutter, IBM Plex Sans + tabularFigures, contraste AA, zero Material 3 genérico, ícones Lucide e responsividade Android/iOS/Web).
---

# Regra 03 — Identidade Visual Flutter, Tipografia, Contraste e Responsividade

> **ATENÇÃO CRÍTICA:** O Flutter lidera a identidade visual. Cores, tipografia, chrome e acessibilidade MUST ser lidos de `openspec/contracts/design-tokens.json` publicado pelo Flutter. O protótipo web não dita mais a paleta. **NUNCA** misture widgets Material 3 genéricos (`SegmentedButton`, `FilterChip`, `AlertDialog` estreito, `NavigationBar` com pílula) nem aplique fonte monospace (`IBM Plex Mono`) em KPIs, tabelas ou legendas.

---

## 1. Tipografia Unificada (REGRA INEGOCIÁVEL — CORREÇÃO DE CAUSA RAIZ)

- **100% da interface usa `IBM Plex Sans`** — títulos, subtítulos, corpo, botões, legendas, badges, tabelas **E TODOS OS VALORES NUMÉRICOS / KPIs (`R$ 100.505,74`, `+13,46%`, `23a 8m`, `15,1%`)**!
- Para alinhamento numérico em colunas e valores que atualizam ao vivo, aplique **`FontFeature.tabularFigures()` sobre `IBM Plex Sans`** (idêntico à classe `.tnum` do web).
- **`IBM Plex Mono` é ESTRITAMENTE RESTRITA** a micro-atalhos de teclado (`⌘K`) e ao eixo técnico interno do TradingView. **PROIBIDO** usar `IBM Plex Mono` em cards KPI, valores monetários, legendas de gráficos ou tabelas!
- **Performance Tipográfica:** Pré-compute todos os estilos em `CntTextStyles` (via `ThemeExtension` em `CntTheme`) uma única vez na inicialização. **PROIBIDO** chamar `GoogleFonts.ibmPlexSans(...)` ou `GoogleFonts.ibmPlexMono(...)` diretamente dentro de `Widget.build()`.

---

## 2. Paleta Exata & Contraste WCAG AA (`design-tokens.json` publicado pelo Flutter)

### Grafite Sóbrio (`dark` — Padrão)
- `canvas` / `bg`: `#101114`
- `surface`: `#16171C` | `card`: `#1C1D24` | `elevated`: `#262830`
- chrome dark: `#0C0D10` com `chromeText` `#F4F4F5`
- `primary`: `#A78BFA` | `primaryButtonBg`: `#7C3AED` + `primaryButtonFg`: `#FFFFFF`
- `accent`: `#C4B5FD` | `textPrimary`: `#F4F4F5` | `textSecondary`: `#B4B4BE`
- `info`: `#38BDF8` | `positive`: `#34D399` | `negative`: `#FB7185` | `warning`: `#FBBF24`

### Papel Quente (`light`)
- `canvas` / `bg`: `#F4F1EA` | `surface`: `#FBF8F2` | `card`: `#FFFCF7` | `elevated`: `#EBE6DC`
- chrome claro (sidebar, header e bottom bar): `#16141A`, texto `#F4F4F5`, CTA `Lançar` `#7C3AED`
- conteúdo permanece em papel: `textPrimary` `#1C1915` | `textSecondary` `#5C564E`
- `primary` / CTA de conteúdo: `#5B2BB8` | `primaryButtonFg`: `#FFFFFF`
- `positive`: `#047857` | `negative`: `#BE123C` | `warning`: `#B45309` | `info`: `#0369A1`
- `borderSubtle`: `rgba(20, 16, 36, 0.08)` | `borderStrong`: `rgba(20, 16, 36, 0.18)`

### Cores de Classes de Ativos & Gráficos
- `Ações BR`: `#9D7BFF` | `FIIs`: `#38BDF8` | `Stocks EUA`: `#34D399`
- `Tesouro`: `#FBBF24` | `Renda Fixa`: `#818CF8` | `Previdência / Outros`: `#F472B6`
- Linha de Patrimônio: `#A78BFA` + gradiente vertical `#8B5CF6` (`32% -> 2%`)
- BrandMark gradiente: `#8B5CF6` -> `#5B21B6` (`radius: 9`, montanha branca + ponto `#E9D5FF`)

---

## 3. Consistência de Componentes (Zero Material 3 Genérico)

1. **Zero Elevation & Zero Surface Tint:** `elevation: 0` e `surfaceTintColor: Colors.transparent` em `AppBarTheme`, `CardThemeData`, `DialogThemeData` e `BottomSheetThemeData`.
2. **Primitivos Únicos Obrigatórios (`openspec/antigravity/reference/cnt_design_system.dart`):**
   - Cards de seção: `CntSectionCard` (`radius: 18`, borda `1px cnt.borderSubtle`).
   - Cards KPI: `CntKpiCard` (`radius: 16`, padding `16px`, valor `22–24px w600 IBM Plex Sans tabular`).
   - Botões CTA: `CntPrimaryButton` (`minHeight: 40`, `radius: 10`, `primaryButtonBg` + `primaryButtonFg`).
   - Botões secundários/header: `CntSecondaryButton` (`minHeight: 40`, `radius: 10`, `cnt.card`, borda `1px cnt.borderSubtle`).
   - Abas / toggles: `CntSegmentedTabs` (trilho `cnt.elevated`, aba ativa `cnt.card`) e `CntUnderlineTabs` — **PROIBIDO** usar `SegmentedButton` com checkmark ou `FilterChip` do Material 3.
   - Drawers laterais (Conta/Ajustes, Detalhes de Ativo/Evento): `CntRightDrawer` (`460px` desktop/tablet à direita, BottomSheet `radius 24px` no mobile).
   - Tabelas e listas editoriais: **SEMPRE alinhadas à esquerda em largura total (`double.infinity`)** com colunas `Expanded(flex: ...)` no desktop e cards empilhados no mobile — **PROIBIDO** centralizar linhas de tabela ou notícias no meio da tela!
3. **Ícones Lucide (`lucide_icons_flutter`):** obrigatório em todo o app (`strokeWidth: 1.75` inativo / `2.0` ativo). Proibido `Icons.*` arredondados do Material.
4. **Proibido cores literais** (`Colors.purple`, `Colors.blue`, `Colors.grey`) — usar sempre `context.cnt` e `context.cntText`.

---

## 4. Geometria Exata do Shell & Privacidade Inline

| Breakpoint | Navegação | Header | Conteúdo Principal |
| :--- | :--- | :--- | :--- |
| `< 768px` (Mobile) | `CntMobileBottomBar` `64px` em chrome grafite (5 abas flat: `Início`, `Ativos`, `Mercado`, `Explorar`, `Mais` -> BottomSheet `24px`) | `56px` `cnt.chrome`, `CntBrandMark(24)` + título `20px` + `[Buscar] [Olho] [+]` | Padding `12px H`, `14px V`, cards empilhados em papel/grafite de conteúdo |
| `768px – 1199px` (Tablet) | `CntDesktopSidebar` recolhida (`76px`) em chrome | `64px` `cnt.chrome`, título + subtítulo + ações | Padding `24px H`, grid 2 colunas |
| `>= 1200px` (Desktop / Wide) | `CntDesktopSidebar` `252px` (recolhível `76px`) em chrome, 3 grupos, rodapé Perfil + Nuvem | `64px` `cnt.chrome`, título + `· Grupo` + subtítulo + `[Buscar... ⌘K] [Cotações] [Olho] [+ Lançar]` (sem duplicar barra de ações dentro da página!) | Full-width fluido (inclusive `>1440px`), padding `24–40px H` |

- `CntMaskedValue` mascara exclusivamente valores patrimoniais/pessoais (`R$ •••••`) mantendo cotações, P/L, P/VP, DY, gráficos `%` e Focus 100% visíveis.
