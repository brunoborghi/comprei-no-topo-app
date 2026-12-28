# Spec Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Histórico de eventos de mercado não regride
O cache compartilhado de eventos corporativos MUST guardar o início da faixa coletada com sucesso e MUST fundir cada coleta nova com o histórico salvo. Uma coleta parcial, de faixa menor ou com fonte em falha MUST NOT remover eventos salvos. Eventos de quantidade iguais em tipo, data e razão MUST aparecer uma única vez.

#### Scenario: Coleta de faixa menor
- **GIVEN** um histórico salvo com eventos de dez anos
- **WHEN** uma coleta de um ano é gravada
- **THEN** os eventos anteriores continuam no histórico e o início da faixa coberta não muda

#### Scenario: Fonte de desdobramentos em falha
- **GIVEN** um histórico salvo com um desdobramento
- **WHEN** a fonte de desdobramentos falha e a de proventos responde
- **THEN** o desdobramento salvo é mantido e o ticker é informado como em falha

#### Scenario: Desdobramento repetido
- **GIVEN** duas coletas que trazem o mesmo desdobramento
- **WHEN** o histórico é fundido
- **THEN** ele contém um único evento para aquela data e razão

### Requirement: Lançamento do livro anterior à cobertura do feed
A conciliação de eventos de quantidade MUST aceitar, com o fator do livro, um lançamento de `Desdobramento`, `Grupamento` ou `Bonificação` cuja data é anterior ao início da faixa coberta pelo feed do ticker. Quando o feed do ticker está em falha, a série MUST bloquear apenas os meses a partir do evento.

#### Scenario: Desdobramento antigo só no livro
- **GIVEN** um lançamento de desdobramento anterior ao início da cobertura do feed e nenhum evento de mercado
- **WHEN** o relatório de retornos é construído
- **THEN** os meses anteriores ao lançamento usam a quantidade multiplicada pelo fator do livro, com a estimativa `split_adjusted`
- **AND** nenhum mês recebe `split_basis`

#### Scenario: Lançamento sem par dentro da cobertura
- **GIVEN** um lançamento de desdobramento dentro da faixa coberta e nenhum evento de mercado
- **WHEN** o relatório é construído
- **THEN** os meses com fechamento de mercado recebem `split_basis`

### Requirement: Renda estimada no resumo gerencial
O resumo gerencial por ativo MUST contar, no mês da data-ex, o provento de um direito sem data de pagamento cujo valor unitário e quantidade são conhecidos, com a estimativa `ex_date_income`. Em dólar, MUST aplicar retenção de 30% e a PTAX de venda da data-ex. O livro oficial de proventos e a série mensal estrita MUST NOT mudar.

#### Scenario: Evento sem data de pagamento
- **GIVEN** um ativo com um evento de provento sem data de pagamento e posição na data-ex
- **WHEN** o resumo gerencial é construído
- **THEN** a renda do mês da data-ex inclui o provento e o ativo tem a estimativa `ex_date_income`
- **AND** `dividendsSummary` não inclui esse provento

#### Scenario: Evento equivalente ao oficial
- **GIVEN** um direito oficial pago e um evento sem pagamento do mesmo ticker, com datas a até 5 dias e valor unitário a até 2%
- **WHEN** o resumo gerencial é construído
- **THEN** o provento é contado uma vez

### Requirement: Custo em reais de compras em dólar
A consolidação MUST calcular o custo em reais de uma compra em dólar pela PTAX de venda da data da compra quando o total em reais do lançamento não permite derivar o câmbio, e MUST marcar o custo com a estimativa `ptax_cost`. Sem PTAX para a data, o custo MUST permanecer ausente com o motivo `missing_cost_fx`.

#### Scenario: Compra importada em dólar
- **GIVEN** uma compra em dólar cujo total em reais é igual ao total em dólar
- **WHEN** a carteira é consolidada com a PTAX da data disponível
- **THEN** o custo em reais é `quantidade × preço × PTAX` e o ativo não tem `missing_cost_fx`

### Requirement: Preço de título do Tesouro por data-base
A consolidação MUST usar o preço unitário mais recente de um título do Tesouro com data-base de até 10 dias corridos, e MUST informar essa data-base como data da avaliação. A classe cujos ativos não têm preço MUST devolver rentabilidade e variação nulas.

#### Scenario: Preço do dia anterior
- **GIVEN** um título com preço unitário de data-base anterior à data de corte em 3 dias
- **WHEN** a carteira é consolidada
- **THEN** o saldo usa esse preço e a avaliação informa a data-base

#### Scenario: Título sem preço
- **GIVEN** uma classe cujo único ativo não tem preço
- **WHEN** o resumo por classe é construído
- **THEN** a rentabilidade e a variação da classe são nulas

### Requirement: Ativos de curva no resumo gerencial
A série mensal MUST usar a curva do cadastro do ativo quando nenhum lançamento informa curva, com a estimativa `asset_curve`. O resumo gerencial de um ativo de curva única MUST usar o rendimento diário da curva nos dias com saldo, com a estimativa `daily_curve`.

#### Scenario: Curva só no cadastro
- **GIVEN** um ativo com aportes mensais sem curva nos lançamentos e curva no cadastro
- **WHEN** o relatório é construído
- **THEN** o saldo de cada mês segue a curva e o acumulado não se concentra no último mês

#### Scenario: Resgate total e reaplicação no mesmo mês
- **GIVEN** um ativo de curva resgatado por inteiro no dia 5 e reaplicado no dia 25
- **WHEN** o resumo gerencial é construído
- **THEN** a taxa do mês corresponde aos dias com saldo

### Requirement: Rentabilidade gerencial por classe
O relatório de retornos MUST incluir `managementScope.classes`, com o acumulado gerencial de cada classe com posição no período, sua qualidade, o número de meses contados e bloqueados, as estimativas e o primeiro bloqueio. Um mês bloqueado MUST NOT anular o acumulado: a classe fica com qualidade `partial`.

#### Scenario: Classe com um mês bloqueado
- **GIVEN** uma classe com um membro bloqueado em um mês
- **WHEN** o relatório é construído
- **THEN** o acumulado da classe é devolvido, a qualidade é `partial` e o mês bloqueado é contado

#### Scenario: Conversão dentro da classe
- **GIVEN** uma conversão entre dois ativos da mesma classe
- **WHEN** o relatório é construído
- **THEN** a conversão não é fluxo da classe

### Requirement: Rentabilidade do ativo encadeada nos negócios
A rentabilidade gerencial de um ativo com quantidade e preço por negócio SHALL avaliar a posição em cada compra ou venda pelo valor do próprio negócio e encadear os trechos.

#### Scenario: Compra grande depois de uma alta
- **GIVEN** um ativo comprado a 10, que vale 20 quando o titular compra quatro vezes a posição no fim do mês
- **WHEN** o resumo gerencial é calculado
- **THEN** a taxa do mês reflete a alta de 10 para 20 e a variação posterior, sem diluição pelo aporte

#### Scenario: Ativo sem cotação mensal
- **GIVEN** um ativo com os meses marcados a custo e duas compras em preços diferentes
- **WHEN** o resumo gerencial é calculado
- **THEN** a variação entre as duas compras entra no mês da segunda compra

### Requirement: Histórico do código anterior
A linha de um ativo que sucedeu outro por mudança de código catalogada SHALL encadear o histórico do antecessor e declarar a estimativa `predecessor`.

#### Scenario: Troca no mesmo dia
- **GIVEN** um par do catálogo, com a venda que zera o antecessor e a primeira compra do sucessor no mesmo dia
- **WHEN** o resumo gerencial é calculado
- **THEN** a rentabilidade do sucessor começa no primeiro mês do antecessor

#### Scenario: Par fora do catálogo
- **GIVEN** a venda total de um ativo e a compra de outro no mesmo dia, sem par no catálogo
- **WHEN** o resumo gerencial é calculado
- **THEN** os dois ativos seguem separados

### Requirement: Provento publicado por duas fontes
O livro de proventos e o total de proventos do ativo SHALL contar uma vez a distribuição que o feed publica como total e a fonte oficial publica em parcelas.

#### Scenario: Total coberto pelas parcelas
- **GIVEN** um total do feed sem data de pagamento e, um dia antes, duas parcelas de outra fonte que somam o mesmo valor unitário
- **WHEN** o livro de proventos é montado
- **THEN** o livro tem as duas parcelas e nenhum pagamento não encontrado

#### Scenario: Parcela que falta
- **GIVEN** um total do feed de 1,00 por cota e uma parcela de outra fonte de 0,60
- **WHEN** o livro de proventos é montado
- **THEN** o pagamento não encontrado é de 0,40 por cota
