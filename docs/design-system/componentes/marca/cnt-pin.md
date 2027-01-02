# CntPin

As duas marcas dos gráficos do app: o alfinete diz onde foi a compra, e o ponto de chegada (`CntEndDot`) diz onde a linha está agora.

![CntPin no tema claro: o alfinete da compra perto da máxima e o das demais, e o ponto de chegada sozinho, em verde e sobre uma linha](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-pin-claro.png#only-light)
![CntPin no tema escuro: o alfinete da compra perto da máxima e o das demais, e o ponto de chegada sozinho, em verde e sobre uma linha](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-pin-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fmarca%2Fcntpin%2Festados)

## Anatomia

1. **`CntPin`:** um círculo com um halo suave.
2. **`CntEndDot`:** um círculo menor. Com `surface`, ganha um contorno de 2 px que o separa da linha embaixo.

## Variantes

| Variante | Quando escolher |
|---|---|
| `CntPin` | Compra perto da máxima, na cor do alfinete |
| `CntPin(nearTop: false)` | As demais compras, na cor do texto |
| `CntEndDot` | Fim da série principal, chegada da projeção ou preço do momento |
| `CntEndDot` com `color` | A série tem outra cor |
| `CntEndDot` com `surface` | O ponto fica sobre uma linha |

## Estados

| Estado | O que muda |
|---|---|
| `CntPin` aparece | Cai de cima e pousa |
| `CntEndDot` com `revision` nova | Uma onda só sai do ponto. `reach` encurta a onda onde há texto ao lado |

## Quando usar e quando não usar

Use para:

- a legenda de um gráfico e o preço ao vivo.

Não use para:

- dentro do desenho de um gráfico: lá se usam `paintPin` e `paintEndDot`, com a mesma forma;
- card, menu, título ou navegação: o alfinete sempre quer dizer compra;
- marcar novidade ou item não lido.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** as duas marcas não são lidas. O texto ao lado diz o que elas marcam.
- **Cor:** a diferença entre as compras precisa também de texto, como na legenda.
- **Movimento reduzido:** o alfinete já aparece pousado, e a onda não acontece.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `pin`, `textPrimary` e `primary`. [Medidas](../../fundamentos/_gerado/size.md): `pin`, `pinHalo`, `endDot` e `iconXs`.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `glow`. [Traço](../../fundamentos/_gerado/stroke.md): `emphasis`. [Movimento](../../fundamentos/_gerado/motion.md): `base`, `enter` e `ripple`.

## Código

- Componente: [cnt_pin_marks.dart](../../../../lib/core/widgets/cnt_pin_marks.dart)
- História: [brand_stories.dart](../../../../lib/widgetbook/stories/brand_stories.dart)

```dart
const CntPin(nearTop: false)
```

## Relacionados

- [CntPinChart](cnt-pin-chart.md): as duas marcas juntas.

Conferido em 2027-01-02.
