# Achados da onda 8 (Mercado)

O que apareceu durante a onda e fica fora dos arquivos dela, ou sem referência que decida.

## Depende de outra onda ou do PR de fundamentos

1. **Conferência das larguras sem card.** `testCume` mede a margem direita só por `CntCardSurface`, `CntDataGrid` e `CntMetricGrid`. O Mercado não usa nenhum: velas e carteira ficam no fundo da página. O teste da onda usa os mesmos 32 casos e o mesmo `cumeProblems`, tira só a mensagem "nenhum card, grade ou tabela na tela" e mede a margem no bloco que a alcança. Vale o auxiliar aceitar o bloco da tela como parâmetro. Arquivo: `test/support/cume_widths.dart`.
2. **ME-09, preço da lista da carteira.** `CntQuoteTile.row` ainda põe o preço num `FittedBox` preso a 2/5 da linha. A coluna passou de 266 para 320 a 392, mas em 1440 um preço longo (R$ 523.480,00) ainda sai menor que os vizinhos. O cenário "Preço na lista da carteira" só fecha com o ajuste em `lib/core/widgets/cnt_quote_tile.dart`.
3. **ME-11, alturas nomeadas.** 460 (computador) e 380 (celular) continuam escritos na tela. O lugar deles é `CntChartTheme`, em `lib/core/theme`.
4. **ME-17, números.** Datas passaram para `CntFormat`. Faltam em `CntFormat` o volume compacto ("18,4 mi") e o formato de índice, que seguem com `NumberFormat` na tela e em `brazil_reference.dart`.
5. **Verificador das velas.** `tool/charts/tv_chart_check.cjs` não cobre roda, Ctrl + roda, Esc nem a mudança de largura. Foram conferidos nesta onda com uma cópia dele fora do repositório. Vale somar os quatro casos, porque o CI roda esse arquivo.
6. **Raio-X (onda 4).** A roda já vale para ele por padrão. `lib/app/position_chart.dart` pode passar `name` e `onEscape` à ponte. Sem `name`, o resumo das velas sai sem o nome do ativo.
7. **Documentos (onda 16).** `graficos.md`, `acessibilidade.md`, `pendencias.md` ("Roda do mouse", preço da lista) e `openspec/flutter-overrides.md` descrevem o comportamento anterior.

## Em aberto

1. **ME-20, ponteiro com leitor de tela na Web.** Não corrigido nem investigado.
2. **Altura mínima com indicadores.** Com RSI ou MACD, o mínimo era 540. M-05 dá 460 sem distinguir, e a onda aplicou 460. Em janela baixa os painéis ficam mais apertados.
3. **Mais consultas em "Brasil no exterior".** As colunas passam de no máximo quatro para quantas couberem, e cada telha visível consulta a própria referência.
4. **Dica da telha em "Brasil no exterior".** Ainda mostra o símbolo da fonte ("^BR20").
5. **Tela cheia e o navegador.** A tela cheia cobre a janela do app, com a moldura. Não aciona a tela cheia do navegador, que M-07 não pede.
