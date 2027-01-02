# CntHeatGrid

Mostra a intensidade de um valor em linhas por colunas, como os proventos de cada ativo por mês.

![CntHeatGrid no tema claro: escala geral, escala por linha, celular, um ativo, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-heat-grid-claro.png#only-light)
![CntHeatGrid no tema escuro: escala geral, escala por linha, celular, um ativo, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-heat-grid-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntheatgrid%2Festados)

**Pergunta que responde:** qual ativo paga mais, e em que meses?

## Anatomia

1. **Coluna fixa** com o nome da linha. As demais rolam quando não cabem.
2. **Célula:** mais intensa quanto maior o valor.
3. **Célula hachurada:** só há valor a receber. Um asterisco marca a que já recebeu e ainda vai receber.
4. **"—":** sem valor.
5. **Totais** por linha e por coluna, sem cor. Somam só o que já entrou. O total da linha é a última coluna, e pode pedir rolagem.
6. **Coluna atual**, sublinhada e em negrito. A grade abre com ela à vista.
7. **Legenda** em escala, com os valores das pontas.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Escala geral | Todas as células na mesma escala |
| Por linha | `perRow`: cada ativo na escala dele. A legenda diz isso |
| Celular | A primeira coluna presa e os meses rolando |
| Um ativo | Uma linha |
| Valores ocultos | Células iguais, sem intensidade e sem legenda. A cor revelaria a proporção entre os valores |
| Vazio | O aviso de gráfico sem dados |
| Carregando | O esqueleto da grade |

## Quando usar e quando não usar

Use para:

- o mapa de proventos;
- outra grade de ativo por mês, com um valor que só cresce a partir do zero.

Não use para:

- ganho e perda: use [CntReturnsTable](cnt-returns-table.md), que tem escala com sinal;
- correlação: use [CntCorrelationMatrix](cnt-correlation-matrix.md).

## Conteúdo

- `title` nomeia a grade, e `rowHeading`, a primeira coluna.
- Ao mostrar só uma página de linhas, passe `scaleMax` e `columnTotals`. Sem eles, a cor e o total seriam só os da página.

## Acessibilidade

- **Teclado:** as quatro setas vão à célula vizinha; Home e End, às pontas; Enter abre, se há `onOpen`; Esc solta.
- **Leitor de tela:** ouve a linha, a coluna, o valor e o que falta receber.
- **Tabela:** os mesmos números, sem cor.
- **Cor:** o número está na célula, e o que falta receber é hachurado.
- **Toque:** no toque, a célula tem a largura mínima de `touch`.
- **Movimento:** não tem entrada.

## Tokens

- [Cor de dado](../fundamentos/_gerado/data.md): `sequential`.
- [Cor por papel](../fundamentos/_gerado/color.md): `elevated`, `primary`, `borderStrong`.
- [Medidas](../fundamentos/_gerado/size.md): `touch`, `controlSm`.
- [Gráfico](../fundamentos/_gerado/chart.md): `stackGap`.

## Código

- Componente: [cnt_heat_grid.dart](../../../lib/core/widgets/cnt_heat_grid.dart)
- História: [chart_new_b_stories.dart](../../../lib/widgetbook/stories/chart_new_b_stories.dart)

```dart
CntHeatGrid(
  title: 'Mapa de proventos',
  columns: months,
  rows: const [
    CntHeatRow(label: 'ALFA3', values: [CntHeatValue(120), null]),
  ],
  currentColumn: 1,
  masked: masked,
)
```

## Relacionados

- [CntMonthStrip](cnt-month-strip.md): um ativo só, sem valor.

Conferido em 2027-01-02.
