# CntMonthStrip

Mostra em que meses algo acontece: cheio quando houve, hachurado no que falta.

![CntMonthStrip no tema claro: pagos e a receber, na cor da classe dentro de linhas, sem pagamento e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-month-strip-claro.png#only-light)
![CntMonthStrip no tema escuro: pagos e a receber, na cor da classe dentro de linhas, sem pagamento e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-month-strip-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntmonthstrip%2Festados)

**Pergunta que responde:** em que meses este ativo paga?

## Anatomia

1. **Frase**, acima: "Paga em março. A receber em setembro".
2. **Doze células**, de janeiro a dezembro.
3. **Iniciais** dos meses, embaixo.
4. **Botão da tabela.**

A forma `inline` tem só as células e as iniciais. A frase vai para o tooltip.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Pagos e a receber | Células cheias e hachuradas |
| Na cor da classe, dentro de linhas | Duas ou mais linhas `inline`, com `color` |
| Sem pagamento | Todas as células vazias, com a frase que diz isso |
| Carregando | O esqueleto das células |
| Valores ocultos | Não muda nada: não há valor |

## Estados

| Estado | O que muda |
|---|---|
| Mês em foco | A frase dá lugar ao mês e à situação dele |

## Quando usar e quando não usar

Use para:

- o calendário de pagamento de um ativo.

Não use para:

- quanto entrou em cada mês: use [CntStackedDividendsChart](cnt-stacked-dividends-chart.md) ou [CntHeatGrid](cnt-heat-grid.md);
- uma contagem de meses num card da Travessia: use [CntMonthDots](cnt-month-dots.md).

## Conteúdo

- As situações são "Pago", "A receber" e "Sem pagamento".

## Acessibilidade

- **Teclado:** as setas trocam de mês. A forma `inline` não recebe foco.
- **Leitor de tela:** ouve a frase inteira.
- **Tabela:** mês e situação. Não existe na forma `inline`.
- **Cor:** o que falta é hachurado. Em alto contraste, a célula vazia ganha contorno.
- **Movimento:** não tem entrada.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `elevated`, `borderStrong`, `textPrimary`, `textSecondary`.
- [Cor de dado](../fundamentos/_gerado/data.md): `assetClass`, quando `color` a recebe.

## Código

- Componente: [cnt_month_strip.dart](../../../lib/core/widgets/cnt_month_strip.dart)
- História: [chart_new_a_stories.dart](../../../lib/widgetbook/stories/chart_new_a_stories.dart)

```dart
CntMonthStrip(
  paid: const {3, 6},
  expected: const {9, 12},
)
```

## Relacionados

- [CntHeatGrid](cnt-heat-grid.md): os meses de vários ativos, com a intensidade.

Conferido em 2027-01-02.
