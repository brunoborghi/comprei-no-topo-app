# CntDividendLadder

Mostra o provento por ação ou por cota de cada ano, com o rendimento e o crescimento.

![CntDividendLadder no tema claro: na carteira com o ano corrente, fora da carteira com ano sem provento e ano sem dado, fundo no celular, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-dividend-ladder-claro.png#only-light)
![CntDividendLadder no tema escuro: na carteira com o ano corrente, fora da carteira com ano sem provento e ano sem dado, fundo no celular, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-dividend-ladder-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntdividendladder%2Festados)

**Pergunta que responde:** quanto este ativo paga, e está crescendo?

## Anatomia

1. **Barras**, uma por ano, com o valor por ação em cima. No máximo os cinco anos mais recentes.
2. **Ano corrente:** cheio até o que já foi pago e hachurado no que falta.
3. **Ano sem provento:** um traço na base. **Ano sem dado:** "—".
4. **Medidas ao lado:** rendimento em 12 meses, rendimento sobre o custo e crescimento ao ano.

As medidas ficam ao lado a partir de 520 px e embaixo em largura menor.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Na carteira, com o ano corrente | As três medidas e a parte hachurada |
| Fora da carteira, com ano sem provento e ano sem dado | Sem o rendimento sobre o custo. Zero e ausência são diferentes |
| Fundo, no celular | "por cota", com as medidas embaixo |
| Sem dado | A frase que diz o que falta |
| Carregando | O esqueleto |
| Valores ocultos | Nada some: o provento por ação é público, e o resto é percentual |

## Quando usar e quando não usar

Use para:

- o histórico de proventos de um ativo, no Raio-X.

Não use para:

- o que a pessoa recebeu: use [CntAnnualDividendsChart](cnt-annual-dividends-chart.md).

## Conteúdo

- `unit` é "ação" ou "cota". Os rótulos das medidas vêm de `CntTerm`.
- O ano corrente não entra no crescimento. Um ano anterior aos cinco, se houver, ajuda a calculá-lo.
- `costYieldPct` só existe com posição e preço médio conhecido.

## Acessibilidade

- **Teclado:** as setas trocam de ano; Home e End vão às pontas; Esc solta.
- **Leitor de tela:** ouve o ano, o valor pago e o que falta.
- **Tabela:** os mesmos anos.
- **Cor:** o que falta é hachurado.
- **Movimento:** não tem entrada.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `textSecondary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `barGapRatio`, `heightCompact`, `hatchStep`.

## Código

- Componente: [cnt_dividend_ladder.dart](../../../lib/core/widgets/cnt_dividend_ladder.dart)
- História: [lens_b_stories.dart](../../../lib/widgetbook/stories/lens_b_stories.dart)

```dart
CntDividendLadder(
  years: years,
  yieldPct: yieldPct,
  costYieldPct: costYield,
  unit: 'cota',
)
```

## Relacionados

- [CntMonthStrip](cnt-month-strip.md): em que meses o ativo paga.

Conferido em 2027-01-02.
