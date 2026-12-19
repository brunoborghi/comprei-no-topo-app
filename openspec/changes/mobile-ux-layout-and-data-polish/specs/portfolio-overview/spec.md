# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Alinhamento de Notícias e Cabeçalho Compacto de Evolução no Mobile
Na `Visão Geral` em viewports mobile (`< 768px`), os itens de `Últimas Notícias e Fatos Relevantes` MUST alinhar todos os títulos na mesma margem esquerda e o card `Evolução Patrimonial` MUST apresentar seus controles de modo compacto acima do gráfico.

#### Scenario: Títulos de notícias alinhados na mesma margem esquerda
- **GIVEN** o usuário visualiza o card `Últimas Notícias e Fatos Relevantes` na `Visão Geral` em viewport `< 768px`
- **WHEN** notícias com categorias de comprimentos distintos (`Macro`, `Proventos`, `EUA`, `Fato Relevante`) são exibidas
- **THEN** a badge de categoria MUST ser posicionada acima do título (ou na linha de metadados junto à fonte e horário), mantendo 100% dos títulos alinhados à esquerda com largura total de leitura.

#### Scenario: Controles compactos em Evolução Patrimonial no mobile
- **GIVEN** o usuário visualiza o card `Evolução Patrimonial` em viewport `< 768px` nos temas `Obsidian Dark` ou `Editorial Light`
- **WHEN** o cabeçalho do card com o atalho de rebalanceamento, o alternador `Patrimônio | Retorno %` e o seletor de período (`3M | 6M | 12M | Tudo`) é renderizado
- **THEN** os controles MUST organizar-se de forma compacta (evitando 3 faixas isoladas com desperdício de espaço à direita) e o gráfico MUST exibir os rótulos do eixo X com espaçamento equilibrado.
