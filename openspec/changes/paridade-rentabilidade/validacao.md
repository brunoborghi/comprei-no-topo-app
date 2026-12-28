# Validação

Rodada de 28/12/2026, depois do deploy das Ondas 1 a 8 e da reconciliação da carteira do titular. A referência é a rentabilidade total que o Investidor10 mostra por carteira, tipo e ativo. Este arquivo não traz saldos, tickers do titular nem taxas absolutas: só contagens, diferenças em pontos percentuais e causas.

## Como foi feita

Os números foram lidos das duas telas e comparados à mão, com as tolerâncias de D7. `tool/parity/compare.cjs` não foi usado nesta rodada.

Dois limites da referência valem para tudo abaixo:
- A rentabilidade deles não acompanha o preço durante o dia; a variação acompanha. Ativos voláteis diferem alguns pontos só por isso.
- A regra de cálculo deles não é pública e não é a mesma em todos os ativos. Em ativos de um ciclo só, bate com variação mais proventos sobre o custo. Em stocks, bate com a rentabilidade em dólar encadeada no preço de cada compra.

## Resultado

| Grupo | Tolerância | Dentro | Fora |
|---|---|---|---|
| Carteira | 3 | sim | |
| FIIs, por ativo | 4 | 8 de 8 | |
| Ações BR, por ativo | 5 | 6 de 11 | 5 |
| Renda fixa, por ativo | 2 | 5 de 5 | |
| Previdência | 2 | 1 de 1 | |
| Tesouro | 2 | 1 de 1 | |
| Classes, exceto Stocks EUA | 5 | 6 de 7 | Ações BR |

BDRs e Cripto não têm tolerância por ativo em D7; ficaram a menos de 2 pontos.

Stocks EUA não tem tolerância: a referência é em dólar e o nosso número é em reais. Dos 11 ativos, 8 ficaram a menos de 5 pontos. A classe ficou cerca de 120 pontos abaixo.

Estado do livro: as 8 classes com posição têm rentabilidade, sem mês bloqueado; nenhum ativo dos EUA sem custo; o título do Tesouro tem preço e saldo. Conferido pela resposta da API e, depois da Onda 9, na tela do app: as 8 classes mostram rentabilidade, os ativos dos EUA mostram ganho sobre o custo e o título do Tesouro mostra saldo. Na lista de ativos, parte das linhas não foi vista, e o rótulo do código anterior não foi conferido no detalhe do ativo.

## Exceções e causas

| Exceção | Diferença | Causa |
|---|---|---|
| Ação BR com compras em vários anos | 14 abaixo | Não provada. Os preços e os proventos do livro sustentam o nosso número. O da referência é igual a variação mais proventos sobre o custo atual. |
| Ação BR com dois ciclos, o segundo no prejuízo | 8 abaixo | Não provada. |
| Ação BR com três compras em queda | 8 abaixo | Não provada. A referência bate com a conta simples sobre o custo. |
| Ação BR com dois ciclos e bonificação | 5 abaixo | Provável método: a referência considera só o ciclo atual. |
| Ação BR com dois ciclos e proventos altos | 13 abaixo | Não provada. Antes da Onda 8 estava a 3 pontos; o encadeamento por negócio dá um número menor que o deles. |
| Classe Ações BR | 15 acima | Não provada. Só com preço a classe rende menos da metade do total; o resto são proventos, de 1% a 11% ao ano sobre o saldo. A classe inclui posições já vendidas. |
| Classe Stocks EUA | 120 abaixo | Não provada. A simulação abaixo descartou os meses marcados a custo e a moeda. |
| Stock com código anterior | 25 acima | Moeda e preço do dia. Antes da Onda 8 estava quase 290 abaixo. |
| Stock com duas compras | 14 abaixo | Não investigada. |
| Stock comprada no mês anterior | 24 abaixo | Preço do dia. |

## Defeitos achados e corrigidos na validação

| Defeito | Efeito | Correção |
|---|---|---|
| Provento parcelado contado em dobro: o total anunciado entrava por cima das parcelas oficiais | Ações com provento parcelado muito acima; a carteira parecia dentro por compensação | API #71 |
| Preço do Tesouro dependia de um snapshot de 12 horas e de uma planilha lenta | Título sem preço e sem rentabilidade | API #71 |
| Posição aberta e fechada no mês com prejuízo dava −100% | Mês bloqueado em duas classes | API #71 |
| Aporte grande depois de uma variação diluía o mês | Ativos com uma compra grande muito abaixo | API #72 (Onda 8) |
| Ativo com meses marcados a custo perdia a variação entre negócios | Idem | API #72 (Onda 8) |
| Ativo que mudou de código começava do zero | Idem | API #72 (Onda 8) |
| Total do feed já pago por outra fonte aparecia como pagamento não encontrado | Livro de proventos e total de proventos por ativo inflados | API #75 (Onda 9) |

## Simulação: encadeamento por negócio na classe

Feita no navegador sobre os dados da rodada, sem código no repositório. A classe foi recalculada de dois jeitos: como o motor faz (soma dos saldos, aporte ponderado por dias) e encadeada em cada negócio, com o preço dos outros membros interpolado entre os fins de mês. A emulação não tem os proventos estimados do motor, então o resultado é a variação entre os dois métodos aplicada ao número do motor.

| Classe | Efeito do encadeamento | Posição frente à referência |
|---|---|---|
| Ações BR | cerca de 28 pontos a menos | sai de 15 acima para cerca de 14 abaixo |
| FIIs | cerca de 1 ponto a menos | continua dentro |
| Stocks EUA | nenhum | continua cerca de 120 abaixo |
| BDRs, Cripto | nenhum | sem mudança |

Em dólar e só com preço, a classe Stocks EUA encadeada fica cerca de 145 pontos abaixo da referência com todos os membros, e 180 só com os que seguem em carteira. Nenhuma combinação de método e moeda reproduz o número da referência.

Conclusão: o encadeamento na classe não foi implementado. Os meses marcados a custo pesam pouco na classe Stocks EUA, ao contrário do que a primeira rodada registrou.

## Rodada depois da Onda 9

Reconciliação com a API #75, no mesmo dia.

- Pagamentos não encontrados na lista do livro: de 164 para 61. O valor caiu 88%. A lista mostra no máximo 500 direitos, e entradas mais antigas entraram no lugar das duplicatas.
- Total recebido em todo o período: igual.
- Total de proventos por ativo: caiu de 35% a 50% nos ativos com duplicatas; igual nos que só têm registro do feed.
- Carteira: igual. Classes: variação de até 1 ponto, exceto Stocks EUA (5 pontos), que não tem provento afetado. O mercado andou entre as duas reconciliações, e o efeito da correção não foi separado do preço do dia.

## Em aberto

- A diferença da classe Stocks EUA. A simulação descartou o encadeamento na classe e a moeda como causas.
- Mostrar a rentabilidade de Stocks EUA também em dólar, se o titular quiser comparar com a referência.
- As mudanças de código de fundos não estão no catálogo novo. A referência não encadeia esses casos.
- As quatro exceções de Ações BR sem causa provada.
- Rodar a comparação pelo script, com Stocks EUA em dólar.
