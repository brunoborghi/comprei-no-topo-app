# CntValuationStrip

Quanto custa a empresa ou o fundo: os múltiplos numa faixa. Não há cor de bom ou ruim.

![CntValuationStrip no tema claro: múltiplos de empresa, de empresa com prejuízo e de fundo imobiliário, no celular e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-valuation-strip-claro.png#only-light)
![CntValuationStrip no tema escuro: múltiplos de empresa, de empresa com prejuízo e de fundo imobiliário, no celular e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-valuation-strip-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntvaluationstrip%2Festados)

## Anatomia

1. **Faixa:** um [CntStatStrip](cnt-stat-strip.md), com um [CntMetric](cnt-metric.md) por indicador. Cada um explica o termo ou abre a origem.
2. **De quando é**, opcional: um [CntFreshness](cnt-freshness.md).

## Variantes

| Construtor | Indicadores |
|---|---|
| `CntValuationStrip` | P/L, P/VP, EV/EBITDA, DY e valor de mercado |
| `CntValuationStrip.fund` | P/VP, vacância física, vacância financeira, FFO Yield e DY |

A vacância financeira só aparece quando vem. `without` tira o que a fonte nunca traz, mas só vale para EV/EBITDA, vacância física e FFO Yield.

**A origem** vem de `origin`, para todos, ou de `origins`, por indicador. `captions` põe uma nota sob um número, como a data de referência.

## Estados

| Estado | O que aparece |
|---|---|
| Carregando | Os rótulos e um esqueleto em cada valor |
| Prejuízo (`loss` ou P/L negativo) | Travessão e "Prejuízo nos últimos 12 meses" |
| Outro múltiplo negativo | Travessão e o motivo, como "Patrimônio líquido negativo" |
| Sem dado, ou múltiplo zero | Travessão. Sem origem, a legenda diz "Sem dado na fonte"; com origem, o motivo fica nela |
| Valores ocultos | Nada muda: os dados são públicos |

## Quando usar e quando não usar

Use para:

- a leitura de preço de uma ação ou de um fundo, no Raio-X.

Não use para:

- indicadores da carteira: use [CntStatStrip](cnt-stat-strip.md);
- comparar vários ativos: use uma tabela.

## Conteúdo

- Percentuais vêm em porcento.
- O P/VP tem duas casas: com uma, 0,96 viraria 1,0.
- Não escreva "barato" nem "caro" junto da faixa.

## Acessibilidade

- **Teclado:** cada indicador é uma parada e abre a explicação ou a origem.
- **Leitor de tela:** lê o nome, o valor e a legenda. Sem número, lê "sem dado".
- **Alvo de toque:** o indicador inteiro.
- **Escala do texto:** a faixa quebra em mais linhas.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x3`, entre a faixa e a data. O resto vem de [CntMetric](cnt-metric.md) e [CntStatStrip](cnt-stat-strip.md).

## Código

- Componente: [cnt_valuation_strip.dart](../../../../lib/core/widgets/cnt_valuation_strip.dart)
- História: [lens_b_stories.dart](../../../../lib/widgetbook/stories/lens_b_stories.dart)

```dart
CntValuationStrip(
  priceEarnings: 8.4,
  priceBook: 1.32,
  evEbitda: 5.1,
  dividendYieldPct: 6.8,
  marketCap: marketCap,
)
```

## Relacionados

- [CntPayoutBar](cnt-payout-bar.md): quanto do lucro virou provento.
- [CntProvenance](cnt-provenance.md): a origem de cada número.

Conferido em 2027-01-02.
