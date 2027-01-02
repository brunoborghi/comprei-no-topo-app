# CntRiskReturnScatter

Põe cada classe num plano de risco por retorno, com a carteira e os índices.

![CntRiskReturnScatter no tema claro: por classe com uma de fora, celular, histórico curto e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-risk-return-scatter-claro.png#only-light)
![CntRiskReturnScatter no tema escuro: por classe com uma de fora, celular, histórico curto e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-risk-return-scatter-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntriskreturnscatter%2Festados)

**Pergunta que responde:** o risco que corro está sendo pago?

## Anatomia

1. **Eixo de baixo:** a volatilidade, a partir de zero.
2. **Eixo de lado:** a rentabilidade em 12 meses, com a linha do zero.
3. **Círculo:** uma classe ou um ativo. O tamanho é o peso na carteira.
4. **Ponto da carteira**, igual ao ponto de chegada das linhas.
5. **Losangos:** os índices.
6. **Linha tracejada** da origem até a carteira: o retorno por unidade de risco que ela teve.
7. **Abas "Por classe" e "Por ativo"**, se há `assets`.
8. **Nota** sobre quem ficou de fora, por ter menos de 12 meses.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Por classe, com uma de fora | Os círculos, as abas e a nota |
| Celular | O mesmo, com menos rótulos. O que não cabe aparece no foco |
| Histórico curto | A frase "Faltam N meses para medir a volatilidade.", sem desenho |
| Carregando | O esqueleto |
| Valores ocultos | Nada some: não há dinheiro no gráfico |

## Quando usar e quando não usar

Use para:

- comparar classes ou ativos da carteira pelo risco e pelo retorno.

Não use para:

- menos de dois itens medidos;
- a mudança no tempo: o gráfico é uma foto de 12 meses.

## Conteúdo

- Os eixos usam os termos de mercado: "Volatilidade" e "Rentabilidade".
- A frase compara a classe de maior peso com a carteira. Não diz se vale a pena.

## Acessibilidade

- **Teclado:** as setas percorrem do maior para o menor peso; Esc solta.
- **Leitor de tela:** ouve cada item com as duas medidas e o peso.
- **Tabela:** item, volatilidade, rentabilidade e percentual da carteira.
- **Cor:** classe, carteira e índice têm formas diferentes, e há rótulo.
- **Toque:** vale o item mais próximo do dedo. Os círculos pequenos ficam por cima.
- **Movimento:** não tem entrada.

## Tokens

- [Cor de dado](../fundamentos/_gerado/data.md): `assetClass`, `benchmark`.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `textPrimary`, `textSecondary`, `textTertiary`.
- [Medidas](../fundamentos/_gerado/size.md): `endDot`.
- [Gráfico](../fundamentos/_gerado/chart.md): `axisGap`, `lineSecondary`, `invested`.
- [Opacidade](../fundamentos/_gerado/opacity.md): `dimmed`.

## Código

- Componente: [cnt_risk_return_scatter.dart](../../../lib/core/widgets/cnt_risk_return_scatter.dart). É um dos dois gráficos fora da moldura que usam o `fl_chart`; o outro é o anel de alocação
- História: [lens_a_stories.dart](../../../lib/widgetbook/stories/lens_a_stories.dart)

```dart
CntRiskReturnScatter(
  classes: classes,
  assets: assets,
  portfolio: portfolio,
  benchmarks: references,
  loading: loading,
)
```

## Relacionados

- [CntCorrelationMatrix](cnt-correlation-matrix.md): o que se move junto.

Conferido em 2027-01-02.
