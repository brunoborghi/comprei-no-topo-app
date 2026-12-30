# Achados da onda 13, Travessia

29/12/2026.

## Aberto

- **13.5, curvas da escada (DS-43):** `Curves.easeOut` e `Curves.easeInOut` estão em `lib/core/widgets/charts/cnt_income_stairs.dart` (`:228` e `:710`). O arquivo é de `lib/core`, onde a onda de área não escreve (`design.md` 4.2). A troca por `CntMotion` cabe num PR de fundamentos.
- **TM-05, cabeçalho do fechamento em página cheia:** falta no sistema um cabeçalho de camada para página, que também serve a TM-24 (onda 15). Nesta onda só o rótulo de fechar ficou igual nas duas formas: "Fechar roteiro".
- **Data longe do marco na lista:** em 2560 a data fica a mais de 1.500 px do título. A linha é de `lib/core/widgets/cnt_journey_timeline.dart`.
- **Hora do dado antigo:** `PortfolioReadFailure.staleSince` não foi usado. O estado da Travessia não tem a hora da leitura da carteira, só `lastQuotesUpdatedAt`, que é a das cotações e não a dos marcos.

## Conferido e mantido

- **TM-11:** `CntMonthStrip` é um calendário de janeiro a dezembro, e a faixa de Hábitos é uma contagem até 12. `CntSplitBar` pede de duas a quatro partes com legenda, e a barra da Retrospectiva mostra uma. Nenhum dos dois serve. Os desenhos locais ficam.
- **Gráfico da Linha, palco e painel de 960:** ficam como estão (M-09 e D-02).

## Para o responsável conferir

- **Topos em 1200 com a barra aberta:** passa de três colunas de 289 px para duas de 442. A regra antiga forçava três e descia do mínimo de 300.
- **Topos com poucas peças:** a grade passa de quatro colunas só quando uma das coleções tem mais de quatro peças. Assim uma ou duas peças não se esticam em 2244 px.
- **Rótulos do alto da página:** com `CntMetric` (TM-06) o rótulo vem acima do número e virou substantivo: "Tempo de travessia", "Marcos", "Topos superados" e "Constância".
- **Trocar de aba com a página rolada** leva ao começo da aba nova. Com o alto à vista, nada rola.
- **Hábitos em área larga:** as três sequências viram coluna lateral, de 320 a 392, quando os anéis e a constância cabem lado a lado no resto.
- **Bola de neve:** cada card para em 392, o limite por item de G-02.
