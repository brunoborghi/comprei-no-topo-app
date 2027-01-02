# CntWaterfall

Mostra de que parcelas um número é feito, somando e subtraindo até o total.

![CntWaterfall no tema claro: normal, abaixo de zero com parcela zerada, celular, um passo, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-waterfall-claro.png#only-light)
![CntWaterfall no tema escuro: normal, abaixo de zero com parcela zerada, celular, um passo, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-waterfall-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntwaterfall%2Festados)

**Pergunta que responde:** de que é feito este número?

## Anatomia

1. **Leitura:** em repouso, o último passo. Com um passo em foco, o valor dele e o acumulado até ali.
2. **Parcela que soma**, em `primary`.
3. **Parcela que subtrai**, com contorno e hachura em `textSecondary`. Não é vermelha: subtrair não é perder.
4. **Total**, em `textPrimary`. O componente o calcula.
5. **Ligações:** uma linha fina do fim de uma barra ao começo da próxima.

Em largura pequena, ou com muitos passos, as barras ficam na horizontal, uma por linha.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Parcelas que somam e subtraem, e o total |
| Abaixo de zero e parcela zerada | As barras cruzam o zero. A parcela zerada é só uma linha |
| Celular | A forma em lista |
| Um passo | Uma barra |
| Valores ocultos | Somem os valores. As barras ficam, com a proporção |
| Vazio | O aviso de gráfico sem dados |
| Carregando | O esqueleto das barras |

## Quando usar e quando não usar

Use para:

- a composição do patrimônio projetado no simulador;
- o cálculo do imposto do mês, do lucro ao valor a pagar.

Não use para:

- partes de um todo, sem subtração: use [CntAllocationBar](cnt-allocation-bar.md);
- o resultado de cada classe: use [CntContribution](cnt-contribution.md).

## Conteúdo

- Passe cada parcela com sinal. Use `CntWaterfallStep.total` para o total, sem valor.
- Nomes curtos: eles ficam sob as barras.

## Acessibilidade

- **Teclado:** as setas trocam de passo; Home e End vão às pontas; Esc solta.
- **Leitor de tela:** ouve cada passo com o valor e o acumulado.
- **Tabela:** passo, valor e acumulado.
- **Cor:** o que subtrai tem hachura e sinal.
- **Movimento reduzido:** as barras aparecem prontas. Sem isso, crescem do zero uma vez.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `textPrimary`, `textSecondary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `hatchStep`, `hatchFill`, `barGapRatio`, `mediumWidth`.

## Código

- Componente: [cnt_waterfall.dart](../../../lib/core/widgets/cnt_waterfall.dart)
- História: [chart_new_b_stories.dart](../../../lib/widgetbook/stories/chart_new_b_stories.dart)

```dart
CntWaterfall(
  title: 'Imposto do mês',
  steps: const [
    CntWaterfallStep('Lucro', 1200),
    CntWaterfallStep('Prejuízo compensado', -400),
    CntWaterfallStep.total('Base'),
  ],
  masked: masked,
)
```

## Relacionados

- [CntContribution](cnt-contribution.md): ganhos e perdas lado a lado, sem acumular.

Conferido em 2027-01-02.
