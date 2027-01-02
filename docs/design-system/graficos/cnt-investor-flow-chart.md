# CntInvestorFlowChart

Mostra quanto cada tipo de investidor comprou ou vendeu na bolsa, por dia, em milhões de reais.

![CntInvestorFlowChart no tema claro: normal, um ponto, com lacuna, plano, com negativo, 250 pontos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-investor-flow-chart-claro.png#only-light)
![CntInvestorFlowChart no tema escuro: normal, um ponto, com lacuna, plano, com negativo, 250 pontos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-investor-flow-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntinvestorflowchart%2Festados)

**Pergunta que responde:** quem está entrando e quem está saindo da bolsa?

## Anatomia

1. **Leitura:** o saldo dos estrangeiros no dia. Os demais aparecem no tooltip e na tabela.
2. **Colunas agrupadas**, a partir do zero: entrada para cima, saída para baixo. Uma cor por tipo de investidor.
3. **Linha do zero**, sempre visível.
4. **Linha do acumulado**, com `showAccumulated`: a soma corrente dos estrangeiros.
5. **Legenda** com estrangeiros, institucionais e pessoas físicas.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Doze dias, com a linha do acumulado |
| Um ponto | Um grupo de colunas |
| Com lacuna | Falta a coluna dos estrangeiros nos dias sem dado |
| Plano | Colunas iguais |
| Com negativo | Saídas abaixo do zero |
| 250 pontos | Colunas finas, com os rótulos do eixo pulados |
| Vazio | "Sem dados para este período" |
| Carregando | O esqueleto de colunas |
| Valores ocultos | Nada some: são dados públicos |

## Quando usar e quando não usar

Use para:

- o fluxo da bolsa por tipo de investidor.

Não use para:

- aportes e retiradas da pessoa: o gráfico fala do mercado, em milhões.

## Conteúdo

- Entrar não é ganho, e sair não é perda. Por isso não há verde nem rosa: a cor diz quem, e a posição diz a direção.
- Os valores são escritos como "R$ 120,00 mi".

## Acessibilidade

- **Teclado, leitor de tela e tabela:** os da moldura.
- **Cor:** em alto contraste, cada tipo de investidor ganha um padrão.
- **Movimento reduzido:** as colunas aparecem prontas.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `barMaxWidth`, `zeroLine`, `lineSecondary` e o grupo `pattern`.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `textSecondary`.
- [Cor de dado](../fundamentos/_gerado/data.md): `assetClass`, só pela ordem.

## Código

- Componente: [cnt_analytical_charts.dart](../../../lib/core/widgets/cnt_analytical_charts.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntInvestorFlowChart(
  data: days,
  showAccumulated: true,
  loading: loading,
)
```

## Relacionados

- [CntChartFrame](cnt-chart-frame.md): a moldura que ele usa.

Conferido em 2027-01-02.
