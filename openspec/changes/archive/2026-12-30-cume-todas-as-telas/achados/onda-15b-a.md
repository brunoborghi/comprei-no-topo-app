# Achados da onda 15b, frente A (núcleo)

## Imagens de referência

As imagens novas e alteradas vêm do CI Linux. A lista está em "Imagens que mudam", no fim. Nenhuma foi gravada no Windows.

## Escolhas a conferir

- **Correlação sem a leitura ligada (15b.3).** A frase do par em foco aparece num quadro flutuante ao lado da célula, no ponteiro, no toque e no teclado. Em cima do desenho, sem altura reservada, ela empurraria a grade para baixo e a célula fugiria do ponteiro. Com "Mostrar leitura dos gráficos" ligada, nada muda: a frase fica em cima, também em repouso.
- **Rodapé das metas (15b.4).** D4 pede a soma presa "enquanto há edição". Com edição, a soma, "Normalizar para 100%", a ajuda, "Cancelar edição" e "Salvar metas" vão para o rodapé. Sem edição, a soma continua no fim do card.
- **Rodapé alto (15b.4).** O rodapé de `CntPageScaffold` toma no máximo 40% da altura do conteúdo e rola por dentro quando passa disso (texto a 200%, teclado aberto).
- **Casas do Raio-X (15b.2).** Os seis quadros usam uma casa em mil, milhão e bilhão ("R$ 630,0 mi"). A regra geral de `CntFormat.moneyParts` não mudou: as outras telas continuam com duas casas em milhão.
- **Curvas da escada (15b.5).** `Curves.easeOut` virou `CntMotion.enter`, e `Curves.easeInOut`, `CntMotion.standard`. São as curvas mais próximas do sistema, e não idênticas.
- **Projeção com valores ocultos (15b.17).** Além do ano e da meta, sai também a frase do leitor de tela. "Você já chegou lá" e "A meta fica depois do período projetado" também diziam o prazo.
- **Travessão no leitor de tela (15b.1).** Onde o componente falava "N/D", o leitor agora diz "sem dado", o texto que os outros componentes já usavam. A tabela de dados dos gráficos em célula continua lendo o texto da célula, como em `CntSmallMultiples`.

## Para outras frentes

- **Frente C.** `_MaskedProjection`, em `fire_simulator_page_projection.dart`, pode sair: `CntFireProjectionChart(isMasked: true)` desenha o mesmo. `cume_independencia_test.dart` confere hoje que o componente não aparece com valores ocultos, e precisa mudar junto.
- **Frente C.** `ExploreValue`, em `explore_asset_list.dart`, existia porque `CntMarketValue` escrevia "N/D". Agora pode sair.

## Para a onda 16

- `docs/design-system/graficos.md` 4.4 e `componentes.md` (`CntSearchField` e `CntPageScaffold`) ainda não descrevem a frase flutuante, a busca sem borda e o rodapé preso.
- As ações das notas (RI-18) continuam no cabeçalho, para 16.6.

## Imagens que mudam

Dez histórias, cada uma em claro e escuro (20 imagens). A lista saiu da comparação das histórias desenhadas na mesma máquina, antes e depois, fora do repositório.

- `camadas/cnt_command_bar`: campo liso.
- `entrada/cnt_search_field`: dois exemplos novos, sem borda.
- `superficie/cnt_page_scaffold`: dois exemplos novos, com rodapé preso.
- `graficos/cnt_correlation_matrix`: sem a frase em repouso, e um exemplo novo com a leitura ligada.
- `graficos/cnt_fire_projection_chart`: valores ocultos sem ano e sem meta.
- `dados/cnt_market_value`, `graficos/cnt_dividend_ladder`, `graficos/cnt_fundamentals_bar_chart`, `graficos/cnt_heat_grid` e `graficos/cnt_treemap`: travessão.
