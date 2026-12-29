## ADDED Requirements

### Requirement: Museu dos topos
A página Travessia MUST listar as compras perto da máxima da carteira, separadas entre as que estão em travessia e as superadas, com a duração e a variação em percentual de cada uma. O sistema MUST informar quantas compras não puderam ser avaliadas.

#### Scenario: Topo superado
- **GIVEN** uma compra perto da máxima cujo preço ficou abaixo do pago por 14 meses e hoje está acima
- **WHEN** a aba Topos é exibida
- **THEN** a compra aparece em Superados com "em 14 meses" e a variação em percentual

#### Scenario: Compra em travessia
- **GIVEN** uma compra perto da máxima com o preço atual abaixo do pago e a posição mantida
- **WHEN** a aba Topos é exibida
- **THEN** a compra aparece em Em travessia com o tempo decorrido e a distância em percentual

#### Scenario: Oscilação curta
- **GIVEN** uma compra perto da máxima cujo preço voltou ao pago em menos de 30 dias
- **WHEN** as travessias são calculadas
- **THEN** a compra não gera marco de topo superado

#### Scenario: Compra anterior ao histórico de preços
- **GIVEN** uma compra anterior à primeira vela disponível
- **WHEN** a aba Topos é exibida
- **THEN** a compra fica fora das duas listas
- **AND** o rodapé informa a contagem de compras não avaliadas

### Requirement: Marcos de queda atravessada
O sistema MUST criar um marco quando a posição de um ativo foi mantida, sem venda, de um pico até a recuperação depois de uma queda de 20% ou mais. O sistema MUST NOT criar marco para queda ainda não recuperada, nem marco que registre uma venda.

#### Scenario: Queda recuperada sem venda
- **GIVEN** um ativo que caiu 25% do pico, voltou ao pico, e não teve venda no período
- **WHEN** os marcos são calculados
- **THEN** existe um marco de posição mantida, na data da recuperação, com a profundidade em percentual

#### Scenario: Queda em andamento
- **GIVEN** um ativo 30% abaixo do pico, ainda sem recuperação
- **WHEN** os marcos são calculados
- **THEN** não existe marco para esse episódio

#### Scenario: Venda durante a queda
- **GIVEN** uma venda do ativo entre o pico e a recuperação
- **WHEN** os marcos são calculados
- **THEN** não existe marco de posição mantida para esse episódio
- **AND** nenhum marco registra a venda

### Requirement: Linha da Travessia com alfinetes por mês
A aba inicial da Travessia MUST mostrar a evolução do patrimônio com os marcos como alfinetes, um por mês com a contagem, e um filtro por tipo. O gráfico da Visão geral MUST continuar sem alfinetes.

#### Scenario: Vários marcos no mesmo mês
- **GIVEN** quatro marcos em março de 2026
- **WHEN** a linha é exibida
- **THEN** há um alfinete em março de 2026 com a contagem 4
- **AND** tocar o alfinete lista os quatro marcos

#### Scenario: Filtro
- **WHEN** a pessoa escolhe o filtro Topos
- **THEN** só os meses com marcos de topo têm alfinete
- **AND** a lista abaixo do gráfico mostra só esses marcos

### Requirement: Avaliação de preços sob demanda
A avaliação das travessias MUST carregar as velas uma vez por sessão ao abrir a Travessia, com no máximo três requisições simultâneas e 40 ativos, e MUST cancelar o que estiver pendente ao sair da página ou trocar de titular. Ela MUST NOT usar timer nem repetição automática.

#### Scenario: Segunda visita na mesma sessão
- **GIVEN** as travessias já avaliadas nesta sessão, com a mesma revisão da carteira
- **WHEN** a pessoa volta à página
- **THEN** nenhuma requisição de velas é feita

#### Scenario: Saída durante o carregamento
- **WHEN** a pessoa sai da página com requisições pendentes
- **THEN** as requisições são canceladas
- **AND** uma resposta atrasada não altera o estado de outra conta

#### Scenario: Falha em um ativo
- **GIVEN** a falha das velas de um ativo entre dez
- **WHEN** o carregamento termina
- **THEN** os outros nove aparecem avaliados
- **AND** há a ação de tentar de novo só o que falhou

### Requirement: Leitura mês a mês na linha
O gráfico da aba Linha MUST permitir ler o patrimônio de cada mês com o ponteiro ou com o dedo, mostrando o mês, o valor e a distância para o topo, e MUST voltar ao valor de hoje quando a leitura termina. O valor lido MUST respeitar o modo de privacidade.

#### Scenario: Ponteiro sobre um mês
- **WHEN** o ponteiro fica sobre março de 2025 no gráfico
- **THEN** o bloco do alto mostra "Março de 2025", o patrimônio daquele mês e a distância para o topo

#### Scenario: Leitura com valores ocultos
- **GIVEN** o modo de privacidade ativo
- **WHEN** o ponteiro fica sobre um mês
- **THEN** o valor aparece mascarado
- **AND** o mês e o percentual continuam visíveis

### Requirement: Peça do museu com o vale atravessado
Cada compra do museu MUST ser exibida com a curva do preço desde a compra, o preço pago como nível tracejado e o dia da compra marcado. A área entre a curva e o nível MUST distinguir o trecho abaixo do preço pago do trecho acima. A peça MUST NOT disparar requisição própria.

#### Scenario: Compra superada
- **GIVEN** uma compra com situação superada
- **WHEN** a peça é exibida
- **THEN** a curva termina acima do nível do preço pago
- **AND** a peça traz a duração da travessia e o percentual desde a compra
