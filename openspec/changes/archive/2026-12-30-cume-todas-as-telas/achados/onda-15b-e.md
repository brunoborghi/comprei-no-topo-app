# Achados da onda 15b, frente E (Independência financeira)

As duas respostas do responsável são de 30/12/2026.

## 15b.9 na Independência

- A tela usa `PortfolioReadNotice`. Sem conexão e com leitura falha, mostra um aviso só, com a hora da carteira (`lastReadAt`) e uma nova tentativa. A frase própria saiu.
- O aviso de dado antigo com conexão também mostra a hora da carteira.
- Sem conexão, mas sem leitura falha, o aviso não traz a hora. Diz "Os dados já carregados continuam na tela e podem estar desatualizados.", como nas outras sete telas.
- A falha sem dado não mudou: já era um aviso só, com a causa "Você está sem conexão.".

## Projeção com valores ocultos

- `_MaskedProjection` saiu. A tela usa `CntFireProjectionChart` com `isMasked`, e as curvas partem do zero.
- O teste procura ano da chegada, meta e valor em dinheiro nos textos e na semântica. A mesma busca acha esses dados com valores à vista.

## Aberto: o prazo pode ser estimado pela forma da curva

Com valores ocultos, a tela continua mostrando a porcentagem alcançada da meta. Com a escala a partir do zero, a altura da curva em relação ao primeiro ponto passa a ser legível. A meta fica em 100 ÷ porcentagem vezes a altura do primeiro ponto, e o ano em que a curva passa dali é o da chegada. Com os números de `fire_numbers_test.dart` (9,7% alcançado, 15 anos e 1 mês), a conta aponta o 16º ano. Nenhum texto diz o ano, e nenhum valor em dinheiro sai daí. Antes, a escala sem zero não permitia essa conta. Falta o responsável dizer se aceita, ou se a porcentagem também fica coberta.

## Escolhas sem decisão escrita

- **Lugar do aviso de dado antigo:** sai do conteúdo, abaixo do título, e vai para o topo da rolagem, onde já ficava o de conexão.
- **Catálogo:** estados novos "Dado antigo sem conexão" e "Falha sem conexão". A tela não tem imagem de referência.
