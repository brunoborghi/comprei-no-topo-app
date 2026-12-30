# Achados da onda 4: Raio-X

## Aberto na tarefa 4.5

O travessão, os termos com ajuda e a moeda da ação dos EUA estão prontos. Faltam duas partes, que moram em `lib/core`:

- **Casas de "Dívida líquida".** Os quadros usam `CntFormat.moneyParts`, na regra compacta: uma casa em mil e em bilhão, duas em milhão. Uma dívida em milhões ao lado de uma receita em bilhões ainda sai com casas diferentes. A correção é em `CntSmallMultiples` ou em `CntFormat`.
- **"N/D" na tabela da escada de dividendos.** `lib/core/widgets/cnt_dividend_ladder.dart:193` escreve "N/D" quando o ano não é conhecido. O Raio-X usa a escada. O mesmo texto continua em `cnt_chart_frame.dart`, `cnt_drift_chart.dart`, `cnt_market_data.dart` e `cnt_treemap.dart`.

## Decidido com o que já existia

- **D8.** O detalhe da posição usa `CntFlowGrid` com a largura mínima de 320, a de `CntPageScaffold.asideMin`. Nenhuma medida nova entrou.
- **AT-18 e AT-22** entraram junto de 4.1 e 4.3: o aviso de falha subiu para baixo do cabeçalho, e a lista de proventos segue a regra das movimentações.
- **AT-29.** O risco do ativo usa `CntTerm.quedaMaximaMensal`, porque a conta é mensal.
- **Uma nova tentativa por falha do perfil.** Os blocos que dependem dele dizem que falharam. O botão fica no preço ou no aviso do cabeçalho.
- **Teste que também mudou.** `security_raiox_bff_profiles_test.dart`, caso "BBAS3 sem perfil", esperava "Análise indisponível" depois de uma falha de rede. O requisito "Estados distintos no Raio-X" pede falha em cada bloco de fundamentos. O caso de dado ausente passou para `cume_raio_x_test.dart`.

## Lacunas do Raio-X fora das tarefas 4.x

- **AT-17:** o cabeçalho continua dentro do card.
- **AT-25:** as velas continuam com 320 de altura, sem `CntChartTheme.heightFor`.
- **AT-26:** as abas rolam com o conteúdo, e "Registrar" fica no topo.
- **AT-27:** a troca de visão usa `AnimatedSwitcher`, e não `CntLensFade`.
- **AT-28:** a contagem segue no título e na aba. `portfolio_assets_dividends_depth_test.dart` fixa o título.
- **AT-33:** a ressalva do preço-teto não entrou. O texto da prancha não está no repositório.

## Para outras áreas

- **M-06 (onda 8).** A roda do mouse sobre as velas do Raio-X segue a ponte do gráfico, que não foi tocada. O Raio-X não precisa de nada além do padrão dela.
- **Velas inexistentes.** Quando a API responde 404, o app recebe a mesma falha de rede. O Raio-X mostra falha com nova tentativa. "Sem velas" aparece só quando a resposta vem sem preços.
- **Moeda em `pricingLabel`.** `PortfolioAssetEntity.pricingLabel` termina sempre em "BRL". O Raio-X corrige a moeda no cabeçalho. Outras telas que usem o texto precisam do mesmo cuidado.
- **Catálogo.** Na história, "Registrar" abre o registro, que busca dependências que o catálogo não tem. O cartão da IA é um lugar reservado: o de verdade é da onda 15.
