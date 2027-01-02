# CntReturnsTable

Mostra a rentabilidade de cada mês, em anos por meses, com o total do ano e o CDI.

![CntReturnsTable no tema claro: normal, celular, um mês sem dado e sem CDI, com estimados, estimados no celular, um mês, sem mês fechado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-returns-table-claro.png#only-light)
![CntReturnsTable no tema escuro: normal, celular, um mês sem dado e sem CDI, com estimados, estimados no celular, um mês, sem mês fechado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-returns-table-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntreturnstable%2Festados)

**Pergunta que responde:** em que meses ganhei e perdi?

## Anatomia

1. **Indicadores:** "Meses positivos" e "Pior mês", sempre na tela.
2. **Grade:** um ano por linha, um mês por coluna, com a cor do ganho ou da perda.
3. **Coluna "Ano"** e **coluna "CDI"**, sem cor.
4. **Mês em andamento:** borda tracejada. Não entra no total nem nos indicadores.
5. **Mês estimado:** um ponto no canto da célula. A leitura diz o motivo.
6. **Legenda** e **botão da tabela.**

A cor satura em −3% e +3%. Abaixo de 600 px, as células perdem o número e a perda ganha hachura. O total do ano passa para baixo dele, e o toque mostra o valor na leitura.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Os anos, com total e CDI |
| Celular | A grade sem número |
| Um mês sem dado e sem CDI | "—" na célula, e a coluna do CDI sai |
| Com estimados, também no celular | O ponto no canto, no mês e no total que o inclui |
| Um mês | Uma célula preenchida |
| Sem mês fechado | Só a frase "Ainda sem mês fechado." |
| Carregando | O esqueleto da grade |
| Valores ocultos | Nada some: são percentuais |

## Quando usar e quando não usar

Use para:

- a história mês a mês da carteira ou de uma posição.

Não use para:

- o acumulado contra índices: use [CntBenchmarkReturnChart](cnt-benchmark-return-chart.md);
- a frequência de cada resultado: use [CntDistribution](cnt-distribution.md).

## Conteúdo

- A frase da leitura diz o mesmo que os indicadores: "19 de 24 meses positivos. Pior mês: −3,1%, em março de 2026."
- Com mês estimado na conta, os indicadores avisam quantos são.

## Acessibilidade

- **Teclado:** as quatro setas vão à célula vizinha. Home e End vão às pontas da **linha**. A primeira seta começa no mês mais recente.
- **Leitor de tela:** ouve o mês por extenso, a rentabilidade, o CDI e, se for o caso, "Estimado".
- **Tabela:** os mesmos meses, sem cor.
- **Cor:** o número tem sinal. Sem número, a perda é hachurada.
- **Movimento:** não tem entrada.

## Tokens

- [Cor de dado](../fundamentos/_gerado/data.md): `gainLoss`.
- [Cor por papel](../fundamentos/_gerado/color.md): `borderStrong`, `borderFaint`, `textPrimary`, `textSecondary`, `textTertiary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `stackGap`.
- [Medidas](../fundamentos/_gerado/size.md): `touch`.

## Código

- Componente: [cnt_returns_table.dart](../../../lib/core/widgets/cnt_returns_table.dart)
- História: [lens_a_stories.dart](../../../lib/widgetbook/stories/lens_a_stories.dart)

```dart
CntReturnsTable(
  months: months,
  freshness: freshness,
  loading: loading,
)
```

## Relacionados

- [CntDistribution](cnt-distribution.md): os mesmos meses, por tamanho.

Conferido em 2027-01-02.
