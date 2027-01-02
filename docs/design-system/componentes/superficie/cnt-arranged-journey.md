# CntArrangedJourney

A Travessia com um arranjo já gravado, aba por aba, e também no modo Organizar. É uma peça só do catálogo.

![CntArrangedJourney no tema claro: a Travessia com os blocos de Renda e Hábitos em várias larguras, a Linha sem o gráfico e o modo Organizar no computador e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-journey-claro.png#only-light)
![CntArrangedJourney no tema escuro: a Travessia com os blocos de Renda e Hábitos em várias larguras, a Linha sem o gráfico e o modo Organizar no computador e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-journey-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangedjourney%2Festados)

## Anatomia

| Aba | Bloco | Larguras aceitas |
|---|---|---|
| Linha | Patrimônio e marcos | Inteira |
| Topos | Nenhum. As coleções são fixas | |
| Renda | Degraus da renda | Meia, dois terços, inteira |
| Renda | Bola de neve | Um terço, meia, inteira |
| Hábitos | Constância | Meia, dois terços, inteira |
| Hábitos | Fechamento mensal | Todas |
| Hábitos | Sequências | Um terço, meia, inteira. Começa na coluna lateral |
| Retrospectiva | O ano em destaques | Inteira |

Ficam fixos o alto da página, os avisos, a abertura da aba, o seletor do ano e as listas. A ordem das abas também é da pessoa.

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Renda: dois terços e um terço, meia e inteira | De 390 a 2560 px, na ordem direta e na inversa |
| Hábitos: com e sem a coluna lateral | As três seções em cada largura |
| Linha sem o gráfico | A aba com o único bloco oculto, e Retrospectiva em primeiro |
| Modo Organizar em Hábitos e em Retrospectiva | As alças a 1440 e a 390 px |

## Quando usar e quando não usar

Use para:

- conferir a Travessia ao mudar um bloco, sobre o fundo violeta.

Não use para:

- montar a tela: declare o bloco em `journeySurface`.

## Acessibilidade

- **Teclado e leitor de tela:** os da página, na ordem do arranjo. No modo, os de [CntArrangeBoard](cnt-arrange-board.md).

## Código

- Demonstração e história: [arrange_journey.dart](../../../../lib/widgetbook/stories/arrange_journey.dart)
- Blocos da tela: [journey_surfaces.dart](../../../../lib/features/journey/presentation/journey_surfaces.dart)

## Relacionados

- [CntStage](cnt-stage.md): a abertura de cada aba, que não se move.
- [CntStoryStage](cnt-story-stage.md): o bloco da Retrospectiva.

Conferido em 2027-01-02.
