## ADDED Requirements

### Requirement: Resultado do recálculo da carteira
O Flutter MUST mostrar o resultado gravado do recálculo e avisar falha somente quando ele não for confirmado ou a carteira não puder ser relida. O app MUST NOT reenviar o recálculo automaticamente.

#### Scenario: Recálculo demorado na Web
- **GIVEN** o app aberto no navegador
- **WHEN** a API responde depois do limite de conexão e antes do limite de espera do recálculo
- **THEN** o app aguarda a resposta, relê a carteira e mostra os dados novos sem aviso de falha

#### Scenario: Resposta perdida de um recálculo gravado
- **WHEN** o recálculo é gravado e a resposta não chega ao app
- **THEN** o app consulta o recibo pela chave da operação e relê a carteira
- **AND** mostra os dados novos sem aviso de falha e sem um segundo envio

#### Scenario: Recálculo não gravado
- **WHEN** a resposta não chega e a API não tem recibo da operação
- **THEN** o app cancela a tentativa pendente, mantém os últimos dados e avisa a falha, com "Tentar de novo"
