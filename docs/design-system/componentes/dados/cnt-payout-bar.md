# CntPayoutBar

Quanto do lucro a empresa distribuiu e quanto reteve, no mesmo período.

![CntPayoutBar no tema claro: parte do lucro distribuída e retida, distribuição acima do lucro, prejuízo, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-payout-bar-claro.png#only-light)
![CntPayoutBar no tema escuro: parte do lucro distribuída e retida, distribuição acima do lucro, prejuízo, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-payout-bar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntpayoutbar%2Festados)

## Anatomia

1. **Percentual distribuído:** um [CntMetric](cnt-metric.md), com a origem do dado, se houver.
2. **Barra:** um [CntSplitBar](cnt-split-bar.md) com "Distribuído" e "Retido".

## Variantes

Não há variantes. A forma muda com o resultado da conta.

## Estados

| Estado | O que aparece |
|---|---|
| Até 100% | A barra em duas partes, que somam 100 |
| Acima de 100% | Barra cheia, com uma marca onde o lucro acaba, e a frase que explica: reservas de anos anteriores ou caixa |
| Prejuízo | Travessão e "Prejuízo no período", sem barra |
| Falta o lucro ou o provento | Travessão. O motivo está na origem |
| Carregando | O rótulo e um esqueleto |
| Valores ocultos | Nada muda: o dado é público |

## Quando usar e quando não usar

Use para:

- o payout de uma ação, no Raio-X.

Não use para:

- quanto a pessoa recebeu: use [CntAmount](cnt-amount.md);
- fundo imobiliário, que se lê pelo FFO Yield: use [CntValuationStrip](cnt-valuation-strip.md).

## Conteúdo

- `dividendsPerShare` e `earningsPerShare` são do mesmo período. O componente não confere isso.
- Diga o período no título da seção ou na origem.

## Acessibilidade

- **Leitor de tela:** a barra é lida como uma frase: "Distribuiu 62% do lucro e reteve 38%".
- **Teclado:** só o percentual recebe foco, e abre a origem. Com número e sem `origin`, nada recebe foco.
- **Cor:** a legenda traz nome e percentual das duas partes.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary` no distribuído, `borderStrong` no retido.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label`.
- [Espaço](../../fundamentos/_gerado/space.md): `x3` e `x2`.

## Código

- Componente: [cnt_payout_bar.dart](../../../../lib/core/widgets/cnt_payout_bar.dart). A conta está em [cnt_dividend_years.dart](../../../../lib/core/utils/cnt_dividend_years.dart).
- História: [lens_b_stories.dart](../../../../lib/widgetbook/stories/lens_b_stories.dart)

```dart
CntPayoutBar(
  dividendsPerShare: 1.86,
  earningsPerShare: 3.00,
  origin: origin,
)
```

## Relacionados

- [CntSplitBar](cnt-split-bar.md): a barra de partes.
- [CntValuationStrip](cnt-valuation-strip.md): os múltiplos do ativo.

Conferido em 2027-01-02.
