# CntSmallMultiples

Mostra seis medidas de uma empresa em até dez anos, cada uma no seu quadro.

![CntSmallMultiples no tema claro: dez anos, com lacuna e medidas indisponíveis, seis quadros numa linha em área larga, celular, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-small-multiples-claro.png#only-light)
![CntSmallMultiples no tema escuro: dez anos, com lacuna e medidas indisponíveis, seis quadros numa linha em área larga, celular, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-small-multiples-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntsmallmultiples%2Festados)

**Pergunta que responde:** como o negócio andou nos últimos anos?

## Anatomia

1. **Seis quadros**, com a mesma escala de tempo e cada um com a sua escala de valor.
2. **Cabeçalho de cada quadro:** o nome, o último valor e o crescimento ao ano, em até cinco anos. Na margem, a mudança em pontos percentuais.
3. **Desenho:** dinheiro em barras, taxa em linha. O último ano em `primary`.
4. **Cursor único:** um ano em foco vale para os seis quadros.
5. **Rodapé** com a data do dado e **botão da tabela.**

Os quadros ficam em seis, três, duas ou uma coluna, conforme a largura.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Dez anos | Os seis quadros completos |
| Com lacuna e medidas indisponíveis | O ano sem dado fica vazio. O quadro sem série diz "Indisponível" |
| Seis quadros numa linha, em área larga | A forma mais larga |
| Celular | Uma ou duas colunas |
| Sem dado | "Demonstrativos indisponíveis para este ativo." |
| Carregando | O esqueleto dos quadros |
| Valores ocultos | Nada some: são dados públicos |

## Quando usar e quando não usar

Use para:

- os demonstrativos de uma empresa, no Raio-X.

Não use para:

- comparar empresas: use [CntFundamentalsBarChart](cnt-fundamentals-bar-chart.md);
- comparar a altura de um quadro com a de outro. As escalas são diferentes.

## Conteúdo

- Sem extremos positivos, não há crescimento composto: aparece "—".
- Dívida líquida negativa é caixa. Por isso não usa a cor de perda.

## Acessibilidade

- **Teclado:** os seis quadros são uma parada só. As setas trocam de ano.
- **Leitor de tela:** ouve o resumo de receita e lucro, e as medidas do ano em foco.
- **Tabela:** um ano por linha e as seis medidas nas colunas.
- **Cor:** o negativo fica abaixo do zero.
- **Movimento:** não tem entrada.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `borderStrong`, `negative`, `textSecondary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `barGapRatio`, `barMaxWidth`, `lineSecondary`, `cursorDot`, `readBand`, `zeroLine`.

## Código

- Componente: [cnt_small_multiples.dart](../../../lib/core/widgets/cnt_small_multiples.dart)
- História: [lens_b_stories.dart](../../../lib/widgetbook/stories/lens_b_stories.dart)

```dart
CntSmallMultiples(
  years: years,
  currency: CntCurrency.brl,
  freshness: freshness,
  loading: loading,
)
```

## Relacionados

- [CntChartFrame](cnt-chart-frame.md): um demonstrativo só, em tamanho grande.

Conferido em 2027-01-02.
