# CntDistribution

Mostra quantos meses caíram em cada faixa de rentabilidade.

![CntDistribution no tema claro: normal, celular, com estimados, histórico curto e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-distribution-claro.png#only-light)
![CntDistribution no tema escuro: normal, celular, com estimados, histórico curto e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-distribution-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntdistribution%2Festados)

**Pergunta que responde:** como se distribuem meus meses?

## Anatomia

1. **Indicador "Faixa central (50%)":** entre que valores ficou a metade do meio dos meses.
2. **Nove faixas** de largura igual. A do meio tem o zero no centro.
3. **Contagem** de meses sobre cada barra.
4. **Linha da média**, tracejada.
5. **Ponto do mês mais recente**, na faixa dele.

A largura da faixa se ajusta ao maior mês, em passos de meio ponto percentual.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | As nove faixas, a média e o ponto |
| Celular | O mesmo, mais estreito |
| Com estimados | O aviso de quantos meses são estimados |
| Histórico curto | "Faltam N meses para mostrar a distribuição.", sem desenho. São precisos 12 meses fechados |
| Carregando | O esqueleto das barras |
| Valores ocultos | Nada some: são percentuais |

## Quando usar e quando não usar

Use para:

- saber o que é um mês comum, na posição ou na carteira.

Não use para:

- achar um mês: use [CntReturnsTable](cnt-returns-table.md);
- prever o próximo mês. O gráfico só conta o que houve.

## Conteúdo

- A frase: "Metade dos meses ficou entre −0,8% e +1,9%."

## Acessibilidade

- **Teclado:** as setas trocam de faixa; Home e End vão às pontas; Esc solta.
- **Leitor de tela:** ouve os limites da faixa e os meses que caíram nela.
- **Tabela:** faixa, quantidade e quais meses.
- **Cor:** a posição em relação ao zero diz o mesmo que a cor.
- **Movimento:** não tem entrada.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `positive`, `negative`, `textTertiary` na faixa do meio, `primary` no ponto.
- [Medidas](../fundamentos/_gerado/size.md): `endDot`.
- [Gráfico](../fundamentos/_gerado/chart.md): `stackGap`, `heightMedium`.

## Código

- Componente: [cnt_distribution.dart](../../../lib/core/widgets/cnt_distribution.dart)
- História: [lens_a_stories.dart](../../../lib/widgetbook/stories/lens_a_stories.dart)

```dart
CntDistribution(
  months: months,
  title: 'Distribuição dos meses',
  loading: loading,
)
```

## Relacionados

- [CntReturnsTable](cnt-returns-table.md): os mesmos meses, em ordem.

Conferido em 2027-01-02.
