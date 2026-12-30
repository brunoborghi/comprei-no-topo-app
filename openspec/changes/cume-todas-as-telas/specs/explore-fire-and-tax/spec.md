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

### Requirement: Nome perto do valor na lista do Explorar
Nas abas de busca e de fundos imobiliários do Explorar, quando a lista é uma tabela, todas as colunas de dados MUST crescer com a área, na mesma proporção. A sobra de largura MUST NOT ficar só na coluna do nome.

#### Scenario: Lista em 2560
- **WHEN** a lista de ativos é exibida numa janela de 2560 px
- **THEN** a coluna do nome e as de número são mais largas que em 1440 px, com a mesma proporção entre elas

### Requirement: Falha do Imposto preserva a escolha do ano
Na tela de Imposto de Renda, a falha de uma consulta MUST manter visível o seletor do ano. O relatório anterior MUST continuar na tela enquanto uma consulta do mesmo ano está em andamento.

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
