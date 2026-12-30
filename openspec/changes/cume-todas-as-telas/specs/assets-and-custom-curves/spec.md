## ADDED Requirements

### Requirement: Primeira dobra de Meus ativos
Meus ativos MUST abrir com o valor principal fora de card, seguido dos indicadores de apoio e depois da lista. A tela MUST NOT apresentar o valor principal como um de vários cards iguais. A margem lateral MUST ser a do andaime de página em toda largura.

#### Scenario: Abertura da tela
- **WHEN** Meus ativos é exibido com a carteira carregada
- **THEN** o valor total aparece uma vez, no papel de valor principal, antes de qualquer card

#### Scenario: Janela de 2560
- **WHEN** Meus ativos é exibido numa janela de 2560 px
- **THEN** a lista ocupa a largura toda da área, com margem lateral de 32 px

### Requirement: Estados distintos no Raio-X
O Raio-X MUST distinguir carregando, falha e ausência de dado no preço, nas velas e em cada bloco de fundamentos. Uma aba MUST NOT ficar em branco: sem dado, mostra o vazio com o motivo.

#### Scenario: Consulta de mercado sem gráfico ao vivo
- **WHEN** o Raio-X abre como consulta de mercado para um ativo sem gráfico ao vivo
- **THEN** a visão Técnica mostra o estado de indisponível com o motivo, e não uma área em branco

#### Scenario: Falha no preço
- **WHEN** a consulta do preço falha
- **THEN** o cabeçalho mostra a falha com a ação de tentar de novo, e não o travessão de dado ausente

#### Scenario: Velas carregando
- **WHEN** as velas ainda não chegaram
- **THEN** a área do gráfico mostra o esqueleto, com a mesma altura do gráfico

### Requirement: Falha de Produtos sem código
A lista de Produtos sem código MUST distinguir falha de leitura de lista vazia.

#### Scenario: Leitura falha
- **WHEN** a leitura dos produtos falha
- **THEN** a lista mostra a falha com "Tentar de novo"
- **AND** a mensagem "Nenhum produto cadastrado" não aparece

### Requirement: Tabela sem maiúsculas forçadas
Os títulos de coluna da Tabela e de toda grade de dados MUST usar só a primeira letra em maiúscula. O controle que revela colunas escondidas MUST ser alcançável pelo teclado.

#### Scenario: Título de coluna
- **WHEN** a Tabela é exibida
- **THEN** nenhum título de coluna aparece todo em maiúsculas

#### Scenario: Colunas escondidas pelo teclado
- **WHEN** a pessoa navega pela Tabela com Tab numa largura em que há colunas escondidas
- **THEN** o controle que revela as colunas escondidas recebe foco, com o anel de foco do sistema
