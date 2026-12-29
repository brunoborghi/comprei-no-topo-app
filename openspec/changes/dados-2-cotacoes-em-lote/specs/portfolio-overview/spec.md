# Delta: portfolio-overview

## ADDED Requirements

### Requirement: Rótulo honesto da cotação
O app SHALL mostrar a hora ou a data do preço e SHALL declarar o atraso, e MUST NOT chamar de ao vivo um preço atrasado, de fechamento ou vencido.

#### Scenario: Preço atrasado
- **GIVEN** uma cotação com `priceKind` `delayed`
- **WHEN** o ativo é exibido
- **THEN** o rótulo mostra o atraso e a hora da atualização

#### Scenario: Resposta anterior
- **GIVEN** uma cotação sem os campos novos
- **WHEN** o app a recebe
- **THEN** valem as regras anteriores

### Requirement: Finalidade do preço respeitada
O app SHALL reprecificar o saldo só com preço elegível para avaliação e SHALL disparar alerta só com preço elegível para alerta.

#### Scenario: Alerta com preço atrasado
- **GIVEN** um alerta cujo alvo foi cruzado por um preço atrasado
- **WHEN** as cotações chegam
- **THEN** o alerta não dispara

#### Scenario: Cotação sem horário do negócio
- **GIVEN** um preço atrasado sem horário do negócio
- **WHEN** as cotações chegam
- **THEN** o preço é exibido com o atraso e o saldo continua no último fechamento

#### Scenario: Troca de conta
- **GIVEN** um pedido de cotações da conta A em andamento
- **WHEN** a sessão passa para a conta B
- **THEN** a resposta da conta A é descartada
