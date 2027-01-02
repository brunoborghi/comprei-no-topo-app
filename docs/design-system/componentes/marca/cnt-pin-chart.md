# CntPinChart

A história do nome, contada uma vez: o preço sobe, a compra é marcada no topo, o preço cai e depois passa do topo antigo.

![CntPinChart no tema claro: a ilustração completa na altura das boas-vindas e numa altura menor, com outro texto no alfinete](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-pin-chart-claro.png#only-light)
![CntPinChart no tema escuro: a ilustração completa na altura das boas-vindas e numa altura menor, com outro texto no alfinete](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-pin-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fmarca%2Fcntpinchart%2Festados)

## Anatomia

1. **Linha** do preço, com a área suave.
2. **Alfinete** e a etiqueta "Você comprou aqui".
3. **Nível do topo**, tracejado, com o nome "TOPO".
4. **Vale** hachurado, até a linha voltar a passar pelo nível.
5. **Ponto de chegada.**

Não tem eixo, código nem número. Não representa a posição de ninguém. Fica sempre sobre grafite, nos dois temas: o fundo é de quem usa.

## Variantes

| Parâmetro | Quando usar |
|---|---|
| `pinLabel` | O texto do alfinete precisa ser outro |
| `interactive` falso | Nada deve responder ao cursor |
| `reveal` | Quem usa controla o tempo da história |
| `endInset` | O ponto de chegada precisa de mais espaço à direita |

## Estados

| Estado | O que muda |
|---|---|
| Ao aparecer | A linha se desenha uma vez, sem repetir |
| Cursor ou dedo sobre a linha | Uma marca segue a linha e diz o momento: Euforia, Topo, Arrependimento, Paciência ou Novo topo |

## Quando usar e quando não usar

Use para:

- as boas-vindas.

Não use para:

- a entrada do site: use [CntTrekScene](cnt-trek-scene.md);
- um vazio ou uma falha: use [CntPinArt](cnt-pin-art.md);
- mostrar dados de verdade: use um gráfico da carteira;
- sobre um fundo claro.

## Acessibilidade

- **Teclado:** não recebe foco. O que o cursor mostra é só reforço.
- **Leitor de tela:** lida como imagem, com uma frase que conta a história inteira.
- **Movimento reduzido:** aparece pronta.
- **Contraste:** em alto contraste, a linha e a borda da etiqueta usam a cor do texto.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary` e `pin` do tema escuro, `chromeText`, `chromeMuted`, `chromeElevated` e `chromeBorder`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `caption` e `overline`. [Opacidade](../../fundamentos/_gerado/opacity.md): `areaTop` e `hatch`.
- [Movimento](../../fundamentos/_gerado/motion.md): `story`. [Traço](../../fundamentos/_gerado/stroke.md): `hairline`. [Raio](../../fundamentos/_gerado/radius.md): `tag`.

## Código

- Componente: [cnt_pin_chart.dart](../../../../lib/core/widgets/cnt_pin_chart.dart). A série e os momentos estão em [cnt_pin_story.dart](../../../../lib/core/widgets/cnt_pin_story.dart).
- História: [brand_stories.dart](../../../../lib/widgetbook/stories/brand_stories.dart)

```dart
ColoredBox(
  color: context.cnt.graphite.chrome,
  child: const SizedBox(height: 280, child: CntPinChart()),
)
```

## Relacionados

- [CntPinArt](cnt-pin-art.md): um trecho dela, parado.
- [CntPin](cnt-pin.md): as marcas que ela usa.

Conferido em 2027-01-02.
