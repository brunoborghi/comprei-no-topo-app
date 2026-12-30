# Achados, Onda 9 (Panorama de mercado)

## Para um PR de fundamentos

- **Formato e nomes de `CntInvestorFlowChart` (ME-31).** O gráfico diz "Estrangeiros", "Institucionais" e "Pessoas físicas", com duas casas. Os totais dizem "Estrangeiro", "Institucional" e "Pessoa física", com uma. O mesmo dado pede um nome e um formato só (`padroes.md` 4.1). O arquivo é de `lib/core`.
- **Cor das séries do fluxo.** A ordem das cores está em `_ordered`, privada de `cnt_analytical_charts.dart`. Os totais repetem essa conta em `_FlowMark` (`treasury_flow_tab.dart`), e `cume_panorama_test.dart` falha se as duas divergirem. Convém o gráfico expor as cores.
- **`CntSectionCard.subtitle` não tem limite de leitura.** Com texto a 150% em 1920 e a 200% em 2560, a linha de fonte passa de 680. O Panorama a escreve no conteúdo, com `MarketSourceLine`. Se o limite entrar no componente, a peça sai.
- **"N/D" em `CntChartFrame`.** Uma semana sem dado no Focus ainda lê "N/D" no gráfico (V-09, já anotado na onda 1).
- **Bloco de apoio antes do principal.** `aside` de `CntPageScaffold` vem sempre depois de `body` quando empilha. Taxas, totais do fluxo e tabela do Focus precisam vir antes. `PanoramaSplit` usa a mesma regra (1200 px e texto até 130%) na divisão 8 + 4. Se outra área precisar, vira componente.

## O que ficou aberto

- **Títulos dos gráficos do Focus (ME-28).** Continuam em `heading()`. Dois `CntSectionCard` lado a lado empilham a ação em larguras diferentes e desalinham os dois gráficos. A forma de hoje os mantém na mesma altura.
- **Hora do dado antigo no calendário.** O estado não guarda quando a agenda foi lida. O aviso usa a frase sem hora. As outras cinco seções dizem o dia e a hora, e Notícias depende de a fonte informar a coleta.
- **Resumo do dia (ME-34, ME-37 e D8).** `ai_market_briefing_card.dart` é da onda 15. O Panorama só o põe ao lado das manchetes. No catálogo, a história mostra o resumo já gerado, sem o botão que chama a IA.
- **Chave "Datas-Com" no filtro (ME-26).** A lista e os detalhes dizem "Data-com". O painel de filtros é de `lib/shared/portfolio/portfolio_filters.dart` e ainda mostra a chave.

## Como ficou a divisão (D6)

| Seção | Em área larga |
|---|---|
| Notícias | Manchetes em 8, Resumo do dia em 4, a partir de 1200. Os ativos citados vão para o lado da manchete quando ela já tem 680 |
| Boletim Focus | Tabela em 4 e gráficos em 8, só quando a tabela continua em colunas. Com quatro anos, isso acontece em 2560. Em 1920, a tabela fica na largura toda e os gráficos lado a lado |
| Indicadores | Taxas em 4 e curva em 8, a partir de 1200 |
| Fluxo B3 | Totais em 4, um embaixo do outro, e gráfico em 8, a partir de 1200 |
| Tesouro e Calendário | Uma coluna |

A tabela do Tesouro passou a ter páginas, com `CntPagedList` (ME-32).

## Testes compartilhados que mudaram

- `test/core/copy/displayed_copy_test.dart`: saiu a exceção de `dados_de_mercado_widgets.dart`. Com a V-08, o arquivo não exibe mais nome técnico, e o teste recusa exceção sem uso.
- `test/features/layout/news_selic_raiox_drawer_test.dart`: o caso do Panorama agora espera manchetes e resumo lado a lado em 1200, e empilhados em 1100.
