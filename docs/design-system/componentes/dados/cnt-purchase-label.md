# CntPurchaseLabel

O que se lê sobre uma compra marcada no gráfico: data, quantidade, preço e a variação desde então.

![CntPurchaseLabel no tema claro: leitura de uma compra com data, quantidade, preço e variação, de uma compra perto do topo e de um grupo de compras](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-purchase-label-claro.png#only-light)
![CntPurchaseLabel no tema escuro: leitura de uma compra com data, quantidade, preço e variação, de uma compra perto do topo e de um grupo de compras](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-purchase-label-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntpurchaselabel%2Festados)

## Anatomia

1. **Título**, só perto do topo e com o tom descontraído ligado: "Você comprou aqui".
2. **Movimento e data.**
3. **Quantidade e preço**, opcionais.
4. **Variação desde então**, opcional: um [CntDelta](cnt-delta.md).
5. **Quantas perto da máxima**, só em grupo.

A etiqueta é só o texto. A caixa em volta é de quem usa.

## Variantes

| Uso | Como | O que muda |
|---|---|---|
| Uma compra | `date`, `quantity`, `price` | "Compra" e a data |
| Um grupo | `count` e `until` | "4 compras", o período e o preço "em média" |
| Outro movimento | `name` e `plural` | "Venda" no lugar de "Compra" |

## Estados

| Estado | O que muda |
|---|---|
| Perto da máxima de 52 semanas (`nearTop`) | O leitor de tela diz. Na tela, só com o tom descontraído |
| Sem preço | A linha de quantidade e preço some |
| Valores ocultos | Quantidade e preço viram pontos. Data, número de compras e variação continuam |

## Quando usar e quando não usar

Use para:

- a etiqueta de um alfinete ou de um movimento nas velas.

Não use para:

- a lista de operações: use [CntRecord](cnt-record.md) em [CntPagedList](cnt-paged-list.md);
- a explicação de um ponto do gráfico que não é movimento: use a leitura do próprio gráfico.

## Conteúdo

- O preço é o da operação, por cota ou por ação, e não o total.
- Não escreva título próprio: a voz vem de `CntVoice`.

## Acessibilidade

- **Leitor de tela:** lê uma frase só, com data, preço, variação e a proximidade da máxima. Oculta, diz "quantidade e preço ocultos".
- **Teclado e toque:** não é um controle. Quem desenha o alfinete cuida do foco.
- **Onde não cabe a etiqueta:** `spoken` devolve a mesma leitura em uma linha. Passe `masked` conforme a preferência.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `labelStrong`, `caption`, `bodyStrong`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`.
- [Espaço](../../fundamentos/_gerado/space.md): `x0_5`, entre as linhas.

## Código

- Componente: [cnt_purchase_label.dart](../../../../lib/core/widgets/cnt_purchase_label.dart)
- História: [signature_a_stories.dart](../../../../lib/widgetbook/stories/signature_a_stories.dart)

```dart
CntPurchaseLabel(
  date: trade.date,
  quantity: trade.quantity,
  price: trade.price,
  changePct: change,
  nearTop: trade.nearTop,
)
```

## Relacionados

- `CntPinChart`: a linha com os alfinetes.
- [CntDelta](cnt-delta.md): a variação.

Conferido em 2027-01-02.
