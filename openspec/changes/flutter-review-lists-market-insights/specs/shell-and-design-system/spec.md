# Spec Delta: shell-and-design-system

## MODIFIED Requirements

### Requirement: Controles de paginação no design system
O design system MUST fornecer o pager desktop/web e o gatilho de lazy load mobile usados por `list-pagination`. Os controles MUST usar tipografia tabular menor que o texto de tabela, alvos de toque `>= 44x44dp` e os tokens visuais vigentes, sem `SegmentedButton` ou `FilterChip` genéricos do Material 3. O pager MUST mostrar uma janela de páginas numeradas e o seletor de quantidade por página.

#### Scenario: Pager acessível no tema claro e escuro
- **WHEN** o pager renderiza na identidade vigente
- **THEN** página atual, total, páginas numeradas e botões anterior/próxima permanecem legíveis e com contraste suficiente
- **AND** o botão da extremidade fica desabilitado na primeira e na última página
- **AND** a fonte do pager é menor que a fonte dos valores de tabela

## ADDED Requirements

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
