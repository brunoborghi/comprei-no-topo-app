# CntPinArt

Um recorte da história da marca, para uma tela vazia, uma falha ou um destaque. Não se move e não é lido.

![CntPinArt no tema claro: as quatro cenas, início, queda, paciência e novo topo, cada uma em três tamanhos](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-pin-art-claro.png#only-light)
![CntPinArt no tema escuro: as quatro cenas, início, queda, paciência e novo topo, cada uma em três tamanhos](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-pin-art-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fmarca%2Fcntpinart%2Festados)

## Anatomia

1. **Linha** com a área suave abaixo dela.
2. **Topo antigo**, tracejado, quando a cena já passou por ele.
3. **Alfinete**, só na queda.
4. **Ponto de chegada**, nas outras três. Na queda, o fim da linha fica tracejado.

## Variantes

| Cena (`CntPinScene`) | O que mostra | Quando escolher |
|---|---|---|
| `inicio` | A linha começa a subir | Ainda não há dados |
| `queda` | O topo, a queda e o fim em aberto | Algo falhou |
| `paciencia` | O vale, com o topo acima | Nada encontrado, ou dado que não existe |
| `novoTopo` | A linha passa do topo | Algo foi concluído |

| Tamanho (`CntPinArtSize`) | Medida | Onde |
|---|---|---|
| `inline` | 96 por 48 | Seção e [CntMoment](../retorno/cnt-moment.md) |
| `section` | 160 por 80 | Vazio de página. É o padrão |
| `page` | 240 por 120 | Uma abertura com espaço. Nenhuma tela usa hoje |

## Estados

`ripple` é a onda do ponto de chegada. Só [CntMoment](../retorno/cnt-moment.md) a usa.

## Quando usar e quando não usar

Use para:

- [CntEmptyState](../retorno/cnt-empty-state.md) e [CntLoadFailure](../retorno/cnt-load-failure.md), que já escolhem a cena.

Não use para:

- enfeitar um card com dados, ou ficar atrás de um número;
- duas artes na mesma região;
- representar a carteira de alguém: ela não tem eixo, código nem número.

## Acessibilidade

- **Teclado e leitor de tela:** fora da ordem do Tab e da leitura. O texto ao lado diz tudo.
- **Contraste:** em alto contraste, a linha usa a cor do texto.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `pin`, `topLevel` e `textPrimary`.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `areaTop` e `hatch`. [Traço](../../fundamentos/_gerado/stroke.md): `hairline`. [Medidas](../../fundamentos/_gerado/size.md): `pin` e `endDot`.

## Código

- Componente: [cnt_pin_art.dart](../../../../lib/core/widgets/cnt_pin_art.dart). A série é a de [cnt_pin_story.dart](../../../../lib/core/widgets/cnt_pin_story.dart).
- História: [brand_stories.dart](../../../../lib/widgetbook/stories/brand_stories.dart)

```dart
const CntPinArt(CntPinScene.paciencia)
```

## Relacionados

- [CntPinChart](cnt-pin-chart.md): a história inteira, com movimento.
- [CntEmptyState](../retorno/cnt-empty-state.md): onde ela mais aparece.

Conferido em 2027-01-02.
