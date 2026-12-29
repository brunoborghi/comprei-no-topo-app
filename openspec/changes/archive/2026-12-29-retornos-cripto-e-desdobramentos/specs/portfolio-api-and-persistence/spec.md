# Spec Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Câmbio do fechamento mensal de cripto
A série mensal de retornos MUST converter para reais o fechamento mensal de um ativo da classe `Cripto` quando a cotação é em dólar, mesmo que as transações do ativo estejam em reais. A cotação é em dólar salvo quando o ticker termina em `-BRL`.

#### Scenario: Cripto cadastrada em reais
- **GIVEN** um ativo `Cripto` com transações em BRL e fechamento mensal em dólar
- **WHEN** o relatório de retornos é construído
- **THEN** o saldo do mês é `quantidade × fechamento × câmbio mensal`, com fonte `close_fx`

#### Scenario: Mês sem câmbio
- **GIVEN** o mesmo ativo em um mês sem câmbio mensal disponível
- **WHEN** o relatório é construído
- **THEN** o saldo do mês é nulo e o motivo é `missing_close`

### Requirement: Eventos de quantidade com fechamentos ajustados
Quando o contexto de mercado declara que os fechamentos mensais são ajustados por desdobramentos, a série mensal de retornos MUST conciliar os eventos de mercado ocorridos com a posição aberta com os lançamentos de `Desdobramento`, `Grupamento` e `Bonificação` do livro, e MUST tratar o saldo de fechamento conforme o resultado. Sem a declaração, o comportamento anterior MUST ser preservado.

#### Scenario: Evento fora do período da posição
- **GIVEN** um evento de mercado anterior à primeira compra ou ocorrido com a posição zerada
- **WHEN** o relatório é construído
- **THEN** nenhum mês do ativo recebe `split_basis` por causa desse evento

#### Scenario: Evento conciliado
- **GIVEN** um evento de mercado com a posição aberta e um lançamento no livro de fator compatível, dentro da janela de conciliação
- **WHEN** o relatório é construído
- **THEN** os meses encerrados antes do lançamento usam a quantidade multiplicada pelo fator, com a estimativa `split_adjusted`
- **AND** os meses a partir do lançamento são calculados sem `split_basis`

#### Scenario: Evento não conciliado
- **GIVEN** um evento de mercado com a posição aberta sem lançamento correspondente no livro, ou um lançamento no livro, dentro da faixa coberta pelo feed do ticker, sem evento de mercado
- **WHEN** o relatório é construído
- **THEN** todos os meses do ativo com fechamento de mercado têm saldo nulo e motivo `split_basis`, inclusive os anteriores ao evento
