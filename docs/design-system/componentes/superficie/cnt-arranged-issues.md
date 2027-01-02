# CntArrangedIssues

A tela de Pendências com um arranjo já gravado, e também no modo Organizar. É uma peça só do catálogo.

![CntArrangedIssues no tema claro: Pendências em dois terços e um terço, em meia com o histórico antes, no celular sem o histórico e no modo Organizar](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-issues-claro.png#only-light)
![CntArrangedIssues no tema escuro: Pendências em dois terços e um terço, em meia com o histórico antes, no celular sem o histórico e no modo Organizar](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-issues-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangedissues%2Festados)

## Anatomia

| Bloco | Larguras aceitas | Lugar padrão |
|---|---|---|
| A conferir | Meia, dois terços, inteira | Área principal |
| Atualizações automáticas | Um terço, meia, inteira | Coluna lateral |
| Histórico de rentabilidade | Inteira | Área principal |

Os itens de cada bloco são uma sequência e não se movem.

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Dois terços e um terço, a 1440 px | As atualizações fora da coluna lateral |
| Meia, com o histórico antes, a 1920 px | O par abaixo do bloco inteiro |
| Inteira, sem o histórico, a 390 px | O celular, com um bloco oculto |
| Modo Organizar, a 1440 px | As alças, com as atualizações na lateral |

## Quando usar e quando não usar

Use para:

- conferir a tela ao mudar uma das três seções, inclusive a coluna lateral.

Não use para:

- montar a tela: declare o bloco em `issuesSurface`.

## Acessibilidade

- **Teclado e leitor de tela:** os da página, na ordem do arranjo. No modo, os de [CntArrangeBoard](cnt-arrange-board.md).

## Código

- Demonstração e história: [arrange_issues.dart](../../../../lib/widgetbook/stories/arrange_issues.dart)
- Blocos da tela: [issues_surfaces.dart](../../../../lib/features/portfolio/presentation/issues_surfaces.dart)

## Relacionados

- [CntArrangeBlocks](cnt-arrange-blocks.md): a coluna lateral e a linha de ocultos.
- [CntBanner](../retorno/cnt-banner.md): leva a esta tela.

Conferido em 2027-01-02.
