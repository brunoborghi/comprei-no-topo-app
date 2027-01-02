# Design: Entrada em paisagem

## D1 · Uma cena, não duas colunas

A decisão M-11 de `cume-todas-as-telas` manteve a proporção das colunas: a de acesso parava em 560 px e o resto era da marca. Essa parte cai: a cena ocupa a janela inteira e o acesso é um cartão de 400 px (336 px no tablet) na margem direita, ao lado do título. A outra parte de M-11 continua valendo: o título é a frase, e não o nome do produto, porque o logotipo já faz o papel do nome. O cartão segue o tema; a cena é grafite nos dois, como o painel da marca já era.

O botão do Google continua no primeiro viewport, porque o cartão fica na faixa de cima. A ordem de leitura é: marca, título, acesso, ilustração, momentos.

Janela baixa (menos de 760 px de altura): o título desce de `poster` para `posterSm`, as margens encolhem e a ilustração aceita 160 px. No tablet baixo, o parágrafo de apoio sai. Janela em pé: a ilustração para em 60% da largura e fica ancorada embaixo, para a história não virar uma parede.

## D2 · A ilustração fala a língua do app

`CntPinChart` passa a desenhar o que `CntSummitChart` e o logotipo já desenham: o nível tracejado do topo antigo com o rótulo "TOPO", que é a exceção de caixa alta do Cume, e o vale hachurado com `paintHatchLines` na cor do alfinete, do topo até a linha voltar a passar por ele. O vale cresce com a linha durante a revelação.

A área sob a linha se apaga nos últimos pixels antes do ponto de chegada. Antes ela terminava numa parede vertical, que não se via porque a ilustração encostava na coluna de acesso.

O que foi testado e descartado: cadeias de montanhas ao fundo, brilho atrás do ponto de chegada e paralaxe com o ponteiro. As duas primeiras são enfeite fora dos tokens, e a spec de acesso proíbe o banho violeta. A terceira é movimento que não explica nada.

## D3 · Os recursos são os momentos

`CntPinStory.moments` tem os cinco momentos, com o ponto da série em que cada um começa, o nome e a frase do cursor. A faixa sob a ilustração divide a largura nas mesmas proporções, e cada coluna diz o momento, o recurso do app que serve àquela hora e, a partir de 1200 px, uma frase.

| Momento | Recurso | Frase |
|---|---|---|
| Euforia | Mercado ao vivo | B3, EUA e cripto em tempo real, antes de decidir. |
| Topo | Meus ativos | Cada compra alfinetada no gráfico, com o preço médio. |
| Arrependimento | Risco e metas | Concentração, volatilidade e rebalanceamento com método. |
| Paciência | Proventos | Agenda e extrato da renda que chega enquanto você espera. |
| Novo topo | Travessia | Os marcos do caminho até a independência. |

Os nomes dos recursos são os rótulos da navegação. No celular a faixa não cabe: os cinco recursos viram pílulas, quando há altura.

## D4 · Movimento

Uma revelação só, de `CntMotion.story`, e nada em laço. A segunda linha do título pousa quando o alfinete cai no topo. Cada coluna da faixa entra quando a linha chega ao momento dela (`CntPinStory.reached`). Com movimento reduzido, tudo está pronto no primeiro quadro.

O cursor é um `ValueNotifier` da tela, de 0 a 1 da série. A ilustração o escreve com o ponteiro, e a faixa o escreve ao passar por uma coluna. Só a faixa e o pintor ouvem: a tela não é reconstruída.

## D5 · Texto

- Sobrelinha: "Investir é uma travessia".
- Título: "Todo mundo já comprou no topo.", mantido.
- Resposta: "O que importa é o que você faz depois."
- Apoio: "Acompanhe patrimônio, proventos e risco em um só lugar e decida com calma, em qualquer momento do gráfico."
- Cartão: "Entre com a conta Google autorizada. Sua carteira é privada, e só você a vê."
- Cursor: "Todo mundo está comprando", "Dá vontade de vender tudo", "Quem ficou seguiu aportando" e "O topo antigo ficou para trás". O topo não tem frase: o alfinete já diz "Você comprou aqui".

A entrada é um dos lugares do humor do nome (`assinatura.md`, seção 7). Nenhum texto promete resultado.
