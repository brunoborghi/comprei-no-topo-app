## ADDED Requirements

### Requirement: Próximos passos da Travessia
A página Travessia MUST mostrar até dois próximos passos, calculados pelo app, nesta prioridade: fechamento disponível, degrau da renda a partir de 80%, mês corrente sem aporte depois do dia 20, e compra em travessia a 5% ou menos do preço pago. Os próximos passos MUST NOT virar notificação nem aparecer fora da página Travessia, e MUST NOT levar ao registro de uma compra a partir do passo de topo.

#### Scenario: Dois passos disponíveis
- **GIVEN** o fechamento de novembro disponível e o próximo degrau em 85%
- **WHEN** a página Travessia é exibida
- **THEN** aparecem os dois passos, o fechamento primeiro

#### Scenario: Mais de dois passos
- **GIVEN** quatro passos possíveis
- **WHEN** a página é exibida
- **THEN** só os dois de maior prioridade aparecem

#### Scenario: Topo quase superado
- **GIVEN** uma compra em travessia a 3% do preço pago
- **WHEN** a pessoa toca o passo
- **THEN** o Raio-X do ativo é aberto
- **AND** o formulário de compra não é aberto

### Requirement: Narração da Travessia sem dados sensíveis
O resumo da Travessia enviado ao boletim MUST conter só tipos de marco, datas, tickers, percentuais e contagens. Ele MUST NOT conter valores em reais, quantidades nem rótulos de degraus próprios. O pedido do boletim MUST NOT esperar pela Travessia.

#### Scenario: Travessia ainda carregando
- **GIVEN** a Travessia ainda não calculada
- **WHEN** o boletim é pedido
- **THEN** o pedido segue sem o resumo da Travessia

#### Scenario: Degrau próprio
- **GIVEN** um degrau próprio chamado "Aluguel da Rua X" em 85%
- **WHEN** o resumo é montado
- **THEN** o resumo leva o percentual
- **AND** não leva o rótulo nem o valor do degrau

### Requirement: Nota da Travessia como narração
A nota gerada pela IA MUST aparecer identificada como gerada por IA, e MUST ser exibida só depois de validada. Uma nota vazia, com mais de 280 caracteres, com valor monetário ou com recomendação de compra ou venda MUST ser descartada, sem invalidar o boletim. Sem nota, a página MUST mostrar só os próximos passos, à esquerda, sem texto no lugar da nota.

#### Scenario: Nota com recomendação
- **GIVEN** uma nota com o texto "compre mais"
- **WHEN** a resposta do boletim é lida
- **THEN** a nota não é exibida
- **AND** o restante do boletim é exibido normalmente

#### Scenario: API sem o campo
- **GIVEN** uma resposta do boletim sem `journeyNote`
- **WHEN** a página Travessia é exibida
- **THEN** a página não mostra a linha de narração
- **AND** os próximos passos ocupam a esquerda

#### Scenario: Troca de conta
- **GIVEN** uma nota recebida na conta A
- **WHEN** a sessão passa para a conta B
- **THEN** a nota da conta A não aparece
