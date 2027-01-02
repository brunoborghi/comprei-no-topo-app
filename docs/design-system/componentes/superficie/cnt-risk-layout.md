# CntRiskLayout

Risco e metas com um arranjo já gravado, e também no modo Organizar. É uma peça só do catálogo, a 1600 px e no celular.

![CntRiskLayout no tema claro: a aba Risco em terços, meia, dois terços e inteira, e o modo Organizar com um bloco oculto, na aba Metas e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-risk-layout-claro.png#only-light)
![CntRiskLayout no tema escuro: a aba Risco em terços, meia, dois terços e inteira, e o modo Organizar com um bloco oculto, na aba Metas e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-risk-layout-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntrisklayout%2Festados)

## Anatomia

1. **Concentração:** fixa no alto.
2. **Blocos da aba Risco:**

| Bloco | Larguras aceitas |
|---|---|
| Queda máxima | Meia, dois terços, inteira |
| Indicadores de risco | Meia, dois terços, inteira |
| Caminhos | Todas |
| Maiores exposições | Todas |
| Desvio da meta | Todas |
| Exposição | Todas |
| Correlação entre classes | Todas |
| Amostras por classe e ativo | Todas |

Os indicadores de risco têm uma ordem própria, dentro do bloco: Volatilidade anual, Beta e Índice de Sharpe.

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Terço, meia, dois terços e inteira | Cada bloco na largura pedida, ou na seguinte que ele aceita |
| Inteira, com Beta antes da volatilidade | A ordem dos indicadores |
| Modo Organizar, com um bloco oculto | As alças e "Ocultos" |
| Modo Organizar na aba Metas | A aba de um bloco só, que não se oculta |
| Modo Organizar no celular | Uma coluna |

Um bloco sem espaço para a menor largura útil desce de linha.

## Quando usar e quando não usar

Use para:

- conferir um gráfico de risco em cada largura que ele aceita.

Não use para:

- montar a tela: declare o bloco em `riskSurface`;
- conferir o cálculo: aqui os dados são fictícios.

## Acessibilidade

- **Teclado e leitor de tela:** os da página, na ordem do arranjo. No modo, os de [CntArrangeBoard](cnt-arrange-board.md).

## Código

- Demonstração e história: [arrange_risk_cerrado.dart](../../../../lib/widgetbook/stories/arrange_risk_cerrado.dart)
- Blocos da tela: [risk_cerrado_surfaces.dart](../../../../lib/features/risk_cerrado/presentation/risk_cerrado_surfaces.dart). Os nomes vêm de [cnt_terms.dart](../../../../lib/core/copy/cnt_terms.dart).

## Relacionados

- [CntArrangeBlocks](cnt-arrange-blocks.md): a regra de quem desce de linha.

Conferido em 2027-01-02.
