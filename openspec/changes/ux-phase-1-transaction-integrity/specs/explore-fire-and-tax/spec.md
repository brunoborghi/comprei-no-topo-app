## ADDED Requirements

### Requirement: Revisão explícita da venda real
O IR SHALL identificar efeitos persistentes antes de gravar.

#### Scenario: Cancelamento
- **WHEN** a pessoa abre Registrar venda pelo relatório e cancela
- **THEN** a quantidade começa vazia salvo atalho explícito e nenhuma gravação ocorre

### Requirement: Consistência dos indicadores de mercado
O Buscador SHALL distinguir espera, nulo, zero e negativo desde o contrato.

#### Scenario: Paridade V10
- **WHEN** a mesma amostra congelada alterna entre tabela e cartões
- **THEN** ordem e contagem coincidem, nulo não recebe sinal positivo, zero conhecido permanece numérico e espera não anuncia zero resultados
