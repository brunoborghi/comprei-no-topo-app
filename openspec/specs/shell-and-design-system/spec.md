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
O tema MUST publicar escalas de espaço, traço, duração e curva. Widgets de funcionalidades MUST NOT escrever tamanho de fonte, raio, duração ou cor literal.

#### Scenario: Literal novo em uma funcionalidade
- **WHEN** um widget de `lib/features` acrescenta `fontSize:`, `Radius.circular(`, `Duration(milliseconds:` ou `Color(0x` literal
- **THEN** a verificação de design falha

#### Scenario: Movimento reduzido
- **GIVEN** a preferência de movimento reduzido ativa
- **WHEN** qualquer transição do design system ocorre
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

Toda região com dado remoto SHALL ter desenhados os estados de carga, vazio, falha, dado antigo e valores ocultos, ocupando a mesma área do conteúdo.

#### Scenario: Falha não se parece com vazio

- **GIVEN** uma lista cuja consulta falhou
- **WHEN** a região é exibida
- **THEN** ela mostra a falha com a ação de tentar de novo, e não a mensagem de lista vazia

#### Scenario: Ocultar valores não desloca a tela

- **GIVEN** uma tela com valores visíveis
- **WHEN** o usuário oculta os valores
- **THEN** cada valor é trocado por uma máscara da mesma largura e nenhum elemento muda de posição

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
A partir de 1200 px, Meus ativos MUST oferecer o modo chamado "Tabela" na interface: linhas de 32 px, cabeçalho e totais sempre à vista, rolagem só na vertical e navegação por teclado. Atalhos de uma tecla MUST NOT agir com um campo de texto em foco. A busca global MUST encontrar o modo por "Tabela" e por "Bancada".

#### Scenario: Navegar pelo teclado
- **GIVEN** a tabela aberta com uma linha em foco
- **WHEN** a pessoa pressiona Enter
- **THEN** o Raio-X do ativo da linha abre

### Requirement: Temas grafite sóbrio e claro neutro
O sistema MUST oferecer tema escuro grafite sóbrio (padrão) e tema claro neutro. O roxo MUST permanecer como marca: BrandMark, ação principal, seleção, foco e série principal dos gráficos. Superfícies de conteúdo MUST NOT ser lavadas de violeta. Cada tema MUST publicar três níveis de texto e quatro forças de borda.

#### Scenario: Tema escuro sóbrio
- **WHEN** o tema escuro está ativo
- **THEN** canvas, surface, card, elevated e a superfície de camada usam grafite quase neutro, do mais escuro ao mais claro
- **AND** a moldura é mais escura que o canvas
- **AND** o roxo aparece só como acento, ação, seleção, foco ou série principal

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
