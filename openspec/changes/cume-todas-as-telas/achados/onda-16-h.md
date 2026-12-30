# Achados, Onda 16, frente H (sobras no Imposto e na Independência)

Respostas aplicadas: R-22, R-23 (Imposto), R-24 (Independência) e R-26. Medidas tiradas das capturas de 2560 no tema escuro, com os dados do catálogo.

| Item | Antes | Depois |
| :--- | :--- | :--- |
| Imposto, vazio ao lado do gráfico | Cerca de 390 px, à direita | Cerca de 90 px, agora embaixo do gráfico |
| Imposto, nome a valor do registro | Cerca de 2.000 px | Cerca de 910 px. A proposta estimava 750 |
| Independência, vazio ao lado do gráfico | Cerca de 500 px | Cerca de 180 px, embaixo de "Renda da carteira" |
| Independência, Magic Number | 4 + 1 | 3 + 2 |
| Independência, falha sem carteira | No alto | No meio |

## Correção de `CntEqualHeightRow` necessária

Sem a correção da frente D, abrir uma sanfona na célula mais baixa da linha estourava. No Imposto em 2560, fechar "Operações comuns" e abrir "Imposto retido e DARF 6015" passava 125 px. Com a correção, já na base deste ramo, não estoura, e `cume_imposto_test.dart` cobre o caso.

Os registros em duas colunas usam a mesma linha. O teste abre dois registros vizinhos, mas no catálogo eles têm a mesma altura. Alturas diferentes não foram testadas nesta tela.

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
