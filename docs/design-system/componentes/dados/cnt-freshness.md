# CntFreshness

Diz de quando é o dado: do momento, com atraso, desatualizado ou do último fechamento.

![CntFreshness no tema claro: dado do momento, com atraso, desatualizado e com o mercado fechado](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-freshness-claro.png#only-light)
![CntFreshness no tema escuro: dado do momento, com atraso, desatualizado e com o mercado fechado](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-freshness-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntfreshness%2Festados)

## Anatomia

1. **Ponto verde**, no dado do momento, ou **relógio**, nos outros.
2. **Texto.**
3. **Balão**, opcional, com `detail`: a fonte e o horário exato.

## Variantes

| Construtor | Texto | Quando escolher |
|---|---|---|
| `CntFreshness.live` | "Agora", ou outro em `label` | O preço é do momento |
| `CntFreshness.delayed` | O que se passar: "Há 15 min" | Há atraso normal, conhecido |
| `CntFreshness.stale` | "Desatualizado desde 14:02" | O dado deveria ser mais novo. Usa a cor de aviso |
| `CntFreshness.closed` | "Mercado fechado", ou outro em `label` | Fora do pregão |

## Estados

| Estado | O que muda |
|---|---|
| Chegou um preço (`revision` mudou) | O ponto faz uma onda. Só em `live` |
| Valores ocultos | Nada muda: não há valor da pessoa |

## Quando usar e quando não usar

Use para:

- cotação, índice ou qualquer dado com hora.

Não use para:

- a fonte e a qualidade de um número de documento: use [CntProvenance](cnt-provenance.md);
- o estado de um registro: use [CntBadge](cnt-badge.md);
- falha ao carregar: use `CntLoadFailure`.

## Conteúdo

- O que a pessoa precisa saber vai no texto. O balão não abre pelo teclado: ponha nele só o complemento.
- Em `stale`, passe só o horário ou a data: "14:02".

## Acessibilidade

- **Leitor de tela:** lê o texto e o balão. O ponto e o relógio não são lidos.
- **Teclado e toque:** não recebe foco. O balão abre com o cursor e com toque longo.
- **Cor:** o texto diz o estado.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `positive`, `warning`, `textSecondary`, `textTertiary`.
- [Medidas](../../fundamentos/_gerado/size.md): `iconXs`.

## Código

- Componente: [cnt_freshness.dart](../../../../lib/core/widgets/cnt_freshness.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntFreshness.delayed(
  'Há 15 min',
  detail: 'B3, 14:02',
)
```

## Relacionados

- [CntQuoteTile](cnt-quote-tile.md): a cotação que o leva.
- [CntProvenance](cnt-provenance.md): de onde vem o número.

Conferido em 2027-01-02.
