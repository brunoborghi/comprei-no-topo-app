# Desenho

## Leitura de cada mês

1. `returns.instruments[].points[].returnPct`, se existir.
2. Senão, `managementScope.instruments[].estimatedMonths` do mesmo mês, marcado.
3. Senão, "—".

O app não calcula taxa mensal. As composições que já existiam (ano, períodos e queda máxima) usam os mesmos meses da grade. O acumulado do ativo continua sendo o `linkedPct` publicado: o produto dos meses pode ser outro, porque mês a custo fica de fora.

## Marca

- Um ponto no canto de cima da célula, na tinta do número. A hachura já significa perda no celular, e o tracejado, mês em andamento.
- O ponto também aparece no total do ano que inclui mês estimado.
- Na tabela de dados e na coluna da Tabela, o texto é "est.".
- A marca não depende de dinheiro e aparece igual com os valores ocultos.

## Selo do risco

O selo acompanha o valor. Sem valor (`insufficient_overlap`), fica só "Precisa de 12 meses. Há N", e a ajuda diz quantos dos N são estimados.

## Diferença conhecida entre a grade e o risco

A API também conta como estimado, em `estimatedN`, o mês que tem taxa na série confirmada com `quality = estimated`. A grade marca só os meses de `estimatedMonths`. Por isso, o número de pontos pode ser menor que `estimatedN`.
