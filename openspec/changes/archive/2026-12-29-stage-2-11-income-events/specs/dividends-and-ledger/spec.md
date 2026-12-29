## ADDED Requirements

### Requirement: Direito a proventos, moeda e reconciliação
O consolidado SHALL ligar cada pagamento ao direito, à sua base monetária e à eventual contraparte manual, sem deduplicar apenas por data ou ticker.

#### Scenario: Um ativo foi vendido após a data de direito e recebeu duas parcelas em datas distintas
- **WHEN** um ativo foi vendido após a data de direito e recebeu duas parcelas em datas distintas
- **THEN** cada parcela mantém a quantidade histórica correta e não reaparece se já vinculada ao extrato

#### Scenario: A data de pagamento ou o câmbio de evento internacional está ausente
- **WHEN** a data de pagamento ou o câmbio de evento internacional está ausente
- **THEN** o evento não vira pagamento confirmado por data ex e o total em reais sinaliza cobertura incompleta

#### Scenario: Conferência de quantidade elegível
- **WHEN** o direito era de dez unidades, com valor unitário sintético de 2 BRL, retenção informada de 3 BRL e nenhuma outra despesa
- **THEN** a memória apresenta bruto de 20 BRL e líquido de 17 BRL mesmo que a posição atual esteja encerrada
