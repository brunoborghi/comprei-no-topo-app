# Capability: Shell, Navegação Responsiva e Design System

## Purpose
Define a estrutura de navegação em 9 seções organizadas em 3 grupos, o comportamento responsivo simultâneo para Android, iOS e Web (incluindo telas >1440px), o sistema de temas (`Obsidian Dark` e `Editorial Light`), privacidade inline e busca global.

## Requirements

### Requirement: Navegação em 9 Seções e 3 Grupos
The system MUST organize the 12 investor destinations into 3 groups, with sentence-case labels and unchanged public routes:
- **Carteira**: Visão geral, Meus ativos, Proventos, Extrato, Risco e metas, Pendências.
- **Mercado e notícias**: Mercado, Panorama de mercado, Explorar ativos.
- **Planejamento**: Simulador FIRE, Travessia, Imposto de Renda.

Administration MUST appear only for authorized accounts.

#### Scenario: Adaptação de navegação por breakpoint
- GIVEN the user opens the app on a viewport width `< 768px` (Android/iOS mobile)
- WHEN the main shell renders
- THEN it MUST display a bottom navigation bar with 4 primary destinations (`Início`, `Ativos`, `Proventos`, `Mercado`) plus a `Mais` bottom sheet listing the remaining sections and quick actions
- AND the bottom navigation bar and the `Mais` bottom sheet MUST respect system navigation bar safe-area insets (including Android 3-button and gesture edge-to-edge bars) so no tab or quick action is obscured behind the OS footer
- AND all interactive targets MUST have a minimum touch area of `44x44dp`.

#### Scenario: Navegação em telas Tablet e Desktop Wide
- GIVEN the viewport width is between `768px` and `1199px`
- WHEN the shell renders
- THEN it MUST render a collapsible `NavigationRail`
- AND WHEN the viewport width is `>= 1200px`
- THEN it MUST render a persistent left sidebar grouped by the 3 semantic categories, expanding content fluidly to full available width on viewports `> 1440px`.

#### Scenario: Nome antigo na busca
- **WHEN** a pessoa busca por `Independência financeira` ou `Notícias`
- **THEN** a busca encontra o destino com o nome atual e a rota existente

#### Scenario: Título no celular
- **GIVEN** uma largura menor que `768px` e texto a 100%
- **WHEN** a pessoa abre Panorama de mercado
- **THEN** o cabeçalho usa o nome curto `Panorama` em uma linha
- **AND** a rota continua `/noticias`

### Requirement: Sistema de Temas e Tipografia Tabular
The system MUST consume colors, typography, radii, spacing, stroke, motion, chrome, and elevation strictly from `openspec/contracts/design-tokens.json`, supporting instant switching between the default sober graphite dark theme and the neutral light theme, with Flutter as the visual source of truth and device-adaptive typography.

#### Scenario: Alinhamento numérico tabular obrigatório
- GIVEN any monetary balance, share price, percentage delta, yield, or table column is rendered
- WHEN typography styles are applied
- THEN the widget MUST enforce tabular numerals (`FontFeature.tabularFigures()`) to prevent horizontal jitter during live quote updates.

#### Scenario: Escala tipográfica adaptativa no mobile
- GIVEN the app renders on a mobile viewport (`< 768px`)
- WHEN body text, secondary metadata, labels, KPI subtitles, list subtitles, header title, or bottom-bar labels are displayed
- THEN the system MUST apply the mobile typography profile defined in `openspec/contracts/design-tokens.json` ensuring body text `>= 16px`, interactive labels `>= 14px`, readable secondary metadata `>= 13px`, header title `>= 20px`, bottom-bar labels `>= 13px`, KPI values `>= 22px`, and the hero amount `>= 34px` (reserving `11px` exclusively for compact chart axes)
- AND all monetary values, percentages, prices, and numeric columns MUST preserve `FontFeature.tabularFigures()`.
- AND header, bottom bar, and KPI values MUST use that profile rather than smaller hardcoded sizes.

#### Scenario: Escala tipográfica editorial no desktop
- GIVEN the app renders on a viewport `>= 768px`
- WHEN page title, section title, body, labels, and KPI values are displayed
- THEN page title MUST be `>= 24px`, section title `>= 17px`, body `>= 15px`, labels `>= 13px`, KPI values `>= 26px`, and the hero amount `>= 44px`

#### Scenario: Contraste de controles interativos no tema escuro
- GIVEN the active theme is the sober graphite dark theme
- WHEN a toggle switch is in the OFF state or a primary action button is disabled
- THEN the inactive track/border MUST reach `3:1` against the card surface
- AND disabled save/submit actions SHOULD indicate why they are disabled (e.g., sum of target allocations != 100%).

#### Scenario: Profundidade de elevação única e zero cápsulas excessivas
- GIVEN a dashboard or detail screen renders data panels
- WHEN composing cards and metadata
- THEN panels MUST use single-elevation separation, a nested panel MUST use the inset surface without its own border, and controls MUST NOT use Material 3 generic ripples or pills.

### Requirement: Privacidade Inline Seletiva
The system MUST allow toggling monetary privacy (`isMasked`) from the header and persisting `startMasked` in user preferences. Com privacidade ativa, a UI MUST mascarar apenas dinheiro e quantidade da pessoa. Percentuais, meses de pagamento e métricas públicas MUST permanecer visíveis. A exceção é a proporção que revele uma quantidade.

#### Scenario: Mascaramento apenas de valores pessoais
- **GIVEN** `isMasked` é `true`
- **WHEN** o usuário abre qualquer tela
- **THEN** saldos, custos, preço médio, resultados em reais, proventos recebidos e previstos, valores de Bens e Direitos, DARF, aportes, metas em reais, cotas e quantidades aparecem mascarados, como `R$ •••••`
- **AND** preço, P/L, P/VP, DY público, variação do dia, Ibovespa e Focus continuam visíveis

#### Scenario: Percentual continua visível
- **GIVEN** `isMasked` é `true`
- **WHEN** o usuário abre Meus ativos, o Raio-X, Risco e metas ou Proventos
- **THEN** peso, variação, resultado e rentabilidade em percentual, proventos sobre o custo, comparação de proventos entre anos, percentual da independência, meta, desvio da meta, correlação e meses de pagamento aparecem com o valor real
- **AND** nenhum valor em reais ou quantidade da carteira aparece ao lado deles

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
The design system SHALL provide distinct chart color palettes for the sober graphite dark theme and the neutral light theme, generated in a perceptual color space, harmonized with the violet brand identity and reaching `3:1` against the card surface in both themes.

#### Scenario: User switches between Dark and Light themes while viewing charts
- **WHEN** the user toggles the application theme
- **THEN** asset class charts and benchmark series render using the active theme's calibrated palette with clear contrast against the card background

#### Scenario: Gráfico do Mercado
- **WHEN** o tema muda com o gráfico do Mercado aberto
- **THEN** fundo, grade, texto, alta e baixa do gráfico acompanham os tokens do tema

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
Gráficos analíticos de série contínua MUST usar área com degradê na série principal, grade horizontal contínua e discreta, tooltip em camada flutuante alinhado à esquerda e leitura magnética no eixo X. Barras MUST usar cor cheia. Minigráficos MUST manter traço compacto, com preenchimento sutil da cor da variação. A entrada animada MUST ocorrer uma vez por montagem.

#### Scenario: Tooltip editorial na Evolução Patrimonial
- **GIVEN** o gráfico de Evolução Patrimonial no modo Patrimônio ou Retorno %
- **WHEN** o usuário passa o cursor ou arrasta sobre um ponto
- **THEN** o tooltip mostra a data, os valores daquela coluna alinhados à esquerda e a variação desde o início do período
- **AND** a série principal permanece preenchida com degradê, inclusive no modo Retorno %

#### Scenario: Gráfico de barras preserva leitura
- **GIVEN** um gráfico de barras de proventos, DRE ou fluxo B3
- **WHEN** o usuário inspeciona uma barra
- **THEN** o tooltip mostra o rótulo do período e os valores das séries daquela coluna, alinhados à esquerda
- **AND** as demais barras ficam esmaecidas

#### Scenario: Rótulo no fim da série
- **GIVEN** um gráfico de linha com espaço à direita
- **WHEN** o gráfico é exibido sem valores ocultos
- **THEN** cada série mostra o último valor ao lado do último ponto, sem sobreposição

#### Scenario: Atualização de dados
- **GIVEN** um gráfico já exibido
- **WHEN** os dados mudam
- **THEN** o gráfico redesenha sem animação

#### Scenario: Carregamento
- **WHEN** os dados de um gráfico ainda não chegaram
- **THEN** o espaço mostra um esqueleto com a forma do tipo de gráfico

### Requirement: Flutter lidera a identidade visual
O app Flutter MUST ser a fonte da identidade visual. Cores, tipografia, raios, chrome e estados de acessibilidade MUST ser publicados em `openspec/contracts/design-tokens.json` a partir dessa identidade. O protótipo web MUST NOT ditar mais a paleta nem a escala tipográfica do app.

#### Scenario: Token visual nasce no Flutter
- **WHEN** a identidade visual do produto muda
- **THEN** o app Flutter e o `design-tokens.json` refletem os mesmos valores
- **AND** o splash, o preloader e o chrome usam esses tokens

### Requirement: Chrome grafite no tema claro
No tema claro, sidebar e bottom bar MUST usar o chrome claro publicado no contrato visual, um degrau mais escuro que o canvas, com texto, muted, acento e borda próprios. O header MUST usar a superfície do canvas nos dois temas. Conteúdo, drawers, command bar e sheets MUST permanecer nas superfícies claras do tema. O CTA `Registrar` MUST usar o roxo de CTA do tema ativo. O painel da marca na tela de entrada MUST permanecer grafite nos dois temas.

#### Scenario: Desktop claro com lombada e header grafite
- **GIVEN** viewport `>= 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** a sidebar usa o chrome claro com texto escuro e o header usa a superfície do canvas
- **AND** a área de conteúdo permanece no canvas claro, separada da sidebar pela diferença de tom

#### Scenario: Mobile claro emoldurado
- **GIVEN** viewport `< 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** a bottom bar usa o chrome claro e o header usa a superfície do canvas
- **AND** o sheet `Mais` e os demais overlays de conteúdo permanecem nas superfícies claras do tema

#### Scenario: Painel da marca na entrada
- **WHEN** a tela de entrada é exibida no tema claro ou no escuro
- **THEN** o painel da marca com a ilustração do alfinete permanece grafite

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
- **AND** no mobile o mesmo conjunto aparece a partir de `Mais` e `Conta e preferências`

#### Scenario: Alto contraste reforça o tema ativo
- **GIVEN** tema claro neutro
- **WHEN** o usuário liga alto contraste
- **THEN** texto de apoio, bordas e foco ficam mais fortes sobre o mesmo canvas e a mesma moldura clara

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
- **THEN** o header usa a cor do canvas e encontra o conteúdo sem linha horizontal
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
A interface MUST usar a identidade grafite sóbrio e o tema claro neutro. Conta, command bar e login MUST NOT dizer `Modo Visitante`, `Obsidian Dark` ou `Editorial Light`. Cada controle MUST expor um único nome acessível, sem repetir o mesmo rótulo no leitor de tela.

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
- **THEN** selos, controles, painéis, cartões e camadas flutuantes preservam raios de 4, 10, 12, 16 e 24 dp respectivamente e a folha arredonda apenas o topo

### Requirement: Elementos de assinatura
O sistema MUST usar a gramática de `CntPinChart` como identidade: alfinete para compra, nível do topo tracejado e ponto de chegada, com os usos do contrato visual. O logotipo MUST seguir o mesmo desenho, com as cores do tema, e MUST NOT ter moldura nem gradiente. O sistema MUST NOT usar grafismo de curvas de nível.

#### Scenario: Fim da série principal
- **WHEN** um gráfico de linha mostra a série principal
- **THEN** o último ponto usa o ponto de chegada
- **AND** nenhuma outra série usa esse marcador

#### Scenario: Maior valor do patrimônio
- **GIVEN** o gráfico de evolução do patrimônio com mais de um ponto
- **WHEN** o gráfico é exibido
- **THEN** o maior valor da série recebe o nível do topo tracejado e o rótulo "Topo", com valor e mês
- **AND** com valores ocultos a marca permanece e o valor some

#### Scenario: Tela sem dados
- **WHEN** uma superfície mostra vazio ou falha
- **THEN** um recorte da ilustração do alfinete acompanha o texto
- **AND** a arte não fica atrás de número nem de tabela

#### Scenario: Logotipo
- **WHEN** `CntBrandMark` aparece em qualquer tamanho
- **THEN** a linha sobe, o alfinete marca a compra no topo, a linha cai e termina acima do topo antigo
- **AND** a linha usa `primary` e o alfinete usa `pin`, sem moldura e sem gradiente

### Requirement: Tipografia em duas vozes
Títulos de página, de painel e de seção, o valor principal de cada tela e os títulos de vazio e de entrada MUST usar a fonte de display publicada no contrato visual. Todo o restante MUST usar IBM Plex Sans. A fonte de display MUST NOT aparecer em tabela, eixo, botão, campo, selo ou texto menor que `16px`.

#### Scenario: Um valor em destaque por tela
- **WHEN** uma tela mostra vários indicadores
- **THEN** no máximo um usa a fonte de display
- **AND** os demais usam IBM Plex Sans tabular

#### Scenario: Algarismos do valor em destaque
- **WHEN** um valor usa a fonte de display
- **THEN** os algarismos são alinhados e tabulares
- **AND** a largura do valor não muda quando um dígito muda

#### Scenario: Fonte embarcada
- **WHEN** o app inicia sem rede
- **THEN** a fonte de display é carregada do pacote
- **AND** nenhuma fonte é buscada em tempo de execução

### Requirement: Valor monetário com hierarquia interna
Valores monetários de destaque e de indicador MUST mostrar o símbolo da moeda e os centavos em tamanho e contraste menores que a parte inteira. O leitor de tela MUST anunciar o valor completo. A máscara de valores MUST continuar valendo.

#### Scenario: Patrimônio na Visão geral
- **WHEN** o patrimônio é `R$ 184.213,56`
- **THEN** `184.213` domina e `R$` e `,56` aparecem reduzidos, na mesma linha de base
- **AND** o leitor de tela anuncia o valor inteiro uma vez

### Requirement: Variação com segundo sinal
Toda variação positiva ou negativa MUST trazer sinal e seta além da cor. Variação zero ou ausente MUST usar cor neutra.

#### Scenario: Tema em tons de cinza
- **WHEN** a tela é vista sem cor
- **THEN** ganho e perda continuam distinguíveis pelo sinal e pela seta

### Requirement: Escalas de espaço, traço e movimento
O tema MUST publicar escalas de espaço, traço, duração e curva. Widgets de funcionalidades MUST NOT escrever tamanho de fonte, raio, duração ou cor literal. Com a preferência de movimento reduzido ativa, no app ou no sistema, toda transição MUST ser imediata, inclusive as que vêm de componentes da plataforma.

#### Scenario: Literal novo em uma funcionalidade
- **WHEN** um widget de `lib/features` acrescenta `fontSize:`, `Radius.circular(`, `Duration(milliseconds:` ou `Color(0x` literal
- **THEN** a verificação de design falha

#### Scenario: Movimento reduzido
- **GIVEN** a preferência de movimento reduzido ativa
- **WHEN** qualquer transição do design system ocorre
- **THEN** a mudança é imediata

#### Scenario: Página empilhada com movimento reduzido
- **GIVEN** a preferência de movimento reduzido ativa só no app
- **WHEN** uma página é empilhada sobre outra
- **THEN** a página nova aparece sem transição

#### Scenario: Calendário, tooltip e botão com movimento reduzido
- **GIVEN** a preferência de movimento reduzido ativa só no app
- **WHEN** o calendário abre, um tooltip aparece ou um botão recebe o ponteiro
- **THEN** a mudança é imediata

### Requirement: Profundidade restrita a camadas flutuantes
Cards, seções, tabelas e a moldura MUST manter elevação zero e borda de `1px`. Tooltip de gráfico, menus, avisos, painel lateral, diálogos, folha inferior, calendário e barra de comandos MUST usar um dos dois níveis de profundidade publicados. O sistema MUST NOT usar desfoque de fundo.

#### Scenario: Painel lateral no tema escuro
- **WHEN** o painel lateral abre no tema escuro
- **THEN** ele usa a superfície de camada, a borda forte e o realce superior
- **AND** o conteúdo atrás recebe o véu publicado

#### Scenario: Card de conteúdo
- **WHEN** um card ou seção é exibido
- **THEN** ele não tem sombra em nenhum tema

### Requirement: Cor de dados distinguível
As cores de classe de ativo MUST seguir uma ordem fixa, cobrir todas as classes exibidas e manter contraste mínimo de `3:1` sobre a superfície do card nos dois temas. Verde e rosa MUST ficar reservados a ganho e perda. Mapas de intensidade, de desvio e de resultado MUST usar as escalas publicadas.

#### Scenario: Classe sem cor própria
- **WHEN** uma classe exibida não tem cor no contrato
- **THEN** a verificação de paleta falha

#### Scenario: Correlação
- **WHEN** a matriz de correlação é exibida
- **THEN** as células usam a escala divergente sem julgamento, com o número em cada célula

#### Scenario: Valor estimado em barras
- **WHEN** um gráfico de barras mistura valores confirmados e estimados
- **THEN** o estimado usa hachura sobre a cor da série

### Requirement: Regressão visual automatizada
Cada componente e gráfico do catálogo MUST ter imagem de referência nos temas escuro e claro. Alto contraste, densidade compacta, valores ocultos e texto a 200% MUST ter teste de renderização. O contrato visual publicado MUST ser gerado do tema e comparado em teste.

#### Scenario: Mudança de token
- **WHEN** um valor de token muda
- **THEN** o teste de imagem aponta os componentes afetados
- **AND** o teste de publicação falha até o contrato ser atualizado

### Requirement: Item ativo da navegação
O item ativo da barra lateral MUST usar fundo suave, texto principal e uma marca lateral na cor da marca, sem preenchimento cheio. O item ativo da barra inferior MUST mostrar um traço na cor da marca acima do ícone. As duas marcas MUST deslizar até o novo item, e trocar de lugar sem animação com o movimento reduzido. A ação de registrar MUST ser o único controle em roxo cheio na moldura.

#### Scenario: Barra lateral
- **GIVEN** viewport `>= 768px`
- **WHEN** o shell renderiza em qualquer tema
- **THEN** o item ativo se distingue por fundo suave e marca lateral
- **AND** nenhum item de navegação usa roxo cheio

#### Scenario: Barra lateral recolhida é lembrada
- **GIVEN** viewport `>= 1200px` e a barra lateral recolhida pela pessoa
- **WHEN** o app abre de novo no mesmo aparelho
- **THEN** a barra lateral abre recolhida

#### Scenario: Barra inferior
- **GIVEN** viewport `< 768px`
- **WHEN** o shell renderiza
- **THEN** o item ativo mostra um traço na cor da marca acima do ícone

### Requirement: Botão e campo como componentes do sistema

O sistema SHALL oferecer botão e campo de texto como componentes próprios, com tamanhos nomeados e estado de espera, e as telas SHALL usá-los no lugar dos widgets do Material chamados diretamente.

#### Scenario: Ação em andamento

- **GIVEN** um botão cuja ação leva tempo
- **WHEN** a ação começa
- **THEN** o botão mostra o indicador de espera, mantém a largura e não aceita novo toque

#### Scenario: Novo widget do Material em uma tela

- **GIVEN** uma alteração que acrescenta um botão ou campo do Material em `lib/features`
- **WHEN** o verificador de design roda
- **THEN** ele falha e aponta o arquivo

### Requirement: Foco com um só desenho

Todo controle SHALL desenhar o foco por teclado com o mesmo anel: 2 px, afastado 2 px do controle, na cor de foco do tema.

#### Scenario: Navegação por teclado entre controles diferentes

- **GIVEN** uma tela com botão, campo, aba, chip e linha de tabela
- **WHEN** o usuário percorre os controles com Tab
- **THEN** cada um mostra o mesmo anel, sem corte pelo contêiner

### Requirement: Estados desenhados por região

Toda região com dado remoto SHALL ter desenhados os estados de carga, atualização, vazio, falha, dado antigo, parcial, valores ocultos e sem conexão, ocupando a mesma área do conteúdo. O dado antigo SHALL informar de quando é. Com valores ocultos, a região SHALL manter a estrutura e trocar cada valor em dinheiro ou quantidade por uma máscara, sem substituir o bloco por uma frase nem escondê-lo, exceto onde o próprio texto é o dado sensível.

#### Scenario: Falha não se parece com vazio

- **GIVEN** uma lista cuja consulta falhou
- **WHEN** a região é exibida
- **THEN** ela mostra a falha com a ação de tentar de novo, e não a mensagem de lista vazia

#### Scenario: Ocultar valores não desloca a tela

- **GIVEN** uma tela com valores visíveis
- **WHEN** o usuário oculta os valores
- **THEN** cada valor é trocado por uma máscara da mesma largura e nenhum elemento muda de posição

#### Scenario: Bloco sem dinheiro continua visível

- **GIVEN** um bloco que só mostra percentuais, textos ou dados públicos de mercado
- **WHEN** o usuário oculta os valores
- **THEN** o bloco continua visível, com o mesmo conteúdo

#### Scenario: Dado antigo com a hora

- **GIVEN** uma região que mostra o último dado disponível depois de uma falha
- **WHEN** a região é exibida
- **THEN** ela informa a data e a hora do dado

#### Scenario: Atualização não apaga o conteúdo

- **GIVEN** uma região com dado na tela
- **WHEN** uma nova consulta começa
- **THEN** o dado anterior continua visível, com um sinal discreto de atualização

### Requirement: Padrões repetidos vêm do sistema

Barra de progresso, sanfona, linha de rótulo e valor, selo, contador, legenda, cartão de cotação, vazio e aviso com ação SHALL existir como componentes compartilhados, e as telas SHALL NOT manter versões próprias.

#### Scenario: Barra de progresso em duas telas

- **GIVEN** o progresso da independência financeira e o peso de uma classe em Meus ativos
- **WHEN** as duas telas são exibidas
- **THEN** as barras têm a mesma altura, o mesmo raio e o mesmo trilho

### Requirement: Catálogo cobre todo componente

Todo componente público de `lib/core/widgets` SHALL ter página no catálogo com os estados lado a lado e imagem de referência.

#### Scenario: Componente sem página

- **GIVEN** um componente novo sem página no catálogo
- **WHEN** o verificador de cobertura roda
- **THEN** ele falha e nomeia o componente

### Requirement: Lente de leitura
O app MUST oferecer a preferência de visão das análises, Técnica ou Fundamentos, guardada no aparelho e trocável no cabeçalho das telas que a usam, em Conta e na barra de comandos. Os valores gravados MUST continuar os mesmos, `price` e `business`.

#### Scenario: Preferência mantida
- **GIVEN** a visão Técnica escolhida
- **WHEN** o app é reaberto
- **THEN** as telas abrem na visão Técnica

#### Scenario: Preferência gravada antes da troca de nome
- **GIVEN** um aparelho com o valor `price` gravado
- **WHEN** o app é aberto
- **THEN** a visão ativa é a Técnica

### Requirement: Resposta em frase
Os gráficos de topo, rentabilidade contra índices, rentabilidade mensal, risco e retorno, atribuição de resultado, proventos por ação, resultados da empresa, Magic Number, correlação e projeção MUST ter, no rótulo de acessibilidade, uma frase gerada dos mesmos dados do desenho, sem recomendação de investimento e com forma própria para valores ocultos. O aviso de dados insuficientes MUST aparecer sempre na tela.

#### Scenario: Dados insuficientes
- **GIVEN** um gráfico sem dados suficientes para o cálculo
- **WHEN** ele é exibido
- **THEN** a frase diz o que falta
- **AND** nenhum número estimado é mostrado

### Requirement: Numerais de precisão
Valores negativos MUST usar o sinal de menos tipográfico. Setas de variação MUST ser desenhadas, não escritas como caractere. Valores ocultos MUST usar uma máscara de largura fixa por papel tipográfico, que não revele a ordem de grandeza.

#### Scenario: Variação negativa
- **WHEN** uma variação negativa é exibida
- **THEN** o texto usa o sinal de menos tipográfico
- **AND** a seta é um desenho, legível com a fonte do app

### Requirement: Tabela em modo bancada
A partir de 1200 px, Meus ativos MUST oferecer o modo chamado "Tabela" na interface: linhas de 36 px, cabeçalho e totais sempre à vista, rolagem só na vertical e navegação por teclado. Atalhos de uma tecla MUST NOT agir com um campo de texto em foco. A busca global MUST encontrar o modo por "Tabela" e por "Bancada".

#### Scenario: Navegar pelo teclado
- **GIVEN** a tabela aberta com uma linha em foco
- **WHEN** a pessoa pressiona Enter
- **THEN** o Raio-X do ativo da linha abre

#### Scenario: Altura da linha
- **WHEN** a Tabela é exibida
- **THEN** cada linha tem 36 px, com pelo menos 8 px entre o realce e o conteúdo acima e abaixo

### Requirement: Temas grafite sóbrio e claro neutro
O sistema MUST oferecer tema escuro grafite sóbrio (padrão) e tema claro neutro. O roxo MUST permanecer como marca: BrandMark, ação principal, seleção, foco e série principal dos gráficos. Superfícies de conteúdo MUST NOT ser lavadas de violeta, exceto na página Travessia e no cabeçalho do app sobre ela. Cada tema MUST publicar três níveis de texto e quatro forças de borda.

#### Scenario: Tema escuro sóbrio
- **WHEN** o tema escuro está ativo
- **THEN** canvas, surface, card, elevated e a superfície de camada usam grafite quase neutro, do mais escuro ao mais claro
- **AND** a moldura é mais escura que o canvas
- **AND** fora da Travessia, o roxo aparece só como acento, ação, seleção, foco ou série principal

#### Scenario: Tema claro neutro
- **WHEN** o tema claro está ativo
- **THEN** o card é branco sobre um canvas levemente tingido, e elevated usa cinza claro
- **AND** texto principal usa tinta escura e a ação de conteúdo usa o roxo do tema claro

#### Scenario: Contraste do texto
- **WHEN** qualquer nível de texto é exibido sobre canvas, card ou superfície de camada
- **THEN** o contraste é de pelo menos `4.5:1`

### Requirement: Termos de mercado nos rótulos
O rótulo de cada indicador MUST ser o termo ou a sigla usual do mercado, como Dividend Yield, P/L, Volatilidade e VaR, desde que corresponda ao cálculo feito. A descrição leiga MUST ficar na ajuda do termo e MUST continuar aceita pela busca global. Quando o termo de mercado não corresponde ao cálculo, o rótulo MUST continuar sendo o descritivo. Títulos de bloco MUST ser substantivos curtos, sem pergunta nem frase.

#### Scenario: Descrição leiga na ajuda
- **WHEN** a pessoa abre a ajuda de "Yield on Cost"
- **THEN** a explicação aparece em linguagem comum
- **AND** a ajuda informa que o termo também é chamado de "Rendimento sobre o custo"

#### Scenario: Busca pelo nome antigo e pelo novo
- **WHEN** a pessoa busca por "Oscilação anual" ou por "Volatilidade"
- **THEN** o resultado leva ao destino em que o indicador aparece

#### Scenario: Termo que não corresponde ao cálculo
- **GIVEN** a distância do topo do patrimônio, medida sobre o saldo com aportes e retiradas
- **WHEN** o indicador é exibido
- **THEN** o rótulo é "Distância do topo", e não "Drawdown"

### Requirement: Leitura dos gráficos opcional
A frase de um gráfico MUST aparecer na tela só com a preferência "Mostrar leitura dos gráficos", em Conta, guardada no aparelho e desligada por padrão. Sem a frase, o gráfico MUST NOT reservar o espaço dela. A contagem de meses positivos, o pior mês e a faixa central dos meses MUST ficar na tela como indicadores, com o mesmo valor da frase, seja qual for a preferência.

#### Scenario: Leitura desligada
- **GIVEN** a preferência "Mostrar leitura dos gráficos" desligada
- **WHEN** um gráfico com dados suficientes é exibido
- **THEN** a frase não aparece na tela nem ocupa espaço
- **AND** o leitor de tela a anuncia

#### Scenario: Indicadores mensais sem a frase
- **GIVEN** a preferência desligada e um ativo com 12 meses fechados ou mais
- **WHEN** a rentabilidade mensal e a distribuição de retornos são exibidas
- **THEN** "Meses positivos", "Pior mês" e "Faixa central (50%)" aparecem com rótulo e valor
- **AND** continuam visíveis com valores ocultos

#### Scenario: Indicadores mensais sem dado
- **WHEN** não há mês fechado, ou há menos de 12 para a faixa central
- **THEN** o indicador correspondente não aparece

#### Scenario: Leitura ligada
- **WHEN** a pessoa liga "Mostrar leitura dos gráficos" em Conta
- **THEN** a frase passa a aparecer nos gráficos
- **AND** a escolha continua valendo ao reabrir o app

### Requirement: Tom descontraído opcional
Os textos bem-humorados da marca MUST vir desligados por padrão e MUST ser ligados por uma preferência do aparelho, em Conta. A escolha já gravada no aparelho MUST ser mantida.

#### Scenario: Aparelho sem escolha
- **GIVEN** um aparelho sem preferência de tom gravada
- **WHEN** a carteira chega a um novo topo
- **THEN** o texto traz só o fato

#### Scenario: Escolha anterior
- **GIVEN** um aparelho com o tom descontraído ligado pela pessoa
- **WHEN** o app é atualizado
- **THEN** o tom continua ligado

### Requirement: Apresentação financeira compartilhada
O Design System SHALL conservar disponibilidade, unidade, base e privacidade de uma métrica em todas as apresentações.

#### Scenario: DS01 máscara seletiva
- **WHEN** uma posição pessoal e uma cotação pública aparecem no mesmo painel com a máscara ativa
- **THEN** o valor privado e seu sinal não aparecem em texto, dicas ou semântica e a cotação pública continua disponível

#### Scenario: DS02 ordenação estável
- **WHEN** a tabela ordenada com valores negativos válidos, zeros e ausências muda para cartões
- **THEN** os mesmos itens mantêm ordem numérica e ausências no fim, com a métrica de ordenação identificada

#### Scenario: DS02 retorno ao conjunto
- **WHEN** o usuário retorna do detalhe de uma linha existente
- **THEN** a consulta, a ordenação e o item de referência são preservados

### Requirement: Estados de consulta e ação
Os componentes SHALL distinguir espera, ausência confirmada, falha, dado anterior e resultado de escrita.

#### Scenario: DS03 atualização do mesmo recorte
- **WHEN** a atualização falha e há resposta anterior válida da mesma sessão e filtro
- **THEN** o conteúdo continua identificado como anterior e uma ação de recuperação permanece disponível

#### Scenario: DS03 mudança de conta
- **WHEN** a conta é trocada com requisição pendente
- **THEN** o conteúdo e os anúncios da conta anterior não aparecem na nova sessão

#### Scenario: DS05 envio incerto
- **WHEN** uma tentativa fica sem resposta conclusiva
- **THEN** o componente não anuncia sucesso, não repete a ação e orienta a conferir o extrato

### Requirement: Seleção e superfícies adaptativas
Os controles SHALL conservar indicação de seleção, área interativa e saída acessível em todas as densidades.

#### Scenario: DS04 seleção em grafite
- **WHEN** um seletor exclusivo recebe foco e a pessoa altera a opção por teclado
- **THEN** seleção e foco são distinguíveis, a opção é anunciada e a identificação independe da cor de fundo

#### Scenario: DS05 alvo em densidade compacta
- **WHEN** um botão de ação é usado por toque em uma linha compacta
- **THEN** o alvo medido tem ao menos 44 por 44 unidades lógicas sem se sobrepor a outro controle

#### Scenario: DS06 painel com teclado
- **WHEN** um formulário é aberto em largura de 320 com teclado virtual e texto ampliado
- **THEN** erro, fechamento e confirmação são alcançáveis e o fechamento devolve foco à origem

### Requirement: Catálogo de regressões de componentes
O catálogo local SHALL reproduzir sem produção os estados críticos dos componentes financeiros.

#### Scenario: Cobertura isolada de temas e escalas
- **WHEN** a equipe abre o catálogo de componentes
- **THEN** consegue reproduzir dados ausentes, zero, falha, máscara e escrita incerta nos temas grafite sóbrio e claro neutro e nas respectivas variantes de alto contraste com os cinco passos de texto do produto

### Requirement: Busca e filtros responsivos
O aplicativo SHALL compartilhar a barra de busca e filtros entre Explorar Ativos, Meus Ativos, Proventos e Extrato, Notícias e Calendário, preservando os critérios específicos de cada consulta.

#### Scenario: Espaçamento de rótulos e ajuda
- **WHEN** o painel está aberto em 390 ou 1200 dp, no tema claro neutro ou grafite sóbrio
- **THEN** reservar 10 dp entre o título do grupo e suas opções, 8 dp entre linhas de opções, 20 dp entre grupos empilhados ou 32 dp entre colunas e 32 dp para o divisor antes das ações
- **AND** no Calendário a explicação dos eventos macroeconômicos ocupa linha própria abaixo da seleção de carteira, com altura de linha de 1,5 e sem sobreposição

#### Scenario: Consulta independente
- **WHEN** a pessoa digita, confirma com Enter ou limpa o campo
- **THEN** atualizar a busca após 300 ms de pausa ou imediatamente na confirmação e limpeza, mantendo os critérios aplicados
- **AND** limpar os filtros preserva o texto e remove todos os critérios, incluindo o mês do extrato e a restrição de carteira no calendário

#### Scenario: Alterações em lote
- **WHEN** a pessoa modifica um filtro ou redefine as opções no painel
- **THEN** a lista mantém os critérios anteriores até Aplicar filtros, Cancelar descarta o rascunho e remover uma etiqueta altera apenas o critério correspondente
- **AND** no Calendário a restrição de carteira mantém eventos sem ticker compatíveis com a categoria selecionada

#### Scenario: Homologação com sessão real
- **WHEN** a equipe valida a versão candidata autenticada nas cinco telas, em 390 e 1200 dp e nos dois temas
- **THEN** registrar por combinação a visibilidade de texto e ações, o resultado de aplicar, cancelar e limpar, e distinguir falha, bloqueio, aprovação e ausência de execução sem expor dados pessoais

#### Scenario: Navegação e densidade na aplicação completa
- **WHEN** a aplicação autenticada oferece as abas de Notícias, Extrato ou Explorar em largura inferior a 768 dp
- **THEN** as abas ficam em uma linha, rolam na horizontal quando não cabem e a aba ativa permanece identificável
- **AND** a barra reserva 48 dp para busca e abertura dos filtros, e os botões do painel mantêm pelo menos 44 dp de altura independentemente da densidade do navegador
- **AND** com 840 dp úteis no Buscador e escala padrão, a consulta é apresentada em tabela mesmo com a navegação lateral aberta

#### Scenario: Lista longa dentro de uma página móvel
- **WHEN** uma lista sem rolagem própria ocupa a altura dos itens e a página externa ainda não chegou ao fim do lote
- **THEN** os próximos lotes não são anexados apenas porque o marcador está dentro da lista interna
- **AND** o próximo lote é solicitado quando o marcador chega até 80 dp do limite inferior da área visível da página e uma nova chave de filtro reinicia no primeiro lote

#### Scenario: Limpar busca durante a atualização dos resultados
- **WHEN** o usuário limpa a consulta antes dos 300 ms ou toca na posição do botão logo após a transição para zero resultados
- **THEN** um único toque remove a consulta, cancela qualquer busca pendente e restaura os resultados com os filtros aplicados
- **AND** o centro do botão se desloca menos de 1 dp durante a transição para a lista vazia em 390 e 1200 dp nos dois temas
- **AND** limpar a consulta libera a altura reservada pela região de resultados

### Requirement: Estados independentes da conta
A interface SHALL separar autenticação, permissão, disponibilidade da API, leitura da carteira e horário das cotações.

#### Scenario: Abertura e recuperação
- **WHEN** a sessão, a carteira ou o catálogo aguardam a primeira leitura
- **THEN** o skeleton oficial identifica o conteúdo pendente e os dados disponíveis permanecem visíveis nas atualizações
- **AND** indisponibilidade da API e falha de leitura da carteira oferecem tentativas separadas

#### Scenario: Identidade e preferências
- **WHEN** a pessoa ativa privacidade
- **THEN** painel e barra lateral ocultam nome e avatar e o painel oculta o e-mail
- **AND** tema, densidade e demais controles continuam disponíveis

#### Scenario: Administração da carteira
- **WHEN** o cadastro recebe taxa inválida ou está sendo salvo
- **THEN** o envio fica bloqueado e os campos só são limpos após a inclusão confirmada
- **WHEN** a carteira está em leitura, com erro ou com lançamento pendente ou incerto
- **THEN** a exclusão fica bloqueada e o backup retornado anteriormente continua disponível na sessão

### Requirement: Busca transversal com retorno à origem
A busca SHALL diferenciar a posição da carteira de uma consulta ao catálogo de mercado.

#### Scenario: Mesmo código nos dois contextos
- **WHEN** a consulta corresponde a uma posição da carteira
- **THEN** oferecer Minha posição para abrir o Raio-X e Buscar no mercado para consultar Explorar Ativos com o código preenchido
- **AND** ao voltar de cada destino manter a tela original, o modo de apresentação, os filtros e a posição de rolagem

#### Scenario: Código ausente da carteira
- **WHEN** uma consulta não vazia não corresponde a nenhuma posição
- **THEN** oferecer consulta de mercado sem inventar posição ou afirmar que o catálogo contém o código antes da resposta

### Requirement: Busca global com destinos distintos
A busca SHALL diferenciar posição pessoal, ativo de mercado e ação contextual.

#### Scenario: Atalho por plataforma
- **WHEN** a busca abre por toque, Ctrl+K no Windows ou Command+K no macOS
- **THEN** a legenda corresponde à plataforma, os destinos são explícitos e Escape devolve o foco à origem

#### Scenario: Sigla e autorização
- **WHEN** a pessoa busca IR ou o nome de uma seção
- **THEN** uma seção autorizada com nome ou sigla exatos precede correspondências parciais e Administração só aparece para administradores autenticados sem bloqueio

#### Scenario: Entrada direta e contextual
- **WHEN** a pessoa abre /noticias?tab=calendario ou busca calendario sem acento
- **THEN** o link abre a agenda e o comando permite voltar à origem sem descartar filtros

### Requirement: Descoberta de preferências e retorno
O shell SHALL preservar a tarefa de origem e oferecer acesso a tema, conta e preferências.

#### Scenario: Mais com texto ampliado
- **WHEN** a pessoa abre Mais a 200% em perfil comum ou administrativo
- **THEN** as opções permitidas continuam alcançáveis, o fechamento é visível e o retorno restaura a posição

#### Scenario: Calendário pelo feed
- **WHEN** a pessoa abre um evento sem data e retorna
- **THEN** o calendário é descoberto sem rolagem lateral obrigatória, a ausência é indicada e o item de origem continua visível

#### Scenario: Persistência de preferências
- **WHEN** a pessoa autenticada muda o tema em Mais, Conta ou pela busca e depois ajusta o texto
- **THEN** a próxima sincronização conserva o tema escolhido e a nova escala

### Requirement: Qualificação de acesso multimodal
As jornadas SHALL ser operáveis por toque, teclado e leitor de tela.

#### Scenario: Auditoria por plataforma
- **WHEN** a interface alterna tema, teclado virtual, zoom, foco e escala de 200%
- **THEN** conteúdo essencial reflui, foco segue ordem lógica, contraste é medido e TalkBack e VoiceOver anunciam nomes e estados sem duplicação

#### Scenario: Privacidade
- **WHEN** o modo de ocultação é ativado
- **THEN** valores pessoais ficam ocultos também na semântica, dicas e conteúdo de apoio. Indicadores públicos continuam disponíveis

#### Scenario: Saída pelo teclado sem contornar uma gravação
- **WHEN** a pessoa pressiona Escape em Arquivos ou Lançamento
- **THEN** o painel atual permite retornar quando livre, preserva bloqueios durante gravação e não envia dados por causa do atalho

#### Scenario: Navegação com foco visível
- **WHEN** a pessoa percorre o cabeçalho nos dois temas
- **THEN** a busca tem um único nome, o foco contrasta pelo menos 3 para 1 com o controle e a marca lateral identifica a Visão Geral

#### Scenario: Prévia do lançamento em largura estreita
- **WHEN** o ativo tem uma cotação disponível e o espaço não comporta nome, valor e ação
- **THEN** a prévia se reorganiza em linhas com a ação Usar alcançável sem cortar a cotação

### Requirement: Vocabulário único de indicadores
Os textos de indicadores MUST vir de um catálogo central com o termo de mercado como nome, forma curta, nome leigo e explicação. O mesmo conceito MUST ter o mesmo nome em todas as telas. O nome leigo e o técnico MUST continuar acessíveis na ajuda e na busca global.

#### Scenario: Mesmo conceito em duas telas
- **WHEN** a pessoa vê a diversificação na Visão geral e em Risco e metas
- **THEN** o nome, a leitura em palavras e a explicação são iguais

#### Scenario: Busca pelo termo técnico
- **WHEN** a pessoa busca por `HHI`, `Sharpe` ou `FIRE`
- **THEN** o resultado leva ao destino em que o indicador aparece

### Requirement: Ajuda no contexto
Cada indicador do catálogo que não seja autoexplicativo MUST oferecer ajuda ao lado do rótulo, com o que é, como ler e em que se baseia. A ajuda MUST funcionar por toque, mouse e teclado e MUST NOT sair da tela atual.

#### Scenario: Ajuda no celular
- **GIVEN** uma largura menor que `768px`
- **WHEN** a pessoa toca na ajuda de um indicador
- **THEN** uma folha inferior mostra a explicação e os outros nomes do termo
- **AND** ao fechar, a rolagem e o foco voltam à posição anterior

#### Scenario: Ajuda por teclado
- **WHEN** o foco chega à ajuda e a pessoa pressiona Enter e depois Esc
- **THEN** a explicação abre, fecha e devolve o foco ao mesmo controle

### Requirement: Mensagens de falha compreensíveis
Toda falha exibida MUST dizer o que aconteceu e o que fazer. A interface MUST NOT exibir código HTTP, texto bruto do servidor ou nomes de infraestrutura, como Firestore, backend, token e allowlist.

#### Scenario: Erro inesperado do servidor
- **GIVEN** a API responde com falha e texto técnico
- **WHEN** a tela apresenta o erro
- **THEN** a pessoa vê uma mensagem do catálogo com a ação de recuperação
- **AND** o código permanece disponível somente para diagnóstico

#### Scenario: Conta sem acesso
- **WHEN** a conta Google não está autorizada
- **THEN** a tela informa que a conta não tem acesso, sem citar a lista do servidor

### Requirement: Estado único por superfície
Cada superfície MUST apresentar um só estado entre carregando, vazio, parcial, desatualizado, falha e pronto. Um estado sem dado MUST substituir os indicadores que dependem dele. Dado ausente MUST NOT aparecer como zero.

#### Scenario: Carteira vazia
- **GIVEN** uma leitura concluída sem posições
- **WHEN** a pessoa abre Proventos ou Risco e metas
- **THEN** a tela explica o vazio e oferece o próximo passo
- **AND** nenhum indicador aparece com zero

#### Scenario: Falha de leitura sem duplicidade
- **WHEN** a leitura da carteira falha
- **THEN** a mensagem aparece uma vez, na superfície afetada
- **AND** nenhum aviso flutuante cobre os controles da tela

### Requirement: Meses e números em português
Eixos, seletores e tabelas MUST exibir meses como `dez/2026`. Câmbio e percentuais exibidos MUST usar vírgula decimal.

#### Scenario: Gráfico mensal
- **WHEN** o gráfico de patrimônio mostra fevereiro de 2025
- **THEN** o eixo e o seletor exibem `fev/2025`, sem o formato `2025-02`

### Requirement: Uma ação, um nome
O registro de movimentações MUST usar `Registrar` em toda a interface e identificar o tipo quando ele for conhecido.

#### Scenario: Registro a partir de um ativo
- **WHEN** a pessoa escolhe registrar uma compra no Raio-X, em Explorar ou no Tesouro
- **THEN** o botão de origem, o título do formulário e a confirmação usam `Registrar compra`

### Requirement: Cor com significado estável
Cores positivas e negativas MUST indicar ganho e perda acompanhadas de sinal. Volatilidade, Sharpe e Beta MUST usar a cor de texto principal.

#### Scenario: Indicador comparado sem julgamento
- **WHEN** Sharpe ou Beta são exibidos na Visão geral e em Risco e metas
- **THEN** o valor usa a cor de texto principal

### Requirement: Abas legíveis em qualquer largura
Abas de conteúdo MUST permanecer em uma linha com texto a 100% e rolar horizontalmente quando não couberem. A partir de `768px`, MUST ficar alinhadas à esquerda.

#### Scenario: Três abas no celular
- **GIVEN** uma largura de `390px` e texto a 100%
- **WHEN** o Raio-X mostra três abas
- **THEN** elas ocupam uma única linha

### Requirement: Largura total da área útil
O conteúdo de toda tela MUST ocupar a largura inteira da área útil, da margem esquerda à margem direita, em qualquer largura de janela. A área útil é a janela menos a moldura. Nenhuma tela MUST limitar o conteúdo a uma largura máxima fixa. Aviso, ajuda, nota, explicação e frase de abertura MUST usar a largura toda da área que os contém. Só a leitura longa, de vários parágrafos, MUST parar na largura de leitura do tema (`readingMax`): análise e resumo da IA, carta, tese e resumo de notícia. Lista de caminhos, linha de marco e formulário de coluna única também param nela. Uma lista de rótulo e valor MUST alinhar os valores à mesma borda do cabeçalho que a abre. Diálogos, folhas, o painel lateral direito e os estados de vazio MUST manter os tamanhos atuais.

#### Scenario: Janela de 2560 com a barra lateral aberta
- **WHEN** uma tela é exibida numa janela de 2560 px com a barra lateral de 252 px
- **THEN** o conteúdo vai de 32 px depois da barra até 32 px antes da borda direita
- **AND** não há faixa vazia entre o último bloco e a margem direita

#### Scenario: Barra lateral recolhida
- **WHEN** a pessoa recolhe a barra lateral numa janela de 1920 px
- **THEN** o conteúdo passa a ocupar os 176 px liberados
- **AND** nenhum bloco perde o estado que tinha

#### Scenario: Aviso ou ajuda em tela larga
- **WHEN** um aviso, uma nota ou um texto de ajuda que cabe em uma linha é exibido numa área de 2244 px
- **THEN** ele ocupa uma linha só, sem quebra

#### Scenario: Leitura longa em tela larga
- **WHEN** a análise da IA é exibida numa área de 2244 px
- **THEN** a linha do texto não passa de 680 px

#### Scenario: Painel lateral em tela larga
- **WHEN** um painel lateral é aberto numa janela de 2560 px
- **THEN** ele tem 960 px, como hoje

### Requirement: Refluxo pela largura da área
As telas MUST decidir quantas colunas cabem pela largura da área que recebem, e não pela largura da janela, usando a grade do sistema com a largura mínima declarada por item. Uma tela MUST NOT escrever regra própria de número de colunas. A ordem de leitura dos blocos MUST ser a mesma em todas as larguras: da esquerda para a direita e de cima para baixo.

#### Scenario: Painel aberto reduz a área
- **WHEN** um painel lateral abre sobre uma tela com dois cartões lado a lado e a área de cada um fica abaixo da largura mínima
- **THEN** os cartões voltam a ficar um abaixo do outro, sem remontar

#### Scenario: Faixa de indicadores em tela larga
- **WHEN** uma faixa de quatro indicadores é exibida numa área de 2244 px
- **THEN** cada indicador respeita a largura máxima por item do componente
- **AND** os indicadores ficam alinhados à esquerda, sem se espalhar pela linha

#### Scenario: Região depois da coluna lateral
- **WHEN** uma página tem coluna lateral e blocos depois dela, numa janela a partir de 1200 px
- **THEN** os blocos seguintes ocupam a largura toda da área
- **AND** não há faixa vazia abaixo da coluna lateral

### Requirement: Gráfico acompanhado em área larga
Um gráfico de linha, área ou coluna MUST NOT ocupar sozinho uma linha cuja largura passe de duas vezes a largura mínima do seu cartão, quando houver um bloco vizinho na ordem de leitura. A altura do gráfico MUST continuar a do tema.

#### Scenario: Dois gráficos vizinhos em tela larga
- **WHEN** dois cartões de gráfico seguidos são exibidos numa área de 2244 px
- **THEN** eles dividem a mesma linha, com a mesma altura
- **AND** o primeiro na ordem de leitura fica à esquerda

#### Scenario: Gráfico sem vizinho
- **WHEN** o gráfico é o último bloco da página e não há outro para dividir a linha
- **THEN** ele ocupa a largura da área, com a altura do tema

### Requirement: Página com as margens do sistema
Toda página MUST usar as margens laterais do andaime de página: 16 abaixo de 680, 24 de 680 a 1439 e 32 a partir de 1440. Uma página que não usa `CntPageScaffold` MUST ler a mesma regra do andaime, e não escrever a margem. O cabeçalho da moldura e o conteúdo da página MUST ter a mesma margem esquerda em toda largura.

#### Scenario: Página fora do andaime em 1920
- **WHEN** Meus ativos, Mercado, Panorama de mercado ou Independência financeira são exibidos numa janela de 1920 px
- **THEN** a margem lateral do conteúdo é de 32 px

#### Scenario: Cabeçalho alinhado ao conteúdo
- **WHEN** qualquer tela é exibida em 768, 1200 ou 1439 px
- **THEN** o título no cabeçalho da moldura começa na mesma coluna que o primeiro bloco da página

### Requirement: Aviso de falta de conexão
Quando o app percebe que está sem conexão, toda tela MUST mostrar um aviso no topo do conteúdo dizendo que está sem conexão e o que continua valendo. Os dados já carregados MUST continuar visíveis. O aviso MUST sair quando uma consulta volta a responder. O aviso MUST ser o mesmo componente em todas as telas.

#### Scenario: Queda com dados na tela
- **WHEN** uma consulta falha por falta de rede numa tela que já mostra dados
- **THEN** o aviso aparece no topo do conteúdo
- **AND** os dados continuam visíveis, com a hora da última atualização

#### Scenario: Conexão de volta
- **WHEN** uma consulta posterior responde
- **THEN** o aviso sai sem deslocar a posição de rolagem

#### Scenario: Leitor de tela
- **WHEN** o aviso aparece
- **THEN** ele é anunciado uma vez, como região viva

### Requirement: Telas conferidas em seis larguras
Toda tela com rota MUST ter teste de montagem em 390, 768, 1200, 1440, 1920 e 2560 px, nos temas escuro e claro, com valores visíveis e ocultos. O teste MUST falhar se houver estouro de layout, se o conteúdo não alcançar a margem direita da área útil ou se um aviso, uma ajuda ou uma nota ficar preso na largura de leitura.

#### Scenario: Tela com largura fixa
- **WHEN** uma tela limita o conteúdo a uma largura fixa e o teste a monta em 2560 px
- **THEN** o teste falha e nomeia a tela

#### Scenario: Texto ampliado em tela larga
- **WHEN** uma tela é montada em 1920 px a 150% e em 2560 px a 200%
- **THEN** nenhum texto é cortado e nenhum bloco se sobrepõe a outro

### Requirement: Telas reais no catálogo
O catálogo MUST oferecer 1920 e 2560 no seletor de largura. A história de cada tela MUST mostrar a página real do produto, com dados fictícios, nos estados populado, carregando, vazio, falha, dado antigo, valores ocultos e sem conexão.

#### Scenario: Tela no catálogo
- **WHEN** a história de uma tela é aberta no catálogo em 2560 px
- **THEN** ela mostra a mesma página do produto, e não uma montagem à parte

#### Scenario: Estado sem conexão no catálogo
- **WHEN** a história de uma tela é aberta no estado sem conexão
- **THEN** ela mostra o aviso no topo do conteúdo e os dados fictícios abaixo

### Requirement: Literais fora do tema a zero
O inventário de `tool/design/literals_check.cjs` MUST chegar a zero. Um arquivo só MAY ficar isento com o motivo escrito no verificador. Os verificadores de literais e de controles do Material MUST ler também `lib/app` e `lib/widgetbook`.

#### Scenario: Literal novo numa tela
- **WHEN** uma tela ganha um tamanho de fonte, raio, espaço, cor ou duração escritos à mão
- **THEN** o verificador falha e nomeia o arquivo e a linha

#### Scenario: Medida de papel
- **WHEN** o verificador lê o documento em PDF do Imposto de Renda
- **THEN** ele o pula, e o motivo da isenção está escrito no próprio verificador

### Requirement: Frase de abertura da página
Toda página da carteira, do mercado e do planejamento MUST abrir com uma frase calculada pelos dados que a própria página já tem, sem requisição nova. A frase MUST aparecer seja qual for a preferência "Mostrar leitura dos gráficos", MUST ser cabeçalho para o leitor de tela e MUST ter a versão seca como padrão. Com valores ocultos, MUST sair dela só o que é dinheiro ou quantidade de cotas. Só a manchete do resumo de notícias MAY vir de IA.

#### Scenario: Página com dados
- **GIVEN** uma carteira carregada
- **WHEN** a pessoa abre Risco e metas
- **THEN** a primeira linha do conteúdo é uma frase com a concentração da carteira
- **AND** o leitor de tela a anuncia como cabeçalho

#### Scenario: Leitura dos gráficos desligada
- **GIVEN** a preferência "Mostrar leitura dos gráficos" desligada
- **WHEN** uma página com dados é exibida
- **THEN** a frase de abertura aparece
- **AND** a frase de cada gráfico continua fora da tela

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a Visão geral é exibida
- **THEN** a frase mostra a distância do topo em percentual e o tempo
- **AND** não mostra o valor do topo em reais

#### Scenario: Sem dado para a frase
- **WHEN** a página não tem o dado da frase nem o da reserva
- **THEN** a frase não aparece e não ocupa espaço

#### Scenario: Manchete do resumo de notícias
- **WHEN** a frase de abertura é a manchete do resumo do dia
- **THEN** ela traz a marca de que foi gerada por IA

#### Scenario: Carregando, vazia ou com falha
- **WHEN** a página está carregando, a carteira está vazia ou a leitura falhou
- **THEN** vale o estado que a página já tem, sem frase calculada

#### Scenario: Linha reservada na carga
- **WHEN** uma página em que a frase é esperada está carregando
- **THEN** o esqueleto guarda a altura de uma linha da frase
- **AND** uma frase de uma linha chega sem deslocar o conteúdo
- **AND** o Extrato mantém "Carregando extrato" no lugar da linha

### Requirement: Quebra de linha da frase de abertura
A quebra de linha da frase de abertura MUST NOT separar um valor da unidade nem o dia do mês, e MUST NOT deixar uma palavra curta sozinha na última linha.

#### Scenario: Valor no fim da linha
- **GIVEN** a frase com "R$ 440,6 mil" e uma largura de `390px`
- **WHEN** a linha quebra perto do valor
- **THEN** "R$ 440,6 mil" fica inteiro na mesma linha

#### Scenario: Última palavra
- **WHEN** a frase ocupa duas linhas
- **THEN** a segunda linha tem mais de uma palavra

### Requirement: Ordem de abertura da página
Toda página MUST abrir nesta ordem, do alto para baixo: aviso que exige ação, abas, frase de abertura, número principal com os indicadores, busca e filtros, conteúdo. Onde a página já tem número principal, a frase MUST ficar acima dele e o número MUST manter o destaque. A página Travessia é a exceção: abre com o título em cartaz.

#### Scenario: Página com número principal
- **WHEN** Proventos é exibida com renda no ano
- **THEN** a frase aparece acima de "Recebido" no ano
- **AND** o total recebido continua sendo o primeiro número da página

#### Scenario: Página com busca
- **WHEN** o Mercado é exibido
- **THEN** a busca de ativo aparece depois da frase

#### Scenario: Celular
- **GIVEN** uma largura de `390px`
- **WHEN** a Visão geral termina de carregar
- **THEN** aviso pendente, frase, patrimônio e resultado aparecem antes do gráfico

### Requirement: Caminhos da tela
Uma página MAY mostrar até três caminhos, calculados pelos dados dela, cada um com um texto e um destino em outra tela ou em outra seção. Um caminho MUST NOT aparecer sem destino que funcione, MUST NOT mostrar dinheiro nem quantidade de cotas, MUST NOT virar notificação e MUST NOT levar ao registro de uma compra. Sem nenhum caminho, o bloco MUST NOT ocupar espaço. Os próximos passos da Travessia continuam só na página dela.

#### Scenario: Caminho com destino
- **GIVEN** uma classe 9 pontos percentuais acima da meta
- **WHEN** a pessoa toca o caminho em Risco e metas
- **THEN** a aba Metas é aberta

#### Scenario: Mais de três caminhos possíveis
- **WHEN** a página tem quatro caminhos possíveis
- **THEN** só os três de maior prioridade aparecem

#### Scenario: Nenhum caminho
- **WHEN** nenhum caminho tem dado
- **THEN** o bloco não aparece e não ocupa espaço

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** os caminhos são exibidos
- **THEN** os textos são os mesmos, porque só usam percentual, data e código

### Requirement: Lugar dos caminhos
Em toda página que os tem, os caminhos MUST ficar logo depois dos indicadores, na largura de leitura. A exceção é o Mercado em janela a partir de 1200 px, em que o caminho fica ao lado da busca. A entrada ou a saída do bloco MUST NOT desfazer o estado do que vem depois dele. Um caminho cujo destino já está à vista MUST NOT aparecer.

#### Scenario: Risco e metas e Mercado
- **GIVEN** uma janela de 390 px
- **WHEN** Risco e metas e o Mercado mostram caminhos
- **THEN** o bloco aparece logo depois dos indicadores nas duas páginas

#### Scenario: O bloco entra durante o uso
- **GIVEN** a pessoa digitando na busca de Meus ativos
- **WHEN** a contagem de compras em travessia chega e o bloco aparece
- **THEN** a busca mantém o texto e o foco

### Requirement: Nome do patrimônio
A soma do saldo de todos os ativos MUST se chamar "Patrimônio" na Visão geral, em Meus ativos e em Independência financeira, com o rótulo vindo do catálogo de termos. Uma variação dessa conta MUST dizer qual é: "parcial" quando falta preço, "filtrado" com filtro e "simulado" com valor digitado. O último ponto da série mensal, na Travessia, MUST se chamar "Patrimônio no último fechamento".

#### Scenario: A mesma conta em três telas
- **WHEN** a pessoa vê a soma dos ativos na Visão geral, em Meus ativos sem filtro e na Independência com o saldo da carteira
- **THEN** o rótulo é "Patrimônio" nas três

#### Scenario: Meus ativos com filtro
- **WHEN** um filtro deixa parte das posições em Meus ativos
- **THEN** o rótulo é "Patrimônio filtrado"

#### Scenario: Travessia
- **WHEN** a pessoa vê o último ponto da linha na Travessia
- **THEN** o rótulo é "Patrimônio no último fechamento"

### Requirement: Nomes de topo e de independência
A distância entre o valor atual e o maior valor MUST se chamar "Distância do topo" como indicador e "abaixo do topo" dentro de frase, com o rótulo vindo do catálogo de termos. A meta de viver de renda MUST se chamar "Independência financeira" em todo rótulo; `FIRE` fica na busca e na ajuda.

#### Scenario: Distância do topo em três telas
- **WHEN** a pessoa vê a distância do topo em Meus ativos, no Raio-X e na Tabela
- **THEN** o rótulo é "Distância do topo" nas três

#### Scenario: Independência na Visão geral
- **WHEN** a Visão geral mostra o progresso da meta de renda
- **THEN** o título é "Independência financeira"

#### Scenario: Busca por FIRE
- **WHEN** a pessoa busca por `FIRE`
- **THEN** o resultado leva a Independência financeira

### Requirement: Resposta ao ponteiro e ao toque
Todo alvo clicável MUST trocar a cor de hover na duração `instant`. Ao pressionar, card e linha de lista MUST encolher para 0,985 na duração `fast`. Linha de tabela densa, botão e qualquer alvo que não seja card nem linha MUST NOT encolher.

#### Scenario: Hover numa linha
- **WHEN** o ponteiro entra numa linha clicável
- **THEN** a cor muda em `instant`

#### Scenario: Pressionar uma linha de lista
- **WHEN** a pessoa pressiona uma posição na lista de Meus ativos
- **THEN** a linha encolhe para 0,985

#### Scenario: Pressionar uma linha de tabela
- **WHEN** a pessoa pressiona uma linha da Tabela
- **THEN** a linha muda de cor e não encolhe

#### Scenario: Pressionar um botão pequeno
- **WHEN** a pessoa pressiona o número de uma página ou o ícone de ajuda
- **THEN** o alvo muda de cor e não encolhe

### Requirement: Camadas flutuantes com um só movimento
Menu, popover, tooltip e a lista de sugestões de um campo MUST abrir esmaecendo e crescendo de 0,96 na duração `base` e sair em `fast`. O calendário MUST abrir como diálogo do sistema.

#### Scenario: Tooltip
- **WHEN** um tooltip aparece
- **THEN** ele esmaece e cresce de 0,96 em `base`

#### Scenario: Calendário
- **WHEN** a pessoa abre o calendário de um campo de data
- **THEN** ele abre com o movimento do diálogo do sistema

### Requirement: Conteúdo de aba troca direto
Ao trocar de aba, o indicador MUST deslizar e o conteúdo MUST trocar sem transição, em toda tela e painel. A Travessia é a exceção registrada em `padroes.md`.

#### Scenario: Importar e exportar
- **WHEN** a pessoa troca entre as abas de Importar e Exportar
- **THEN** o conteúdo troca sem deslizar
- **AND** o que foi preenchido em cada aba continua lá

### Requirement: Gráfico entra uma vez
Um gráfico com entrada MUST se revelar uma única vez, na montagem. Trocar de período ou receber dado novo MUST NOT refazer a entrada. `graficos.md` MUST listar quais gráficos têm entrada e quais aparecem prontos.

#### Scenario: Trocar o prazo da projeção
- **GIVEN** a projeção da Independência já revelada
- **WHEN** a pessoa troca o prazo
- **THEN** o gráfico mostra o prazo novo sem refazer a entrada

#### Scenario: Trocar o ano no Focus
- **GIVEN** o histórico de um indicador do Focus já revelado
- **WHEN** a pessoa troca o ano
- **THEN** o gráfico mostra o ano novo sem refazer a entrada

#### Scenario: Treemap, cascata e desvio
- **WHEN** um desses gráficos é montado
- **THEN** ele se revela uma vez, em `deliberate`

### Requirement: Exceções de movimento registradas
Toda animação em laço fora de esqueleto e indicador de espera, e todo conteúdo de aba que entra com movimento, MUST estar registrado como exceção em `docs/historico/design-system/padroes.md`, com a mudança que o aprovou.

#### Scenario: Laços da Travessia
- **WHEN** alguém lê a seção de movimento de `padroes.md`
- **THEN** encontra o halo da escada da renda e o ponto de hoje da Linha como exceções, com a referência à mudança da Travessia

### Requirement: Respiro do realce e das setas
O realce de hover, pressão, foco e seleção de um alvo MUST ficar a pelo menos 8 px do conteúdo interno, dos quatro lados. Dos lados, o realce cresce para fora sem deslocar o conteúdo. Na vertical, o alvo MUST ter altura para isso, e o realce MUST NOT cobrir o alvo vizinho. Uma seta MUST ficar a pelo menos 8 px do texto vizinho e 12 px da borda do realce. Uma linha MUST NOT mostrar duas setas.

#### Scenario: Hover numa linha de tabela
- **WHEN** o ponteiro entra numa linha clicável de uma tabela
- **THEN** o realce passa pelo menos 8 px além do texto de cada lado
- **AND** o texto continua alinhado ao título do card

#### Scenario: Respiro acima e abaixo
- **WHEN** o ponteiro entra num alvo baixo, como uma aba, um chip ou uma linha
- **THEN** o realce passa pelo menos 8 px acima e abaixo do texto
- **AND** o realce não cobre o alvo vizinho

#### Scenario: Seta do hover
- **WHEN** o ponteiro entra numa linha clicável sem seta própria
- **THEN** a seta aparece a pelo menos 8 px do valor e 12 px da borda do realce
- **AND** nenhuma coluna muda de lugar

#### Scenario: Linha com seta própria
- **WHEN** o ponteiro entra numa linha que já tem seta
- **THEN** só uma seta é exibida

#### Scenario: Indicador com ajuda
- **WHEN** o ponteiro entra no nome de um indicador com explicação
- **THEN** o realce passa pelo menos 8 px além do texto

### Requirement: Calendário do sistema
O calendário aberto por um campo de data MUST ser desenhado com os componentes e as medidas do sistema, sem o seletor de data do Material. Todo movimento dele MUST vir da escala de movimento e MUST NOT acontecer com movimento reduzido. A grade MUST ser navegável por teclado, e cada dia MUST dizer ao leitor de tela a data e se é hoje, se está escolhido ou se está indisponível.

#### Scenario: Movimento reduzido
- **GIVEN** a preferência de movimento reduzido ligada
- **WHEN** a pessoa passa de mês, abre a escolha de ano ou passa o ponteiro por um botão do calendário
- **THEN** a troca é imediata, e nenhum tooltip ou painel anima

#### Scenario: Teclado
- **GIVEN** o calendário aberto com um dia em foco
- **WHEN** a pessoa usa as setas, Page Up ou Page Down
- **THEN** o foco anda um dia, uma semana ou um mês, e o mês exibido acompanha o foco
- **AND** Enter escolhe o dia em foco e Esc cancela sem alterar o campo

#### Scenario: Limites
- **WHEN** um dia está fora do período permitido
- **THEN** ele aparece desativado, não recebe foco e é lido como indisponível

#### Scenario: Seletor do Material recusado
- **WHEN** o código do app usa o seletor de data do Material
- **THEN** o verificador de componentes genéricos falha

### Requirement: Realce que acompanha o ponteiro
O realce de passar o ponteiro ou de pressionar MUST sair quando o ponteiro deixa o alvo, também quando a troca de aba muda a árvore da página. Com o ponteiro fora, as abas de página MUST ter a mesma aparência em todas as telas.

#### Scenario: Trocar de aba em Proventos
- **GIVEN** o ponteiro sobre uma aba de Proventos
- **WHEN** a pessoa troca de aba e tira o ponteiro
- **THEN** nenhuma aba fica com fundo
