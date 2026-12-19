# Tasks: Polimento de UX Mobile, Correções de Layout e Consistência de Dados

## 1. Design System e Utilitários (`CntSegmentedTabs`, Sliders e `pt_BR`)

- [x] 1.1 Atualizar `CntSegmentedTabs` em `lib/core/widgets/` para suportar distribuição uniforme (`expand: true`) e rolagem horizontal segura quando os itens excederem a largura disponível, verificando com teste de widget em viewport `390x844` que 4 opções longas não geram `RenderFlex` overflow e que 3 opções com `expand: true` ocupam 100% da cápsula.
- [x] 1.2 Revisar/padronizar helper de formatação decimal percentual `pt_BR` (vírgula decimal, ex.: `1,14%`, `8,85%`, `0,8%`) em `lib/core/utils/app_formatters.dart` e validar com testes unitários cobrindo valores positivos, negativos e menores que 1%.

## 2. Raio-X do Ativo (`Meus Ativos`)

- [x] 2.1 Corrigir o cabeçalho do ativo em `lib/features/assets/presentation/widgets/security_raiox_pane.dart` envolvendo a coluna de metadados em `Expanded` para eliminar o overflow de `75px`, e adaptar a célula `Preço médio vs Atual` no mobile para exibir ambos os valores sem truncamento (`...`), verificando com teste de widget em `390x844` sem exceção de overflow.
- [x] 2.2 Garantir `CrossAxisAlignment.stretch` no empilhamento vertical dos cards `Preço Teto (Bazin)` e `Valor Patrimonial / Graham` no mobile e padronizar `YoC`/`DY` com vírgula `pt_BR`, verificando largura igualada e formatação via teste de widget.
- [x] 2.3 Remover o `FloatingActionButton.extended` (`+ Lançar em <TICKER>`) de `lib/features/assets/presentation/pages/assets_page.dart`, garantindo que `+ Lançar` no cabeçalho e `+` na AppBar continuem funcionais e que o último item do Checklist Fundamentalista fique 100% visível (verificado em teste de widget).

## 3. Explorar Ativos (Comparador) e Simulador FIRE

- [x] 3.1 Remover o wrapper `SingleChildScrollView` + `SizedBox(width: 680)` ao redor de `buildMatrixTable()` quando `isMobile == true` em `lib/features/explore_fire_tax/presentation/pages/explore_page.dart`, ajustando os cards mobile para exibir 2 a 4 ativos sem recorte nas bordas esquerda/direita, verificando com teste de widget em `390x844`.
- [x] 3.2 Aplicar `expand: true` no `CntSegmentedTabs` (`Conserv. | Base | Otimista`) e `SliderThemeData(padding: EdgeInsets.zero)` nos 4 sliders de `Parâmetros da Simulação` em `lib/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart`, validando ausência de espaço vazio residual e alinhamento horizontal em teste de widget.

## 4. Proventos e Extrato

- [x] 4.1 Refatorar o topo de `lib/features/dividends/presentation/pages/dividends_ledger_page.dart` no mobile (`< 768px`) para exibir os 4 KPIs principais em grade `2x2` compacta (com vírgula `pt_BR` em `YoC`, `DY` e `FIRE`) seguida do bloco `Provisionados (separados)` em largura total, verificando renderização sem overflow em `390x844`.
- [x] 4.2 Substituir o `Wrap` dos cards de fluxo (`Aportes & Compras`, `Retiradas & Vendas`, `Fluxo Líquido`) na aba `Extrato & Fluxos` por layout `2+1` em largura total no mobile (e linha única `Expanded` em `>= 768px`), verificando com teste de widget em `390x844` e `1280x800`.

## 5. Mercado ao Vivo

- [x] 5.1 Corrigir `_buildFallbackCandles` em `lib/features/market_news/data/repositories/live_market_repository_impl.dart` para usar preços base realistas por símbolo de referência (`IFIX` ~`3348`, `IBOV`/`^BVSP`, `^GSPC`, `BTC`, `USDBRL`) e amplitude proporcional ao preço, validando com teste unitário que o fallback de `IFIX` permanece na faixa de ~3.348 pontos (nunca `47`).
- [x] 5.2 Ajustar a barra de timeframes e tipo de gráfico em `lib/features/market_news/presentation/pages/live_market_page.dart` no mobile (`< 768px`) para eliminar o corte abrupto de `Cand...`, verificando renderização limpa em `390x844`.

## 6. Risco e Metas

- [x] 6.1 Habilitar rolagem/layout overflow-safe no `CntSegmentedTabs` do `Simulador de Estresse (Stress Test)` em `lib/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart` para eliminar o overflow de `49px` no mobile, validando com teste de widget em `390x844`.
- [x] 6.2 Atualizar a `Matriz de Correlação entre Classes` para usar rótulos curtos legíveis no mobile (`Ações`, `FIIs`, `EUA`, `Tesouro`, `RF`, `Prev.`) com rolagem horizontal segura sem truncamentos, verificando em teste de widget.
- [x] 6.3 Reorganizar cada item do `Rebalanceamento (Diagrama do Cerrado)` no mobile para colocar o slider de nota em linha dedicada com `padding: EdgeInsets.zero` e diferenciar visualmente o botão `+ Aportar` entre ativos com aporte sugerido e ativos acima do peso alvo, verificando em teste de widget.

## 7. Visão Geral (`PortfolioOverview`)

- [x] 7.1 Reposicionar a badge de categoria acima do título (ou na linha de metadados) nos itens de `Últimas Notícias e Fatos Relevantes` no mobile em `lib/features/portfolio/presentation/widgets/overview_sections.dart` para alinhar 100% dos títulos na mesma margem esquerda, verificando em teste de widget.
- [x] 7.2 Compactar os controles do cabeçalho de `Evolução Patrimonial` (`Rebalancear`, `Patrimônio | Retorno %`, `3M | 6M | 12M | Tudo`) no mobile (`< 768px`) nos temas `Obsidian Dark` e `Editorial Light` e verificar espaçamento dos rótulos do eixo X em teste de widget.

## 8. Verificação Integrada

- [x] 8.1 Executar `flutter analyze` (zero erros e zero warnings) e `flutter test` (100% dos testes passando) garantindo ausência de regressões nos 3 breakpoints (`< 768px`, `768px–1199px`, `>= 1200px`).

## Workflow follow-up

- Após implementação e revisão visual no emulador/dispositivo, arquivar a change `mobile-ux-layout-and-data-polish` via `/openspec-archive-change`.
