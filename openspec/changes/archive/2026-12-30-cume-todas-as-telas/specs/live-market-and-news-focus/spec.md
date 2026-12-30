## ADDED Requirements

### Requirement: Atualização automática em tela cheia
No Mercado, entrar em tela cheia MUST NOT interromper a atualização automática das cotações. Se a atualização parar por qualquer motivo, a tela MUST dizer isso junto do horário da cotação.

#### Scenario: Tela cheia no celular
- **WHEN** a pessoa entra em tela cheia no Mercado numa largura de 390 px e o intervalo de atualização passa
- **THEN** a cotação é atualizada como fora da tela cheia

#### Scenario: Velas em tela cheia no celular
- **WHEN** a tela cheia é exibida numa largura de 390 px
- **THEN** as velas têm ao menos a altura que têm fora da tela cheia

### Requirement: Nome do índice no título do Mercado
O título do Mercado MUST mostrar o nome de exibição do ativo ou índice. O símbolo técnico da fonte MUST NOT aparecer.

#### Scenario: Ibovespa selecionado
- **WHEN** o índice Ibovespa está selecionado
- **THEN** o título mostra o nome de exibição do índice
- **AND** "^BVSP" não aparece na tela

### Requirement: Leitura das velas para leitor de tela
O gráfico de velas MUST ter um resumo acessível com o ativo, o período, o último preço e a variação do período.

#### Scenario: Leitor de tela no gráfico
- **WHEN** o leitor de tela foca o gráfico de velas
- **THEN** ele anuncia o ativo, o período, o último preço e a variação

### Requirement: Fluxo de investidores sem cor de ganho e perda
Os totais de entrada e saída do fluxo de investidores MUST usar as cores de série do gráfico, com sinal e rótulo. As cores de ganho e perda MUST NOT ser usadas para entrada e saída de fluxo.

#### Scenario: Totais do fluxo
- **WHEN** o card de fluxo é exibido
- **THEN** entrada e saída se distinguem por sinal, rótulo e cor de série
- **AND** nenhum total usa o verde de ganho nem o vermelho de perda

### Requirement: Mercado e Panorama na largura toda
Mercado e Panorama de mercado MUST usar as margens do andaime de página e refluir pela largura da área. No Panorama, em áreas largas, o conteúdo MUST se organizar em mais de uma coluna, em vez de esticar uma coluna só. Cartões de cotação e de referência MUST respeitar a largura máxima por item, com uma exceção: quando há cinco ou mais cartões de índice e eles cabem sem rolar, eles MUST dividir a linha toda.

#### Scenario: Panorama em 2560
- **WHEN** o Panorama é exibido numa janela de 2560 px
- **THEN** as notícias e os blocos de apoio ficam lado a lado
- **AND** a linha de texto de uma notícia não passa de 680 px

#### Scenario: Mercado em 2560
- **WHEN** o Mercado é exibido numa janela de 2560 px
- **THEN** a margem lateral é de 32 px
- **AND** os cinco cartões de índice têm a mesma largura e vão da margem esquerda à direita

#### Scenario: Menos de cinco índices em 2560
- **WHEN** a pessoa deixa menos de cinco índices na faixa, numa janela de 2560 px
- **THEN** cada cartão para na largura máxima do item, e a sobra fica à direita

#### Scenario: Títulos do Boletim Focus em 2560
- **WHEN** a tabela do Boletim Focus divide a linha com os dois gráficos
- **THEN** os três títulos começam na mesma altura
- **AND** a instrução de selecionar um indicador é o subtítulo da tabela

#### Scenario: Preço na lista da carteira
- **WHEN** a lista da carteira mostra um ativo de preço largo
- **THEN** o preço tem o mesmo tamanho de letra dos outros

## MODIFIED Requirements

### Requirement: Carteira filtrável no Mercado ao Vivo
`Mercado ao Vivo` MUST permitir filtrar os ativos listados da carteira por classe e MUST mostrar, para cada papel visível, o ticker e a variação. A lista ao lado do gráfico MUST mostrar também o preço, que é público e continua visível com valores ocultos. A lista filtrada MUST aparecer inteira, sem paginação. Com o mercado aberto, a variação MUST ser a do dia. Com o mercado fechado, a variação MUST ser a do último fechamento. Selecionar um papel MUST abrir o gráfico desse símbolo.

#### Scenario: Filtro por classe na carteira
- **GIVEN** a carteira tem Ações BR, FIIs e Stocks EUA
- **WHEN** o usuário escolhe a classe FIIs
- **THEN** só os FIIs listados aparecem, cada um com ticker e variação
- **AND** a lista não pagina
- **AND** se o papel aberto no gráfico não é um FII, o gráfico passa ao primeiro FII da lista

#### Scenario: Lista ao lado do gráfico
- **GIVEN** uma janela a partir de `1200px` com texto até 130%
- **WHEN** o Mercado é exibido com a carteira carregada
- **THEN** a carteira é uma lista ao lado do gráfico, e cada linha mostra ticker, preço na moeda do papel e variação
- **AND** o nome aparece quando difere do ticker
- **AND** o papel sem preço mostra `Indisponível`

#### Scenario: Chips em tela estreita
- **GIVEN** uma janela abaixo de `1200px` ou texto acima de 130%
- **WHEN** o Mercado é exibido com a carteira carregada
- **THEN** a carteira vem em chips abaixo do gráfico, e cada chip mostra ticker e variação, sem o preço

#### Scenario: Variação com mercado fechado
- **GIVEN** o pregão do papel está fechado
- **WHEN** a linha ou o chip da carteira é exibido
- **THEN** a variação mostrada é a do último fechamento
- **AND** a tela diz que o mercado está fechado
