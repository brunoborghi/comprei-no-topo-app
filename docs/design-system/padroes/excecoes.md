# Exceções aprovadas

Para quem viu uma tela fugir da regra e quer saber se pode copiar. Ao fim, você sabe o que foi aprovado, onde e por quê.

Tela nova segue a regra, e não a exceção. Exceção nova precisa de uma decisão do responsável pelo produto, numa [mudança OpenSpec](../../guias/mudanca-openspec.md), e de uma linha aqui. Os códigos são os do [registro de decisões](../../../openspec/changes/archive/2026-12-30-cume-todas-as-telas/decisoes.md).

## De página

| Tela | Exceção | Por quê | Decisão |
|---|---|---|---|
| Meus ativos | Em 1440 px, "Distância do topo" fica abaixo do saldo. Em 1200, 1920 e 2560, ao lado | Vem da largura mínima de cada bloco | R-05 |
| Posição de um ativo | Colunas de 392 px no mínimo, em Meus ativos e no Raio-X. No resto, 392 é o máximo de um indicador | A mesma posição se lê igual nos dois lugares | R-07 |
| Mercado | As velas têm no mínimo 540 px de altura com RSI ou MACD e 460 sem, e crescem com a janela | Os indicadores dividem a altura com as velas | R-09, M-05 |
| Mercado | Com cinco ou mais, os cartões de índice ocupam a linha toda e passam de 392 px | A falha à direita parecia um cartão faltando | R-25 |
| Mercado e Raio-X | A roda do mouse sobre as velas rola a página. Com Ctrl ou Cmd, amplia | A página não fica presa no gráfico | M-06 |
| Risco e metas | A barra e a legenda das metas param em 392 px, mesmo com espaço à direita | Em coluna larga, o valor fica longe do nome da classe | R-11 |
| Entrada | O nome do produto fica menor que a frase, e as colunas mantêm a proporção em 2560 px | O logotipo já faz o papel do nome | M-11 |

As de valores ocultos estão em [Valores ocultos](../conteudo/valores-ocultos.md#onde-a-tela-cobre-mais).

## De movimento

A regra: nada se move em laço, a não ser o esqueleto e o indicador de espera, e o conteúdo de uma aba troca sem transição. Estas são as exceções. Com movimento reduzido, as da Travessia ficam paradas, e a entrada troca de cena sem deslocar o texto.

| Onde | Exceção | Componente |
|---|---|---|
| Travessia, Linha | O ponto de hoje solta uma onda em laço | [CntJourneyChart](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntjourneychart%2Festados) |
| Travessia, Linha | Os alfinetes caem em sequência, uma vez | `CntJourneyTimeline` |
| Travessia, Renda | O halo do ponto de hoje da escada pulsa em laço | [CntIncomeStairs](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntincomestairs%2Festados) |
| Travessia, abas | O conteúdo sobe um pouco e esmaece ao trocar de aba | `journey_content.dart` |
| Entrada | A cena segue a rolagem da pessoa. Com a rolagem e o ponteiro parados, nada se move | Página de entrada |

As da Travessia foram aprovadas na [direção visual](../../../openspec/changes/archive/2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md) dela. A da entrada está em [entrada-travessia](../../../openspec/changes/entrada-travessia/).

A marca também se move em laço quando serve de indicador de espera: é o mesmo papel do esqueleto, e não uma exceção.

Conferido em 2027-01-02.
