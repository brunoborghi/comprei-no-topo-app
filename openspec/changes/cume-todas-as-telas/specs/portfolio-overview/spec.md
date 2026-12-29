## ADDED Requirements

### Requirement: Visão geral na largura toda
A Visão geral MUST ocupar a largura inteira da área útil e MUST refluir os blocos pela largura da área, preservando a ordem de blocos de cada visão. Os blocos que vêm depois da coluna lateral MUST ocupar a largura toda. O valor principal MUST ficar fora de card, com os indicadores de apoio na mesma dobra. Redimensionar a janela MUST NOT remontar os blocos nem perder o período escolhido.

#### Scenario: Janela de 2560
- **WHEN** a Visão geral é exibida numa janela de 2560 px, em qualquer das duas visões
- **THEN** não há faixa vazia à direita do conteúdo nem abaixo da coluna lateral
- **AND** a ordem de leitura dos blocos é a mesma da janela de 1440 px

#### Scenario: Redimensionar com período escolhido
- **WHEN** a pessoa escolhe "1A" no gráfico de evolução e alarga a janela de 1440 para 2560 px
- **THEN** o período continua "1A" e o gráfico não repete a animação de entrada

#### Scenario: Texto ampliado em tela larga
- **WHEN** a Visão geral é exibida em 1920 px a 150% ou em 2560 px a 200%
- **THEN** o painel de mercado da coluna lateral empilha os itens em vez de dividi-los em duas colunas estreitas

### Requirement: Pendências com estados completos
A tela de Pendências MUST mostrar a falha ocupando a área da página, com a ação de tentar de novo, e MUST informar a hora quando exibe dado antigo. O texto de cada pendência MUST respeitar a largura de leitura em telas largas.

#### Scenario: Falha na leitura
- **WHEN** a leitura da carteira falha e não há dado anterior
- **THEN** a falha ocupa a área do conteúdo, com "Tentar de novo"

#### Scenario: Dado antigo
- **WHEN** a tela mostra as pendências da última leitura válida
- **THEN** ela informa a data e a hora dessa leitura

#### Scenario: Janela de 2560
- **WHEN** a tela é exibida numa janela de 2560 px
- **THEN** o texto de cada pendência não passa de 680 px de largura
