# Capability: Shell, Navegação Responsiva e Design System

## Purpose
Define a estrutura de navegação em 9 seções organizadas em 3 grupos, o comportamento responsivo simultâneo para Android, iOS e Web (incluindo telas >1440px), o sistema de temas (`Obsidian Dark` e `Editorial Light`), privacidade inline e busca global.

## Requirements

### Requirement: Navegação em 9 Seções e 3 Grupos
The system MUST organize all primary destinations into 3 semantic groups totaling 9 sections:
- **Carteira**: `visao-geral` (Visão Geral), `ativos` (Meus Ativos), `proventos` (Proventos e Extrato), `risco` (Risco e Metas).
- **Mercado e Notícias**: `mercado` (Mercado ao Vivo), `noticias` (Notícias e Focus), `explorar` (Explorar Ativos).
- **Planejamento**: `fire` (Simulador FIRE), `ir` (Imposto de Renda).

#### Scenario: Adaptação de navegação por breakpoint
- GIVEN the user opens the app on a viewport width `< 768px` (Android/iOS mobile)
- WHEN the main shell renders
- THEN it MUST display a bottom navigation bar with 4 primary destinations (`Início`, `Ativos`, `Proventos`, `Mercado`) plus a `Mais` bottom sheet listing the remaining 5 sections and quick actions
- AND the bottom navigation bar and the `Mais` bottom sheet MUST respect system navigation bar safe-area insets (including Android 3-button and gesture edge-to-edge bars) so no tab or quick action is obscured behind the OS footer
- AND all interactive targets MUST have a minimum touch area of `44x44dp`.

#### Scenario: Navegação em telas Tablet e Desktop Wide
- GIVEN the viewport width is between `768px` and `1199px`
- WHEN the shell renders
- THEN it MUST render a collapsible `NavigationRail`
- AND WHEN the viewport width is `>= 1200px`
- THEN it MUST render a persistent left sidebar grouped by the 3 semantic categories, expanding content fluidly to full available width on viewports `> 1440px`.

### Requirement: Sistema de Temas e Tipografia Tabular
The system MUST consume colors, typography, radii, chrome, and elevation strictly from `openspec/contracts/design-tokens.json`, supporting instant switching between the default sober graphite dark theme and the warm paper light theme, with Flutter as the visual source of truth and device-adaptive typography.

#### Scenario: Alinhamento numérico tabular obrigatório
- GIVEN any monetary balance, share price, percentage delta, yield, or table column is rendered
- WHEN typography styles are applied
- THEN the widget MUST enforce tabular numerals (`FontFeature.tabularFigures()`) to prevent horizontal jitter during live quote updates.

#### Scenario: Escala tipográfica adaptativa no mobile
- GIVEN the app renders on a mobile viewport (`< 768px`)
- WHEN body text, secondary metadata, labels, KPI subtitles, list subtitles, header title, or bottom-bar labels are displayed
- THEN the system MUST apply the mobile typography profile defined in `openspec/contracts/design-tokens.json` ensuring body text `>= 16px`, interactive labels `>= 14px`, readable secondary metadata `>= 14px`, header title `>= 20px`, bottom-bar labels `>= 13px`, and KPI values `>= 24px` (reserving `11px` exclusively for compact chart axes)
- AND all monetary values, percentages, prices, and numeric columns MUST preserve `FontFeature.tabularFigures()`.
- AND header, bottom bar, and KPI values MUST use that profile rather than smaller hardcoded sizes.

#### Scenario: Escala tipográfica editorial no desktop
- GIVEN the app renders on a viewport `>= 768px`
- WHEN page title, section title, body, labels, and KPI values are displayed
- THEN page title MUST be `>= 22px`, section title `>= 16px`, body `>= 15px`, labels `>= 13px`, and KPI values `>= 28px`

#### Scenario: Contraste de controles interativos no tema escuro
- GIVEN the active theme is the sober graphite dark theme
- WHEN a toggle switch is in the OFF state or a primary action button is disabled
- THEN the inactive track/border MUST remain clearly distinguishable against the card surface
- AND disabled save/submit actions SHOULD indicate why they are disabled (e.g., sum of target allocations != 100%).

#### Scenario: Profundidade de elevação única e zero cápsulas excessivas
- GIVEN a dashboard or detail screen renders data panels
- WHEN composing cards and metadata
- THEN panels MUST use single-elevation separation (no nested cards inside cards), zero Material 3 generic ripples/pills on segmented controls, and semantic status labels without pill-bloat.

### Requirement: Privacidade Inline Seletiva
The system MUST allow toggling monetary privacy (`isMasked`) from the header and persisting `startMasked` in user preferences. Com privacidade ativa, a UI MUST mascarar também pesos da carteira, `Rent.` da posição, YoY de renda recebida, percentual FIRE, células do heatmap, custo de Bens e Direitos, aportes e metas em reais. Preço, P/L, P/VP, DY público, variação do dia, Ibovespa e Focus MUST permanecer visíveis.

#### Scenario: Mascaramento apenas de valores pessoais
- GIVEN `isMasked` is `true`
- WHEN the user views any screen
- THEN personal balances, quantities, invested totals, received dividends, and DARF amounts MUST be masked (e.g., `R$ •••`)
- AND public market metrics (share price, P/L, P/VP, DY, Ibovespa, Boletim Focus) MUST remain 100% visible.
- AND pesos, `Rent.`, heatmap e valores pessoais de FIRE, IR e aporte também ficam mascarados

### Requirement: Higiene de Scroll e Overlays
Modals, drawers, search palettes, and bottom sheets MUST release scroll locks cleanly upon dismissal without freezing vertical page scrolling on mobile or desktop, and MUST respect bottom safe-area insets on Android and iOS.

#### Scenario: Retorno de foco e scroll após fechar overlay
- GIVEN the user opens Quick Search, Quick Composer, or Import/Export modal
- WHEN the user dismisses the overlay via button, backdrop tap, or Escape/back navigation
- THEN the underlying page MUST immediately recover normal vertical scrolling.

#### Scenario: Bottom sheets sem corte pela barra do sistema no mobile
- GIVEN the user opens any bottom sheet (`Mais seções`, `Conta, Nuvem & Preferências`, `Lançamento Rápido`, `Importar/Exportar`, `Previdência / Produtos customizados`) on Android or iOS
- WHEN the sheet is rendered or scrolled to the end
- THEN the sheet MUST cover or sit cleanly above system navigation insets so the last interactive row is 100% visible and tappable
- AND dismissing the sheet MUST immediately restore vertical scrolling on the underlying page.

### Requirement: Cabeçalhos de Seção Responsivos
Section cards containing a title/subtitle and trailing controls (tabs, filters, or action buttons) MUST adapt their header layout by breakpoint without collapsing the title into a narrow vertical column.

#### Scenario: Empilhamento automático de cabeçalho no mobile
- GIVEN a section card renders on a viewport `< 768px` with trailing controls (e.g., segmented tabs, action buttons, or dynamically revealed `Resetar` / `Salvar` buttons)
- WHEN the card lays out its header
- THEN the title and subtitle MUST occupy the full available card width on top, with the trailing controls stacked cleanly below (wrapping or scrolling horizontally as needed)
- AND no section title or subtitle MUST ever wrap into single-character vertical lines.

### Requirement: Formatação pt-BR Unificada
All user-facing numeric values, currencies, percentages, multiples, index points, dates, and pluralized counts MUST follow consistent Brazilian Portuguese (`pt_BR`) formatting rules across every screen.

#### Scenario: Consistência numérica e de datas em toda a interface
- GIVEN any screen displays percentages, multiples, BRL amounts, index points, or dates
- WHEN values are formatted for display
- THEN decimal numbers MUST use comma as decimal separator (e.g., `15,2%`, `-0,02`, `1,03x`), BRL amounts MUST use prefix `R$` (e.g., `R$ 5,70`, never `5.70R$`), dates in lists and forms MUST display `dd/MM/yyyy` (with a native date picker in forms rather than raw `YYYY-MM-DD` text), and counts MUST use grammatically correct singular/plural forms (never `1 alerta(s)` or `1 cotas/ações`).

### Requirement: Theme-Calibrated Chart Color Palette
The design system SHALL provide distinct chart color palettes for the sober graphite dark theme and the warm paper light theme, harmonized with the violet brand identity and preserving accessible contrast on both dark and paper surfaces.

#### Scenario: User switches between Dark and Light themes while viewing charts
- **WHEN** the user toggles the application theme between sober graphite dark and warm paper light
- **THEN** asset class charts and benchmark series render using the active theme's calibrated palette with clear contrast against the card background

### Requirement: Reactive Theme Inside Right Drawer and Bottom Sheet
Drawers and mobile bottom sheets opened via the shared right-drawer helper SHALL resolve theme tokens inside their inner builder context so live theme changes immediately repaint both the sheet container and its children.

#### Scenario: Toggling theme inside the Account and Preferences sheet
- **WHEN** the user toggles between Dark and Light theme while the Account and Preferences bottom sheet or drawer is open
- **THEN** the sheet background, header text, borders, and inner cards all switch themes together without mixed dark/light artifacts

### Requirement: Editorial Slider Control
Numeric range inputs in forms and simulators SHALL use a refined slim slider control with a 3px track, compact thumb, subtle visual feedback without cluttered division dots, and haptic selection feedback on mobile.

#### Scenario: Adjusting simulation parameters in the FIRE simulator
- **WHEN** the user drags a parameter slider in the FIRE simulator
- **THEN** the control renders with the slim editorial track and thumb, updates the displayed formatted value smoothly, and triggers subtle selection haptics on mobile

### Requirement: User-Friendly Product Copy in Navigation and Cloud Status
User-facing labels SHALL replace internal infrastructure jargon and overly long labels with concise product terminology: "Outros Ativos" instead of "Previdência / Produtos Customizados", and "Conexão & Nuvem" ("Cotações e IA" / "Carteira na Nuvem") instead of "Infraestrutura & Sincronização" ("Backend Cloud Run API" / "Banco Firestore Nomeado").

#### Scenario: Opening the Account and Preferences menu or quick actions
- **WHEN** the user opens the Account and Preferences sheet or the portfolio quick actions
- **THEN** the UI displays "Outros Ativos" and "Conexão & Nuvem" with "Cotações e IA" and "Carteira na Nuvem" status rows

### Requirement: Equal-Height Side-by-Side Card Rows Across Platform
Whenever two or more cards are arranged side by side in the same horizontal row on any screen (tablet, desktop, web, or mobile 2-column grids), all sibling cards in that row SHALL stretch to match the height of the tallest card in the row.

#### Scenario: Viewing multi-card rows on Desktop or Web Overview
- **WHEN** the user views side-by-side card rows such as Portfolio Evolution + Risk Health, Top Gainers/Losers + Top 5 Positions, Market Pulse + Latest News, or the 3-card FIRE/Dividends/Alerts strip
- **THEN** every card in the same horizontal row shares the exact same top and bottom edges matching the tallest sibling without uneven gaps

#### Scenario: Viewing multi-card rows across secondary screens
- **WHEN** the user navigates to Dividends, Risk & Cerrado, FIRE Simulator, News & Focus, or Explore on wide viewports
- **THEN** all side-by-side section and KPI cards align evenly in height per row without layout exceptions

### Requirement: Controles de paginação no design system
O design system MUST fornecer o pager desktop/web e o gatilho de lazy load mobile usados por `list-pagination`. Os controles MUST usar tipografia tabular menor que o texto de tabela, alvos de toque `>= 44x44dp` e os tokens visuais vigentes, sem `SegmentedButton` ou `FilterChip` genéricos do Material 3. O pager MUST mostrar uma janela de páginas numeradas e o seletor de quantidade por página.

#### Scenario: Pager acessível no tema claro e escuro
- **WHEN** o pager renderiza na identidade vigente
- **THEN** página atual, total, páginas numeradas e botões anterior/próxima permanecem legíveis e com contraste suficiente
- **AND** o botão da extremidade fica desabilitado na primeira e na última página
- **AND** a fonte do pager é menor que a fonte dos valores de tabela

### Requirement: Linguagem visual dos gráficos analíticos
Gráficos analíticos de série contínua (patrimônio, retorno vs benchmarks, Focus, FIRE e equivalentes) MUST usar área preenchida com degradê na série principal, tooltip editorial alinhado à esquerda com data e valores da coluna, e hover magnético no eixo X. Sparklines MUST manter traço compacto, com preenchimento sutil da mesma cor da variação.

#### Scenario: Tooltip editorial na Evolução Patrimonial
- **GIVEN** o gráfico de Evolução Patrimonial no modo Patrimônio ou Retorno %
- **WHEN** o usuário passa o cursor ou arrasta sobre um ponto
- **THEN** o tooltip mostra a data e os valores daquela coluna alinhados à esquerda
- **AND** a série principal permanece preenchida com degradê, inclusive no modo Retorno %

#### Scenario: Gráfico de barras preserva leitura
- **GIVEN** um gráfico de barras de proventos, DRE ou fluxo B3
- **WHEN** o usuário inspeciona uma barra
- **THEN** o tooltip mostra o rótulo do período e os valores das séries daquela coluna, alinhados à esquerda

### Requirement: Flutter lidera a identidade visual
O app Flutter MUST ser a fonte da identidade visual. Cores, tipografia, raios, chrome e estados de acessibilidade MUST ser publicados em `openspec/contracts/design-tokens.json` a partir dessa identidade. O protótipo web MUST NOT ditar mais a paleta nem a escala tipográfica do app.

#### Scenario: Token visual nasce no Flutter
- **WHEN** a identidade visual do produto muda
- **THEN** o app Flutter e o `design-tokens.json` refletem os mesmos valores
- **AND** o splash, o preloader e o chrome usam esses tokens

### Requirement: Temas grafite sóbrio e papel quente
O sistema MUST oferecer tema escuro grafite sóbrio (padrão) e tema claro em papel quente. O roxo MUST permanecer como marca: BrandMark, CTA, seleção, foco e série principal dos gráficos. Superfícies de conteúdo MUST NOT ser lavadas de violeta.

#### Scenario: Tema escuro sóbrio
- **WHEN** o tema escuro está ativo
- **THEN** canvas, surface, card e elevated usam grafite quase neutro
- **AND** o roxo aparece só como acento, CTA, seleção, foco ou série principal

#### Scenario: Tema claro em papel quente
- **WHEN** o tema claro está ativo
- **THEN** o canvas usa papel quente e os cards usam superfície de folha
- **AND** texto principal usa tinta escura e o CTA de conteúdo usa o roxo do tema claro

### Requirement: Chrome grafite no tema claro
No tema claro, sidebar, header e bottom bar MUST usar chrome grafite com texto, muted, acento e borda próprios. Conteúdo, drawers, command bar e sheets MUST permanecer em papel. O CTA `Lançar` no chrome MUST usar o roxo de CTA do tema escuro para separar-se do grafite.

#### Scenario: Desktop claro com lombada e header grafite
- **GIVEN** viewport `>= 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** sidebar e header usam chrome grafite com texto claro
- **AND** a área de conteúdo permanece em papel quente

#### Scenario: Mobile claro emoldurado
- **GIVEN** viewport `< 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** header e bottom bar usam chrome grafite
- **AND** o sheet `Mais` e os demais overlays de conteúdo permanecem em papel

### Requirement: Piso de acessibilidade independente do menu
Com todas as preferências de acessibilidade no default, a interface MUST cumprir contraste WCAG AA para texto, alvo mínimo `44x44dp`, foco visível, rótulos semânticos nos controles e respeito à escala de texto, alto contraste e reduzir movimento do sistema. Texto de UI MUST NOT usar `11px`, reservado a eixos compactos de gráfico. Controles do header e o fechar do sheet `Mais` MUST medir pelo menos `44x44dp`.

#### Scenario: Layout em 200 por cento de texto
- **GIVEN** a escala efetiva de texto em `200%`
- **WHEN** o usuário navega shell, listas, KPIs e formulários
- **THEN** títulos, valores e ações permanecem visíveis e acionáveis, sem corte que impeça o uso

#### Scenario: Leitor de tela nos controles do shell
- **WHEN** um leitor de tela percorre header, navegação e menu da conta
- **THEN** cada controle expõe nome acessível e estado (selecionado, expandido ou desabilitado)

#### Scenario: Header e Mais com alvo de 44
- **GIVEN** o shell no tema vigente
- **WHEN** o header e o sheet `Mais` renderizam
- **THEN** os botões do header e o fechar do sheet têm pelo menos `44x44dp`

### Requirement: Preferências de acessibilidade no menu do usuário
O menu `Conta, Nuvem & Preferências` MUST oferecer tamanho de texto (`100`, `115`, `130`, `150`, `200`), alto contraste, reduzir movimento e densidade (`confortavel`, `compacta`), além de tema e privacidade. A escala efetiva de texto MUST ser o máximo entre a escala do sistema e a escolha do menu. Reduzir movimento MUST valer se o menu ou o sistema pedirem. Alto contraste MUST modificar o tema ativo, sem criar um terceiro tema.

#### Scenario: Menu completo no desktop e no mobile
- **WHEN** o usuário abre `Conta, Nuvem & Preferências`
- **THEN** vê tema, privacidade, tamanho de texto, alto contraste, reduzir movimento e densidade
- **AND** no mobile o mesmo conjunto aparece a partir de `Mais` e `Conta e Nuvem`

#### Scenario: Alto contraste reforça o tema ativo
- **GIVEN** tema claro em papel quente
- **WHEN** o usuário liga alto contraste
- **THEN** muted, bordas e foco ficam mais fortes sobre o mesmo papel e o mesmo chrome grafite

#### Scenario: Densidade compacta preserva alvo de toque
- **GIVEN** densidade `compacta`
- **WHEN** listas e cards renderizam
- **THEN** padding e altura de linha diminuem
- **AND** alvos interativos permanecem com pelo menos `44x44dp`

### Requirement: Catálogo isolado do Design System
O produto MUST ter um catálogo isolado da identidade visual, executável sem login, Firebase ou Cloud Run. A primeira leva MUST cobrir foundations, primitivos, patterns, gráficos, shell, overlays, as 9 seções, login e admin, já na identidade nova, nos dois temas e nos viewports de referência.

#### Scenario: Catálogo abre no look novo
- **WHEN** o catálogo é aberto
- **THEN** tokens, chrome, tipografia e componentes aparecem na identidade grafite/papel
- **AND** cada seção principal tem estados vazio, populado e de privacidade com dados fictícios

### Requirement: Chrome sem linhas de separação no header
O header e a faixa da marca na sidebar MUST NOT desenhar linha de borda entre o chrome e o conteúdo, nem sob a marca.

#### Scenario: Header no tema claro
- **GIVEN** viewport desktop e tema claro
- **WHEN** o shell renderiza
- **THEN** o header grafite encontra o conteúdo sem linha horizontal
- **AND** a faixa da marca na sidebar também fica sem essa linha

### Requirement: Carregamento e skeleton em requisição pendente
Quando uma superfície espera a primeira resposta de rede e ainda não tem dado daquele recorte, a UI MUST mostrar skeleton ou o componente de carregamento do design system. Um spinner solto MUST NOT ser o único estado de espera dessas superfícies. Atualizar um recorte já carregado MUST preservar o dado visível e sinalizar o carregamento.

#### Scenario: Primeira carga de uma lista
- **GIVEN** o usuário abre uma tela cuja lista ainda não retornou
- **WHEN** a requisição está pendente
- **THEN** a tela mostra skeleton no lugar da lista
- **AND** o conteúdo anterior de outro recorte não aparece sob o título novo

### Requirement: Recalcular carteira no menu do usuário
O menu do usuário (`Conta, Nuvem & Preferências`) MUST oferecer a ação `Recalcular carteira` para a sessão autenticada. A ação MUST chamar `POST /api/v1/portfolio/reconcile` da carteira corrente e MUST permanecer distinta de `Forçar sincronização de cotações`.

#### Scenario: Investidor recalcula pelo menu do usuário
- **GIVEN** uma sessão autenticada com carteira carregada
- **WHEN** o usuário abre o menu da conta e aciona `Recalcular carteira`
- **THEN** o app dispara a reconciliação da própria carteira, atualiza o snapshot consolidado e mantém `Forçar sincronização de cotações` como ação separada

#### Scenario: Menu do usuário no mobile chega ao Recalcular
- **GIVEN** o app em viewport `< 768px`
- **WHEN** o usuário abre `Mais` e depois `Conta e Nuvem`
- **THEN** o sheet `Conta, Nuvem & Preferências` exibe `Recalcular carteira` visível e acionável

### Requirement: Botões do pager com largura intrínseca
Cada botão de página, seta e quantidade do pager MUST manter a largura do próprio controle e o alvo mínimo `44x44dp`. O dígito ou o ícone MUST ficar centralizado só dentro desse botão. O botão MUST NOT esticar até a largura da lista.

#### Scenario: Botões numerados compactos
- **GIVEN** o pager desktop com várias páginas numeradas
- **WHEN** os controles renderizam numa lista larga
- **THEN** cada número ocupa um botão compacto de pelo menos `44x44dp`
- **AND** os botões ficam lado a lado na faixa do pager
- **AND** nenhum número aparece sozinho numa barra da largura inteira da lista

### Requirement: Copy vigente e nomes semânticos únicos
A interface MUST usar a identidade grafite sóbrio e papel quente. Conta, command bar e login MUST NOT dizer `Modo Visitante`, `Obsidian Dark` ou `Editorial Light`. Cada controle MUST expor um único nome acessível, sem repetir o mesmo rótulo no leitor de tela.

#### Scenario: Conta autenticada sem modo visitante
- **GIVEN** uma sessão autenticada
- **WHEN** o usuário abre o menu da conta ou a command bar
- **THEN** o nome da conta é o da sessão
- **AND** os temas antigos não aparecem como opção ou legenda

#### Scenario: Busca do header com um nome só
- **WHEN** um leitor de tela foca a busca do header
- **THEN** o controle anuncia um único nome
- **AND** não repete `Buscar ativo ou seção` duas vezes

### Requirement: Contrato visual dos controles de consulta
Os controles SHALL preservar alinhamento e alvos de interação nos dois temas.

#### Scenario: Resultados ordenáveis
- **WHEN** a tabela muda ordenação ou vira cartão
- **THEN** o botão, o foco e o fundo selecionado ocupam a largura da coluna com ao menos 48 dp de altura, seta e título têm respiro, Ações alinha com os comandos, o indicador ativo permanece identificável e a paginação continua operável

#### Scenario: Limpeza em lista rolada
- **WHEN** a pessoa aplica filtros e limpa aos 80 ms ou toca aos 315 ms no alvo observado aos 285 ms
- **THEN** um toque restaura a contagem sem perder filtros. O alvo varia menos de 1 dp e rótulos e ajuda não se sobrepõem

### Requirement: Carregamento contextual por superfície
Cada variante aprovada SHALL refletir a geometria do conteúdo e respeitar redução de movimento.

#### Scenario: Primeira carga
- **WHEN** a seção ainda não tem dados
- **THEN** título e controles permanecem disponíveis, há um anúncio de carga e a variante sem movimento não anima

#### Scenario: Skeleton oficial
- **WHEN** Explorar Ativos, Meus Ativos, Proventos e Extrato, Notícias ou Calendário aguarda a primeira resposta
- **THEN** a tela usa a variante de CntAreaSkeleton disponível em Feedback, com dois pulsos em 4,8 segundos e versão estática para redução de movimento

#### Scenario: Atualização
- **WHEN** o mesmo recorte já possui conteúdo
- **THEN** os dados permanecem visíveis com indicação de atualização e a transição para erro ou vazio encerra o skeleton

### Requirement: Cobertura do catálogo financeiro
O Widgetbook SHALL permitir inspeção de controles, entradas, seleção, gráficos, cartões, navegação, feedback e painéis com dados sintéticos.

#### Scenario: Densidade compacta
- **WHEN** o catálogo alterna paleta, escala e largura
- **THEN** seleção, foco e máscara continuam legíveis, alvos de ação têm ao menos 44 dp e a barra de busca reserva 48 dp

#### Scenario: Biblioteca de componentes do roadmap 2.2
- **WHEN** o catálogo padrão é aberto
- **THEN** Fundamentos, Ações, Formulários, Dados financeiros, Visualização, Navegação, Feedback e Sobreposições têm entradas próprias em português
- **AND** Busca e filtros reúne cinco áreas, Feedback reúne os cinco skeletons oficiais e telas históricas exigem a opção CATALOG_LEGACY
- **AND** trocar de exemplo restaura seu estado inicial e o tema e a largura escolhidos se aplicam aos painéis

#### Scenario: Exemplos operáveis
- **WHEN** a pessoa altera opções, informa data, cancela um diálogo, troca de página ou tenta recuperar uma consulta
- **THEN** a prévia reflete a ação sem gravação e o erro do campo de data desaparece após seleção válida

### Requirement: Cobertura visual da biblioteca
O Widgetbook SHALL apresentar os oito grupos em mobile e desktop nos temas claro e escuro.

#### Scenario: Comparação por exemplo
- **WHEN** a matriz é gerada
- **THEN** cada exemplo dos oito grupos possui quatro capturas e acesso ao respectivo cenário interativo.

### Requirement: Integridade e exploração dos gráficos
A visualização SHALL preservar dados, datas, lacunas e privacidade em todas as formas de consulta.

#### Scenario: Ampliação e consulta
- **WHEN** a pessoa amplia uma série cartesiana com mais de seis pontos e navega entre períodos
- **THEN** a escala vertical permanece estável, a seleção corresponde à data original e a lista apresenta os mesmos valores respeitando a máscara ativa.

#### Scenario: Dados incompletos
- **WHEN** há observações ausentes, posições zeradas ou histórico insuficiente
- **THEN** a linha preserva lacunas, a rosca omite fatias sem participação e o minigráfico sem histórico suficiente exibe travessão.

#### Scenario: Comparação entre exercícios
- **WHEN** a carteira fornece dois exercícios para comparação
- **THEN** as legendas usam os anos recebidos.

### Requirement: Recuperação por superfície
A tela SHALL distinguir uma falha de um resultado vazio e oferecer nova tentativa.

#### Scenario: Atualização falha
- **WHEN** uma atualização falha após uma consulta bem-sucedida
- **THEN** o conteúdo anterior permanece visível com aviso e nova tentativa
- **AND** falhas das manchetes e do calendário são independentes

### Requirement: Raios semânticos
O tema SHALL publicar raios no contrato visual e no Widgetbook.

#### Scenario: Alternância dos temas
- **WHEN** a pessoa troca de tema
- **THEN** elementos compactos, controles, painéis, cartões e diálogos preservam raios de 6, 8, 10, 14 e 18 dp respectivamente e a folha arredonda apenas o topo
