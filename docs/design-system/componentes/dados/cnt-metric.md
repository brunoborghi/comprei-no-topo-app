# CntMetric

Um número com nome. Traz também a variação, uma legenda e, se preciso, a explicação do termo ou a origem do dado.

![CntMetric no tema claro: indicador principal, com variação e apoio, com termo explicado, que leva a uma tela, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-metric-claro.png#only-light)
![CntMetric no tema escuro: indicador principal, com variação e apoio, com termo explicado, que leva a uma tela, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-metric-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntmetric%2Festados)

## Anatomia

1. **Ícone**, só com `tone: featured`.
2. **Rótulo:** o nome. Sublinhado pontilhado quando o termo tem explicação.
3. **Sinal ao lado do rótulo:** a seta de quem leva a uma tela, ou o ponto da origem.
4. **Valor.**
5. **Variação**, opcional: um [CntDelta](cnt-delta.md).
6. **Legenda**, opcional: a base da conta ou o motivo da falta.

## Variantes

| Variante | Quando escolher |
|---|---|
| `CntMetric` | Indicador de uma faixa ou de um card |
| `CntMetric.hero` | O valor principal da tela. Um por tela, só com [CntAmount](cnt-amount.md) ou percentual |
| `CntMetric.withProvenance` | O número vem de documento ou estimativa. O indicador inteiro abre a origem |

**O nome** vem de `term`, um `CntTerm`, ou de `label`. Com `term`, o indicador abre a explicação, e em espaço estreito usa o nome curto.

**Tom** (`tone`): `standard` é o padrão; `inset` diminui o valor, para dentro de outro card; `featured` mostra o ícone. O tom não desenha fundo: quem desenha é [CntKpiCard](cnt-kpi-card.md).

`valueTone` dá cor a um valor em texto. `helpDetail` leva à explicação o número por trás de uma leitura em palavras.

## Estados

| Estado | O que aparece |
|---|---|
| Carregando (`value` nulo) | O rótulo e um esqueleto no lugar do valor |
| Sem dado | Um travessão e o motivo na legenda: "Sem cotação" |
| Indisponível, com origem | Um travessão, seja qual for o valor recebido |
| Leva a uma tela (`onTap`) | Seta ao lado do rótulo e realce ao passar o cursor. Tem precedência sobre a explicação do termo |
| Valores ocultos | O [CntAmount](cnt-amount.md) de `value` se esconde sozinho. Dinheiro em `Text`, na legenda ou no valor, não: use [CntMaskedValue](cnt-masked-value.md) |

## Quando usar e quando não usar

Use para:

- um número que responde a uma pergunta da tela.

Não use para:

- linha de detalhe com rótulo e valor: use [CntKeyValue](cnt-key-value.md);
- indicador no próprio card: use [CntKpiCard](cnt-kpi-card.md);
- dois valores principais na mesma tela: só um é `hero`.

## Conteúdo

- O tamanho do [CntAmount](cnt-amount.md) é escolhido aqui: não o diga.
- Nulo é carregando. Falta de dado é `CntAmount(null)` ou um travessão.
- O rótulo é o termo de mercado, se corresponder ao cálculo.

## Acessibilidade

- **Teclado:** com destino, termo ou origem, Tab chega ao indicador inteiro, e Enter e Espaço acionam. Sem nenhum deles, não recebe foco.
- **Leitor de tela:** o indicador que abre algo é lido de uma vez, como botão. Com termo, a dica é "Abre a explicação". Na carga, lê "Carregando" e o nome.
- **Alvo de toque:** o indicador inteiro.
- **Escala do texto:** o valor de `hero` para em 130%. Número longo encolhe em vez de ser cortado.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `label`, `hero`, `kpi`, `kpiSm`, `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`, `textTertiary` e a cor de `valueTone`.
- [Densidade](../../fundamentos/_gerado/density.md): a distância entre o rótulo e o valor.

## Código

- Componente: [cnt_card.dart](../../../../lib/core/widgets/cnt_card.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntMetric(
  term: CntTerm.valorInvestido,
  value: loading ? null : CntAmount(invested),
  caption: const Text('18 ativos'),
)
```

## Relacionados

- [CntKpiCard](cnt-kpi-card.md): o mesmo indicador, no próprio card.
- [CntStatStrip](cnt-stat-strip.md): vários indicadores numa faixa.
- [CntProvenance](cnt-provenance.md): a origem do número.
- [CntTermHelp](cnt-term-help.md): a explicação do termo.

Conferido em 2027-01-02.
