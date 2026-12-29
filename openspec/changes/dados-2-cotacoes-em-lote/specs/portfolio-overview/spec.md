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
O app SHALL reprecificar o saldo só com preço elegível para avaliação e SHALL disparar alerta em tempo real só com preço elegível para alerta. Alvo cruzado por preço atrasado SHALL aparecer com o atraso declarado.

#### Scenario: Alerta com preço atrasado
- **GIVEN** um alerta cujo alvo foi cruzado por um preço atrasado
- **WHEN** as cotações chegam
- **THEN** o alvo aparece como atingido, com o atraso declarado, sem aviso de tempo real

#### Scenario: Alerta com preço salvo
- **GIVEN** um alvo cruzado só pelo último preço salvo da carteira
- **WHEN** a carteira é aberta
- **THEN** nenhum alerta aparece

#### Scenario: Saldo estimado com atraso
- **GIVEN** um preço atrasado elegível para avaliação
- **WHEN** as cotações chegam
- **THEN** o saldo estimado usa o preço e a tela mostra o atraso

#### Scenario: Troca de conta
- **GIVEN** um pedido de cotações da conta A em andamento
- **WHEN** a sessão passa para a conta B
- **THEN** a resposta da conta A é descartada
