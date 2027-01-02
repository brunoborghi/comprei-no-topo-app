# Raio e traço

Para quem desenha o contorno de um componente. Ao fim, você sabe que canto e que espessura usar em cada superfície.

Os valores estão nas tabelas de [raio](_gerado/radius.md) e de [traço](_gerado/stroke.md). [Ver no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=fundamentos%2Fraio-e-tra%C3%A7o%2Fexemplo).

## Raio

Quanto maior a superfície, maior o canto.

| Papel | Onde usar |
|---|---|
| `tag` | Selo, barra de gráfico, tecla e célula de mapa |
| `control` | Botão, campo, aba, chip, item de menu e logo de ativo |
| `panel` | Card dentro de card, menu e aviso |
| `card` | Card e seção |
| `overlay` | Diálogo, folha inferior, painel lateral e barra de comandos |
| `pill` | Barra de progresso, avatar e ponto |

**Um canto dentro do outro.** O raio de dentro é o de fora menos a margem entre eles, e nunca menor que `tag`.

**Camada presa à borda.** A folha inferior arredonda só o topo (`sheets`). O painel lateral arredonda só a esquerda (`sidePanel`). A aba sublinhada arredonda só o topo (`tabs`).

### Forma do canto

Os cantos de `control` a `overlay` são superelípticos: a curva começa aos poucos, sem emenda com o lado reto. Selo, barra e pílula são circulares, porque no raio pequeno a diferença não aparece e a pílula perderia a ponta redonda.

Você não escolhe a forma. `CntShape` e `CntElevation` decidem pelo raio. Evite `BoxDecoration` com `borderRadius` nesses tamanhos: ele desenha o canto circular.

## Traço

| Papel | Onde usar |
|---|---|
| `hairline` | Borda, divisor e grade |
| `emphasis` | Borda de erro e linha secundária de gráfico |
| `focus` | Anel de foco, marca do item ativo e linha principal |
| `focusOffset` | O vão entre o controle e o anel de foco |
| `icon`, `iconActive` | Publicados, mas sem uso hoje. Ver [Ícones](icones.md#traço) |

A cor da borda diz o papel dela. Ver [Cor](cor.md#bordas).

## Foco

O foco tem um desenho só: anel de `focus` de espessura, afastado `focusOffset` do controle e com o mesmo tipo de canto. Ele aparece quando a pessoa navega por teclado, não ocupa espaço e não muda a borda do controle.

- Use `CntFocusRing` em volta do que recebe foco. Os componentes do sistema já trazem.
- Quando o controle encosta na borda de um recorte, `inset` põe o anel por dentro.
- Sobre a moldura, a cor é `focusOnChrome`.

O campo de texto segue outra regra: o contorno dele engrossa e muda de cor.

## Código

`CntRadius`, `CntShape` e `CntStroke` estão em [cnt_tokens.dart](../../../lib/core/theme/cnt_tokens.dart). O anel está em [cnt_focus_ring.dart](../../../lib/core/theme/cnt_focus_ring.dart).

```dart
Container(
  decoration: CntShape.box(
    color: c.card,
    radius: CntRadius.cards,
    side: BorderSide(color: c.borderSubtle),
  ),
)
```

Conferido em 2027-01-02.
