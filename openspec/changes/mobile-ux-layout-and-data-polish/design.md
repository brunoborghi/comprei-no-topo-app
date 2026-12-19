# Design: Polimento de UX Mobile, Correções de Layout e Consistência de Dados

## Context

Veja `proposal.md` para a motivação e a lista completa de 13 melhorias identificadas na auditoria visual em Android (`< 768px`, temas `Obsidian Dark` e `Editorial Light`). Todos os ajustes são de camada de apresentação (`presentation/`) e fallback offline de repositório (`live_market_repository_impl.dart`), sem alterações em schemas Firestore (`openspec/contracts/firestore-contract.json`), rotas Cloud Run (`openspec/contracts/openapi.yaml`) ou paleta de tokens (`openspec/contracts/design-tokens.json`).

## Goals / Non-Goals

**Goals:**
- Eliminar 100% dos erros de layout (`RenderFlex` overflow, clipping horizontal no Comparador, cards com largura parcial) em viewports mobile (`< 768px`), preservando paridade 1:1 com `openspec/_web_ref/src/` em Tablet (`768px–1199px`) e Desktop (`>= 1200px`).
- Garantir coerência de escala numérica no fallback offline de `Mercado ao Vivo` e padronização `pt_BR` com vírgula decimal em percentuais.
- Elevar densidade e ergonomia mobile (KPIs `2x2` em Proventos, remoção do FAB redundante no Raio-X, sliders ergonômicos, títulos de notícias alinhados) nos temas `Obsidian Dark` e `Editorial Light`.

**Non-Goals:**
- Não alterar regras de cálculo financeiro em `domain/services/` nem contratos de API/Firestore.
- Não redesenhar o layout Desktop (`>= 1200px`) além de herdar melhorias seguras de componentes compartilhados (`CntSegmentedTabs`, formatação `pt_BR`).

## Decisions

### 1. `CntSegmentedTabs`: suporte nativo a `expand` e rolagem horizontal segura
- **Decisão**: Adicionar os parâmetros opcionais `bool expand = false` e `bool scrollable = false` (ou fallback automático via `LayoutBuilder` quando `expand == false` e o conteúdo exceder `maxWidth`) em `CntSegmentedTabs`.
  - No `Simulador FIRE` (`Conserv. | Base | Otimista`): usar `expand: true` para distribuir os 3 segmentos igualmente em 100% da cápsula em todos os breakpoints.
  - No `Simulador de Estresse` (`Queda -10%`, `Queda -20%`, `Crise -30%`, `Selic +2 pp`): habilitar rolagem horizontal (`SingleChildScrollView(scrollDirection: Axis.horizontal)`) ou layout adaptativo compacto em `< 768px`, eliminando o overflow de `49px`.
  - Na `Evolução Patrimonial` (`Visão Geral`): no mobile, parear ou esticar os seletores (`Patrimônio | Retorno %` e `3M | 6M | 12M | Tudo`) com `expand: true` para eliminar o espaço vazio à direita.
- **Alternativa considerada**: Usar `Wrap` dentro da cápsula segmentada. Descartada porque quebra o formato de cápsula única do Design System (`design-tokens.json`).

### 2. Raio-X do Ativo (`SecurityRaioXPane` + `AssetsPage`)
- **Decisão**:
  - Envolver a `Column` de título/preço/score no cabeçalho de `security_raiox_pane.dart` em `Expanded` dentro da `Row` para que os `Wrap` internos quebrem linha naturalmente em `< 768px` (elimina o overflow de `75px`).
  - Na célula `Preço médio vs Atual`, exibir `PM R$ ...` e `Atual R$ ...` empilhados (ou em 2 linhas curtas) no mobile para nunca truncar o preço atual com `...`.
  - Garantir `CrossAxisAlignment.stretch` no empilhamento vertical dos cards `Preço Teto (Bazin)` e `Valor Patrimonial / Graham` em `< 768px` (mantendo lado a lado em `>= 768px`).
  - Remover o `FloatingActionButton.extended` (`+ Lançar em <TICKER>`) de `assets_page.dart`, mantendo `+ Lançar` no cabeçalho do ativo e `+` na AppBar.
- **Alternativa considerada**: Manter o FAB com `padding` inferior extra. Descartada por decisão do usuário — o FAB é redundante com os 2 CTAs já visíveis.

### 3. Comparador Mobile em `ExplorePage`
- **Decisão**: Em `explore_page.dart`, remover o `SingleChildScrollView` + `SizedBox(width: 680)` ao redor de `buildMatrixTable()` quando `isMobile == true`. Como `buildMatrixTable()` já possui um ramo dedicado para `< 768px` que renderiza cards verticais por métrica com `Row`/`Expanded` para os ativos (ou grade 2 colunas se houver 3–4 ativos), renderizá-lo diretamente na largura da viewport resolve tanto o corte esquerdo quanto o corte direito. Em Tablet (`768px–1199px`) e Desktop (`>= 1200px`), mantém a tabela matricial completa.
- **Alternativa considerada**: Manter a tabela horizontal com scroll em mobile. Descartada pois o layout de cards já existe e é mais legível em telas estreitas.

### 4. Densidade Mobile em `Proventos e Extrato`
- **Decisão**:
  - Em `< 768px`, organizar os 4 KPIs principais (`Recebido`, `Média mensal`, `Yield on Cost`, `Renda diária média`) em grade `2x2` (usando `Row` + `Expanded` em 2 linhas de altura igualada), seguida do card `Provisionados (separados)` em faixa compacta full-width. Em `768px–1199px`, manter grid 2–3 colunas; em `>= 1200px`, manter a faixa horizontal original.
  - Em `Extrato & Fluxos`, substituir o `Wrap` dos 3 `_FlowMiniCard` por layout responsivo: no mobile (`< 768px`), linha superior com `Aportes & Compras` + `Retiradas & Vendas` (`Expanded`) e linha inferior com `Fluxo Líquido` em largura total (`2+1`); em `>= 768px`, os 3 cards distribuídos em linha única (`Expanded`).

### 5. Fallback Offline Realista e Barra de Controles em `Mercado ao Vivo`
- **Decisão**:
  - Em `live_market_repository_impl.dart`, criar um mapa de preços base realistas por símbolo de referência no `_buildFallbackCandles` (ex.: `IFIX` → `3348.0`, `IBOV`/`^BVSP` → `128400.0`, `^GSPC`/`SPX` → `5980.0`, `BTC`/`BTC-USD` → `96450.0`, `USDBRL`/`USD` → `5.85`, além de consultar o último preço conhecido do ticker no cache de cotações quando disponível) e ajustar a amplitude da onda proporcionalmente ao preço base (`basePrice * 0.008` em vez de constante `1.1`).
  - Em `live_market_page.dart`, em `< 768px`, separar ou compactar o seletor de tipo de gráfico (`Velas` / `Linha` com ícone) para não ficar cortado como `Cand...` na borda direita da barra de timeframes.

### 6. `Risco e Metas` (Matriz de Correlação & Rebalanceamento) e `Visão Geral` (Notícias)
- **Decisão**:
  - **Matriz de Correlação**: Usar rótulos curtos e sem truncamento no mobile (`Ações`, `FIIs`, `EUA`, `Tesouro`, `RF`, `Prev.`) com largura mínima de célula segura dentro de `SingleChildScrollView(scrollDirection: Axis.horizontal)` caso existam mais classes.
  - **Rebalanceamento (Cerrado)**: Em `< 768px`, cada item exibe linha 1 (monograma, ticker, peso atual → alvo e valor sugerido de aporte à direita) e linha 2 dedicada ao controle `Nota: [Slider full-width] [valor]`, com botão `+ Aportar` destacado (borda/cor primária) apenas quando `suggestedAmount > 0` e estilo secundário discreto (ou compacto) quando acima do peso alvo. Em `>= 768px`, preserva o layout em linha única.
  - **Notícias na Visão Geral**: Em `< 768px`, posicionar a badge de categoria na mesma linha acima do título (junto à fonte e horário ou logo acima), garantindo que todos os títulos iniciem na mesma margem esquerda com 100% da largura.
  - **Sliders & Formatação `pt_BR`**: Aplicar `SliderTheme` com `padding: EdgeInsets.zero` (Flutter 3.24+) nos sliders de `Simulador FIRE` e `Risco e Metas`, e substituir `.toStringAsFixed()` diretos em percentuais por helper `pt_BR` com vírgula decimal em todas as telas tocadas.

### Comportamento por Breakpoint e Tema
- **Mobile (`< 768px`)**: Todas as otimizações de ergonomia acima ativas (`2x2` KPIs em Proventos, `2+1` em Fluxos, cards nativos no Comparador, slider em linha dedicada no Cerrado, tags acima do título em Notícias, controles compactos em Evolução Patrimonial).
- **Tablet (`768px–1199px`)**: Transição suave para grids de 2–3 colunas, cards de valuation lado a lado e `CntSegmentedTabs` com distribuição limpa sem overflow.
- **Desktop (`>= 1200px`)**: Preserva 100% do layout de referência (`openspec/_web_ref/src/`), herdando a remoção do FAB redundante, o fallback realista de índices e a formatação `pt_BR`.
- **Temas (`Obsidian Dark` & `Editorial Light`)**: Todos os ajustes utilizam exclusivamente tokens de `context.cnt` e `context.cntText` (sem cores hardcoded), garantindo contraste WCAG AA em ambos os temas.

## Risks / Trade-offs

- **[Risco] Cards `2x2` em Proventos ficarem apertados em telas muito estreitas (`360px`)** → Mitigação: usar `t.kpiValueSm` com `FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft)` no valor principal e subtítulos concisos em até 2 linhas.
- **[Risco] `SliderThemeData(padding: EdgeInsets.zero)` alterar a área de toque nas bordas** → Mitigação: manter altura mínima de toque de `44dp` no container do slider e testar arraste nos extremos `min`/`max`.
- **[Risco] Regressão em testes de widget existentes que buscam texto do FAB removido ou labels antigos** → Mitigação: atualizar/adicionar testes de widget cobrindo `< 768px` (ex.: `390x844`) sem `RenderFlex` overflow e validar com `flutter analyze` + `flutter test`.
