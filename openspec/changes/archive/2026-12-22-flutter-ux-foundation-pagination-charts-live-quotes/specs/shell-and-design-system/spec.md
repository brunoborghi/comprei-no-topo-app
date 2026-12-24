# Spec Delta: shell-and-design-system

## ADDED Requirements

### Requirement: Controles de paginação no design system
O design system MUST fornecer o pager desktop/web e o gatilho de lazy load mobile usados por `list-pagination`. Os controles MUST usar tipografia tabular, alvos de toque `>= 44x44dp` e os tokens visuais vigentes, sem `SegmentedButton` ou `FilterChip` genéricos do Material 3.

#### Scenario: Pager acessível no tema claro e escuro
- **WHEN** o pager renderiza em `Obsidian Dark` ou `Editorial Light`
- **THEN** página atual, total e botões anterior/próxima permanecem legíveis e com contraste suficiente
- **AND** o botão da extremidade fica desabilitado na primeira e na última página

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
