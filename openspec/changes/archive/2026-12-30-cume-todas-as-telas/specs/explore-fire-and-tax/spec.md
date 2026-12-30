## ADDED Requirements

### Requirement: Comparador com formato e ajuda do sistema
O Comparador de Explorar MUST formatar todo número por `CntFormat` e MUST oferecer a ajuda de termo na primeira ocorrência de cada sigla de mercado. Métrica ausente MUST aparecer como travessão.

#### Scenario: Métrica ausente
- **WHEN** um dos ativos comparados não tem uma métrica
- **THEN** a célula mostra o travessão, e não "N/D" nem zero

#### Scenario: Sigla com ajuda
- **WHEN** o Comparador mostra "P/L" pela primeira vez na tela
- **THEN** o rótulo abre a ajuda do termo

### Requirement: Explorar, Independência e Imposto na largura toda
As três telas MUST usar as margens do andaime de página e refluir pela largura da área, com a largura mínima declarada por item. Filtros, cartões de resultado e modalidades MUST ganhar colunas em áreas largas, em vez de esticar.

#### Scenario: Independência em 2560
- **WHEN** a Independência financeira é exibida numa janela de 2560 px
- **THEN** a margem lateral é de 32 px
- **AND** a resposta continua sendo o primeiro elemento da tela

#### Scenario: Filtros de Explorar em 2560
- **WHEN** Explorar é exibido numa janela de 2560 px
- **THEN** os filtros ocupam mais colunas que em 1440 px, sem que um campo passe da largura máxima do item

### Requirement: Independência com a renda junto do resultado
Na Independência financeira, "Renda da carteira" MUST vir depois de "Resultado" e antes de "Composição do saldo", em toda largura. Quando cabem duas colunas de 720 px, "Resultado" e "Renda da carteira" MUST ficar empilhados à esquerda, com a composição à direita. Os cartões do Magic Number MUST usar o menor número de colunas que mantém a mesma quantidade de linhas, com no máximo quatro.

#### Scenario: Ordem em 1440
- **WHEN** a Independência financeira é exibida numa janela de 1440 px
- **THEN** a ordem é "Resultado", "Renda da carteira" e "Composição do saldo", um embaixo do outro

#### Scenario: Composição ao lado em 2560
- **WHEN** a Independência financeira é exibida numa janela de 2560 px
- **THEN** a composição começa na mesma altura de "Resultado"
- **AND** "Renda da carteira" fica embaixo de "Resultado", na mesma coluna

#### Scenario: Cinco cartões do Magic Number
- **GIVEN** cinco ativos com proventos
- **WHEN** a Independência financeira é exibida numa janela de 2560 px
- **THEN** os cartões ficam em 3 + 2, e não em 4 + 1

### Requirement: Falha da Independência no meio da tela
Quando a leitura da carteira falha e não há nada para mostrar, a Independência financeira MUST mostrar só a falha, no meio da área da página, com título grande e "Tentar de novo".

#### Scenario: Falha sem carteira
- **WHEN** a leitura da carteira falha antes da primeira carga
- **THEN** a mensagem fica no meio da área da página, como na Visão geral

#### Scenario: Falha com a carteira de antes
- **WHEN** a leitura falha e há uma carteira já lida
- **THEN** a tela continua com os dados, e o aviso fica no topo

### Requirement: Conta do Imposto ao lado do gráfico
No cálculo do mês, quando o gráfico de uma só modalidade divide a linha com os itens da composição, os itens MUST ficar em uma coluna, e o da modalidade do gráfico MUST vir aberto. O que a pessoa abriu ou fechou MUST valer mais que esse padrão e MUST continuar ao mudar a largura da janela. Sem espaço para duas colunas de 720 px, os itens MUST continuar fechados.

#### Scenario: Uma modalidade em 2560
- **GIVEN** um mês em que só as operações comuns têm gráfico
- **WHEN** o Imposto de Renda é exibido numa janela de 2560 px
- **THEN** "Operações comuns" aparece aberto ao lado do gráfico, com a conta linha a linha

#### Scenario: Item fechado pela pessoa
- **GIVEN** a pessoa fechou "Operações comuns" em 2560 px
- **WHEN** a janela diminui para 1440 px e volta a 2560 px
- **THEN** o item continua fechado

#### Scenario: Conta com valores ocultos
- **WHEN** os valores estão ocultos e a conta está aberta
- **THEN** cada valor em dinheiro aparece como máscara

### Requirement: Registros do Imposto em duas colunas
Os registros do Imposto de Renda MUST ficar em duas colunas quando cabem duas de 720 px, na ordem da esquerda para a direita. A página MUST continuar com dez registros. Um registro sozinho na linha MUST ficar na largura de uma coluna.

#### Scenario: Registros em 2560
- **WHEN** os registros são exibidos numa janela de 2560 px
- **THEN** há dois por linha, e a distância entre o nome e o valor é de menos de 1.000 px

#### Scenario: Registros em 1440
- **WHEN** os registros são exibidos numa janela de 1440 px
- **THEN** há um por linha

### Requirement: Nome perto do valor na lista do Explorar
Nas abas de busca e de fundos imobiliários do Explorar, quando a lista é uma tabela, todas as colunas de dados MUST crescer com a área, na mesma proporção. A sobra de largura MUST NOT ficar só na coluna do nome.

#### Scenario: Lista em 2560
- **WHEN** a lista de ativos é exibida numa janela de 2560 px
- **THEN** a coluna do nome e as de número são mais largas que em 1440 px, com a mesma proporção entre elas

### Requirement: Falha do Imposto preserva a escolha do ano
Na tela de Imposto de Renda, a falha de uma consulta MUST manter visível o seletor do ano, e a mensagem MUST ficar no alto, logo abaixo dele. O relatório anterior MUST continuar na tela enquanto uma consulta do mesmo ano está em andamento.

#### Scenario: Falha ao trocar de ano
- **WHEN** a pessoa troca o ano e a consulta falha
- **THEN** a falha aparece com "Tentar de novo"
- **AND** o seletor do ano continua visível e utilizável

#### Scenario: Atualização do mesmo ano
- **WHEN** uma nova consulta do ano aberto começa
- **THEN** o relatório anterior continua visível, com o sinal de atualização

### Requirement: Painéis do Imposto com rodapé e erro no campo
Os painéis de edição do Imposto de Renda MUST ter as ações no rodapé do painel, com a principal à direita. O erro de um campo MUST aparecer abaixo do próprio campo, e o envio com erro MUST levar o foco ao primeiro campo inválido.

#### Scenario: Envio com campo inválido
- **WHEN** a pessoa confirma o painel com um campo inválido
- **THEN** o erro aparece abaixo desse campo, dizendo como corrigir
- **AND** o foco vai para o campo

#### Scenario: Ações do painel
- **WHEN** um painel de edição é aberto
- **THEN** cancelar e confirmar ficam no rodapé, visíveis sem rolar
