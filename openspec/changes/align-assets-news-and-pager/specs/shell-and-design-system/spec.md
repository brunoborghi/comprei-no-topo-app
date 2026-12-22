# Spec Delta: shell-and-design-system

## ADDED Requirements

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

## MODIFIED Requirements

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

### Requirement: Privacidade Inline Seletiva
The system MUST allow toggling monetary privacy (`isMasked`) from the header and persisting `startMasked` in user preferences. Com privacidade ativa, a UI MUST mascarar também pesos da carteira, `Rent.` da posição, YoY de renda recebida, percentual FIRE, células do heatmap, custo de Bens e Direitos, aportes e metas em reais. Preço, P/L, P/VP, DY público, variação do dia, Ibovespa e Focus MUST permanecer visíveis.

#### Scenario: Mascaramento apenas de valores pessoais
- GIVEN `isMasked` is `true`
- WHEN the user views any screen
- THEN personal balances, quantities, invested totals, received dividends, and DARF amounts MUST be masked (e.g., `R$ •••`)
- AND public market metrics (share price, P/L, P/VP, DY, Ibovespa, Boletim Focus) MUST remain 100% visible.
- AND pesos, `Rent.`, heatmap e valores pessoais de FIRE, IR e aporte também ficam mascarados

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
