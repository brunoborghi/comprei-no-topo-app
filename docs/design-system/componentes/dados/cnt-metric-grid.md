# CntMetricGrid

Números curtos em colunas iguais, repetidos em cada linha de uma lista. A coluna sem dado continua no lugar, para a leitura descer reta.

![CntMetricGrid no tema claro: quatro números em uma linha, os mesmos em duas colunas no celular e com limite de largura por item](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-metric-grid-claro.png#only-light)
![CntMetricGrid no tema escuro: quatro números em uma linha, os mesmos em duas colunas no celular e com limite de largura por item](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-metric-grid-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntmetricgrid%2Festados)

## Anatomia

1. **Itens** de mesma largura, sem divisor.
2. **Intervalo** igual entre colunas e entre linhas.

O conteúdo de cada item é livre: em geral, um rótulo pequeno e um valor.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `minWidth` | A menor largura de um item. Padrão: 98 | Valores mais longos |
| `maxItemWidth` | O item para nessa largura e a grade fica à esquerda | Área larga |

## Estados

| Estado | O que muda |
|---|---|
| Não cabe numa linha | Usa o menor número de colunas que mantém a mesma quantidade de linhas: quatro itens viram dois e dois |
| Sem itens | Não ocupa espaço |
| Valores ocultos | Nada próprio. Dinheiro e quantidade entram em [CntAmount](cnt-amount.md) ou [CntMaskedValue](cnt-masked-value.md) |

## Quando usar e quando não usar

Use para:

- a linha de uma tabela que virou lista no celular, com os mesmos números em todas.

Não use para:

- indicadores da página: use [CntStatStrip](cnt-stat-strip.md), que tem divisores;
- um valor só: use [CntRecord](cnt-record.md).

## Conteúdo

- Mande sempre os mesmos itens, na mesma ordem. O que falta vira um travessão, e não some.

## Acessibilidade

- **Leitor de tela:** lê o que cada item contém, linha a linha. Junte rótulo e valor num só nó.
- **Teclado:** não recebe foco.
- **Escala do texto:** as larguras crescem com o texto, e a grade quebra antes de apertar.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x3` entre colunas e linhas.

## Código

- Componente: [cnt_table.dart](../../../../lib/core/widgets/cnt_table.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntMetricGrid(
  children: [
    for (final (label, value) in metrics)
      MergeSemantics(child: Column(children: [Text(label), Text(value)])),
  ],
)
```

## Relacionados

- [CntStatStrip](cnt-stat-strip.md): a faixa de indicadores da página.
- [CntRecord](cnt-record.md): nome, apoio e um valor.

Conferido em 2027-01-02.
