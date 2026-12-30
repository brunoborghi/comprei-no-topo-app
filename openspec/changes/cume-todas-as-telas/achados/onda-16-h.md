# Achados, Onda 16, frente H (sobras no Imposto e na Independência)

Respostas aplicadas: R-22, R-23 (Imposto), R-24 (Independência) e R-26. Medidas tiradas das capturas de 2560 no tema escuro, com os dados do catálogo.

| Item | Antes | Depois |
| :--- | :--- | :--- |
| Imposto, vazio ao lado do gráfico | Cerca de 390 px, à direita | Cerca de 90 px, agora embaixo do gráfico |
| Imposto, nome a valor do registro | Cerca de 2.000 px | Cerca de 910 px. A proposta estimava 750 |
| Independência, vazio ao lado do gráfico | Cerca de 500 px | Cerca de 180 px, embaixo de "Renda da carteira" |
| Independência, Magic Number | 4 + 1 | 3 + 2 |
| Independência, falha sem carteira | No alto | No meio |

## Depende da correção de `CntEqualHeightRow`

O defeito é o que a frente C registrou: a célula esticada não cresce quando o conteúdo aumenta depois. Nestas telas aparece ao abrir uma sanfona na célula mais baixa da linha. Reproduzido no Imposto em 2560: fechar "Operações comuns" e abrir "Imposto retido e DARF 6015" estoura 125 px.

Os registros em duas colunas usam a mesma linha: abrir um registro com muitas vendas ao lado de outro já aberto e mais curto deve estourar também. Este caso vem da leitura do código e não foi reproduzido, porque no catálogo todos os registros têm a mesma altura.

As duas situações precisam de teste depois que a correção do núcleo entrar.

## Escolhas sem decisão escrita

- "Cenários" e "Premissas do cálculo" continuam embaixo do gráfico, agora no card da composição. Embaixo de "Resultado", a sobra seria menor.
- "Composição do saldo · cenário base" passou a título de seção, com o mesmo texto. Antes era um subtítulo dentro de "Resultado".
- Um registro sozinho fica em meia largura, e não na linha toda.
- A partir de 768, a tela monta as páginas dos registros com `CntPagedCollection`, `CntFlowGrid` e `CntPager`. `CntPagedList` só aceita um item por linha.
- O que a pessoa abre ou fecha numa modalidade vale para todos os meses, como antes.

## Continua sobrando em 2560

- Na conta aberta, os valores param em 680, o limite de leitura. À direita fica vazio, e o resumo da linha vai até a borda.
- No Imposto, "Resumo para a declaração" tem o texto e a lista até 680 em cada coluna.
- Os indicadores param em 392 (G-02), e a direita da faixa fica vazia.
