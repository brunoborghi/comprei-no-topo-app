## ADDED Requirements

### Requirement: Largura total da área útil
O conteúdo de toda tela MUST ocupar a largura inteira da área útil, da margem esquerda à margem direita, em qualquer largura de janela. A área útil é a janela menos a moldura. Nenhuma tela MUST limitar o conteúdo a uma largura máxima fixa. O texto corrido MUST continuar limitado à largura de leitura do tema (`readingMax`). Diálogos, folhas, o painel lateral direito e os estados de vazio MUST manter os tamanhos atuais.

#### Scenario: Janela de 2560 com a barra lateral aberta
- **WHEN** uma tela é exibida numa janela de 2560 px com a barra lateral de 252 px
- **THEN** o conteúdo vai de 32 px depois da barra até 32 px antes da borda direita
- **AND** não há faixa vazia entre o último bloco e a margem direita

#### Scenario: Barra lateral recolhida
- **WHEN** a pessoa recolhe a barra lateral numa janela de 1920 px
- **THEN** o conteúdo passa a ocupar os 176 px liberados
- **AND** nenhum bloco perde o estado que tinha

#### Scenario: Texto corrido em tela larga
- **WHEN** um parágrafo de ajuda, aviso ou análise é exibido numa área de 2244 px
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
Toda tela com rota MUST ter teste de montagem em 390, 768, 1200, 1440, 1920 e 2560 px, nos temas escuro e claro, com valores visíveis e ocultos. O teste MUST falhar se houver estouro de layout, se o conteúdo não alcançar a margem direita da área útil ou se um texto corrido passar da largura de leitura.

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

## MODIFIED Requirements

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
