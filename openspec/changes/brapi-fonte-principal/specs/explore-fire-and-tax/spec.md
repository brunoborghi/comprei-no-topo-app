# Spec Delta: explore-fire-and-tax

## ADDED Requirements

### Requirement: Classe do ativo vinda do catálogo
Em Explorar, a classe de cada ativo SHALL ser a que a API informa no catálogo. O app SHALL NOT deduzir a classe pela moeda quando a API a informar.

#### Scenario: ETF e BDR
- **WHEN** o catálogo devolve um ETF e um BDR negociados em reais
- **THEN** o primeiro aparece como ETF e o segundo como BDR
- **AND** nenhum dos dois aparece como Ações BR

#### Scenario: Cripto
- **WHEN** o catálogo devolve um criptoativo
- **THEN** ele aparece como Cripto

#### Scenario: Fundo listado que não é imobiliário
- **WHEN** o catálogo devolve um FI-Infra, um Fiagro, um FIP ou um FIDC com a classe `Fundos Listados`
- **THEN** ele aparece como Fundos Listados, com preço de bolsa
- **AND** não aparece como FIIs nem como Previdência / Outros

### Requirement: Classe Fundos Listados na carteira
O app SHALL aceitar `Fundos Listados` como classe de ativo no registro, na carteira e nos gráficos por classe. Um ativo dessa classe SHALL ser precificado pela cotação de bolsa, como um FII, e SHALL NOT ser tratado como produto de curva própria. Posições já gravadas com outra classe SHALL NOT mudar de classe sozinhas.

#### Scenario: Registro de um fundo listado
- **WHEN** o titular registra uma compra e escolhe a classe Fundos Listados
- **THEN** a posição é gravada com `assetClass` igual a `Fundos Listados`
- **AND** o saldo acompanha a cotação de bolsa

#### Scenario: Posição antiga
- **WHEN** a carteira tem um FI-Infra gravado como `FIIs` antes desta mudança
- **THEN** ele continua como FIIs até o titular editar a classe

#### Scenario: Imposto apurado pela API
- **WHEN** a API devolve a apuração de uma venda de ativo da classe Fundos Listados, com ganho isento ou a conferir
- **THEN** o app exibe o que a API apurou
- **AND** não calcula imposto por conta própria

### Requirement: Fundos Listados na apuração do imposto
A tela de imposto SHALL mostrar as linhas de `listedFunds` do mês junto das modalidades, com o rótulo "Fundos Listados" e os valores que a API mandou. O app SHALL NOT calcular, somar nem deduzir imposto dessas linhas. Um relatório sem o campo SHALL valer como lista vazia.

#### Scenario: Linha isenta de FI-Infra
- **WHEN** o mês traz uma linha com `mode` igual a `fi_infra` e ganho em `exempt`
- **THEN** a linha mostra o ganho como isento e "Sem imposto"
- **AND** com `result` nulo, o resultado e o ganho isento aparecem como "A conferir"

#### Scenario: Linha a conferir
- **WHEN** o mês traz uma linha com `mode` igual a `review`, ou com um `mode` que o app não conhece
- **THEN** a linha aparece marcada "A conferir", sem valor de imposto
- **AND** nenhum zero aparece no lugar do custo, do resultado ou do imposto

#### Scenario: Mês sem total
- **WHEN** a API devolve nulos o imposto do mês e o valor da guia
- **THEN** o total, o selo do mês e a guia mostram "A conferir"
- **AND** não aparecem "Sem DARF" nem R$ 0,00 no lugar deles

#### Scenario: Valores ocultos
- **WHEN** os valores estão ocultos
- **THEN** o dinheiro das linhas de Fundos Listados fica coberto, e o estado "A conferir" continua visível

### Requirement: Fundos Listados no PDF do imposto
O PDF do imposto SHALL trazer uma ficha com as linhas de `listedFunds` de cada mês: vendas, custo, despesas, resultado, ganho isento e imposto, com os valores que a API mandou. O app SHALL NOT calcular imposto nem somar essas linhas. Sem linhas no ano, a ficha SHALL NOT aparecer.

#### Scenario: Ficha com linha isenta e linha a conferir
- **WHEN** o titular gera o PDF de um ano com uma linha `fi_infra` e uma linha `review`, ou com um `mode` que o app não conhece
- **THEN** a linha de FI-Infra mostra "Sem imposto"
- **AND** a outra mostra "A conferir" no custo, no resultado e no imposto, nunca zero

#### Scenario: Ganho isento de FI-Infra nos rendimentos isentos
- **WHEN** o ano tem ganho isento em ações e em FI-Infra
- **THEN** a ficha de rendimentos isentos mostra cada um na sua tabela, por mês
- **AND** nenhum valor soma os dois
- **AND** FI-Infra com resultado nulo aparece como "A conferir", e com prejuízo não aparece nessa ficha

#### Scenario: Relatório sem Fundos Listados
- **WHEN** `listedFunds` vem vazio ou ausente em todos os meses
- **THEN** o PDF não traz a ficha nem a tabela de ganhos isentos de Fundos Listados

### Requirement: Aviso de classe do fundo
A tela de imposto SHALL mostrar um aviso para cada item de `classNotices`, com o texto da API e um caminho para o Raio-X do ativo. O app SHALL NOT mudar a classe sozinho.

#### Scenario: Fundo gravado em outra classe
- **WHEN** a apuração traz um aviso para um ativo gravado como `FIIs`
- **THEN** a tela mostra o texto da API e "Abrir Raio-X"
- **AND** tocar no caminho abre o Raio-X desse ativo

#### Scenario: Sem avisos
- **WHEN** `classNotices` vem vazio ou ausente
- **THEN** nenhum aviso de classe aparece
