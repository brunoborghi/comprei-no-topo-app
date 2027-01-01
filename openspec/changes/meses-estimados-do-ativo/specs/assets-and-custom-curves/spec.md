# Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Mês estimado na rentabilidade mensal do ativo
A grade mensal do Raio-X MUST mostrar a taxa confirmada do mês. Sem ela, MUST mostrar a de `estimatedMonths`, com marca visível e o motivo na leitura e no leitor de tela. Sem as duas, MUST mostrar "—". O app MUST NOT calcular a taxa do mês.

#### Scenario: Mês só com taxa estimada
- **GIVEN** um mês sem `returnPct` na série confirmada e presente em `estimatedMonths`
- **WHEN** o usuário abre a visão Técnica do Raio-X
- **THEN** a célula mostra a taxa estimada com um ponto no canto
- **AND** a leitura da célula diz "Estimado" e o motivo

#### Scenario: Mês confirmado
- **WHEN** a série confirmada tem a taxa do mês
- **THEN** ela aparece sem marca, mesmo que `estimatedMonths` traga o mês

#### Scenario: Mês sem taxa
- **WHEN** nenhuma das duas listas tem a taxa do mês
- **THEN** a célula mostra "—"

#### Scenario: Relatório anterior à mudança
- **WHEN** o relatório não traz `estimatedMonths`
- **THEN** a tela fica igual à de antes

### Requirement: Contas com mês estimado
"Meses positivos", "Pior mês", o total do ano, os períodos, a queda máxima e a faixa central MUST incluir os meses estimados fechados e MUST avisar quando algum entrou na conta.

#### Scenario: Resumo com meses estimados
- **GIVEN** cinco meses estimados entre os meses fechados
- **WHEN** a grade é mostrada
- **THEN** "Meses positivos" traz "Inclui 5 meses estimados"
- **AND** "Pior mês" traz "Mês estimado" quando o pior é um deles, ou a mesma contagem quando não é

#### Scenario: Valores ocultos
- **GIVEN** valores ocultos
- **WHEN** a grade é mostrada
- **THEN** as taxas e as marcas continuam visíveis

### Requirement: Período sem retorno diz o que falta
Rentabilidade por período MUST dizer que falta o CDI ou o Ibovespa só quando alguma janela tem o retorno do ativo e nenhuma tem o do índice. A janela com mês sem retorno do ativo MUST mostrar o mês mais recente que falta e o motivo de `points[].gap`, sem o código.

#### Scenario: Falta o índice
- **GIVEN** uma janela com o retorno do ativo e nenhuma com o do Ibovespa
- **WHEN** o usuário abre a visão Técnica do Raio-X
- **THEN** a tabela avisa que o Ibovespa está indisponível

#### Scenario: Falta o mês do ativo
- **GIVEN** o último mês fechado sem retorno, com `gap` igual a `missing_price`
- **WHEN** o usuário abre a visão Técnica do Raio-X
- **THEN** as janelas que o incluem dizem o mês e "Sem preço de fechamento"
- **AND** não há aviso de índice indisponível

#### Scenario: Faltam os dois
- **GIVEN** o último mês fechado sem retorno e o Ibovespa sem dado
- **WHEN** o usuário abre a visão Técnica do Raio-X
- **THEN** só o motivo do mês aparece

### Requirement: Risco estimado do ativo
Volatilidade, Sharpe e Beta do ativo MUST mostrar "Estimado" quando têm valor e `estimate` não é nulo, e a ajuda MUST dizer quantos dos meses são estimados a partir de `estimatedN`. A coluna Volatilidade da Tabela MUST levar a marca.

#### Scenario: Amostra completada
- **GIVEN** uma volatilidade com `n = 14`, `estimate = estimated_months` e `estimatedN = 5`
- **WHEN** o usuário abre o Raio-X
- **THEN** a legenda é "Estimado · 14 meses em comum" e a ajuda diz "5 de 14 meses estimados"

#### Scenario: Amostra insuficiente
- **GIVEN** um indicador sem valor, com `reason = insufficient_overlap` e `n = 11`
- **WHEN** o usuário abre o Raio-X
- **THEN** a legenda é "Precisa de 12 meses. Há 11", sem o selo
