## ADDED Requirements

### Requirement: Travessia das compras perto da máxima no Raio-X
O Raio-X MUST mostrar, para cada compra perto da máxima, se o preço já superou o valor pago e em quanto tempo, ou há quanto tempo a compra está abaixo dele. O cálculo MUST usar as velas que o Raio-X já carrega, sem requisição nova.

#### Scenario: Compra superada
- **GIVEN** uma compra perto da máxima que ficou 14 meses abaixo do preço pago e hoje está acima
- **WHEN** o bloco de compras do Raio-X é exibido
- **THEN** a compra traz "Superada em 14 meses"

#### Scenario: Compra em travessia
- **GIVEN** uma compra perto da máxima com o preço atual abaixo do pago
- **WHEN** o bloco de compras é exibido
- **THEN** a compra traz "Em travessia há" seguido do tempo decorrido

#### Scenario: Compra que nunca ficou abaixo
- **GIVEN** uma compra perto da máxima cujo preço nunca fechou abaixo do pago
- **WHEN** o bloco de compras é exibido
- **THEN** a compra não traz situação de travessia
