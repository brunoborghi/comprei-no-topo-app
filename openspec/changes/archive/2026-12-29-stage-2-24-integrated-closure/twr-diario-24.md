# TWR diário com RDB e controle Modified Dietz

Ensaio local de 24/12/2026. Complementa [o diagnóstico inicial](cotizacao-24.md) e preserva a [série publicada sem RDB](producao-api-24.md). A nova autorização inclui RDBs apenas no cenário paralelo. Nenhum dado individual deve entrar em artefato compartilhado ou em controle de versão.

## Referência inicial

- Comparação da exportação de 20/12/2026 com a importação por chave, data, produto, operação e valor, preservando multiplicidade. As 1.091 operações de RDB coincidem dentro das 1.682 importadas. São 496 compras e 595 vendas, distribuídas em cinco produtos. Há 1.084 lançamentos a 100% e sete a 120% do CDI. Não reimportar.
- Tratar fluxos e cinco saldos exportados como referência inicial. Reconstruir posição por produto com CDI diário SGS 12 aplicado ao saldo anterior antes dos fluxos. Não presumir imposto, IOF, extrato ou saldo líquido. Quatro excessos de resgate sobre o modelo bruto foram sinalizados, em out/22, nov/23, ago/24 e mai/26. Piso zero nesses casos é estimativa. A diferença final por produto antes do ajuste variou de −0,19% a +3,90%.
- Em 20/12 substituir a marcação pelos saldos do arquivo somente para o respectivo titular, produto e data. Sem retroagir ou lançar aporte artificial. O efeito da marcação no retorno parcial foi de −0,38 p.p. A série antes do corte continua estimada. Confrontar posteriormente com o Nubank, inclusive juros, datas de liquidação, resgates e tributação.
- Foram usados 1.259 pagamentos exportados em BRL. Não somar com os direitos do arquivo oficial. Repetir o ensaio separadamente com 1.004 direitos pagos do replay anterior. Proventos exportados não certificam a base de produção.

## Cálculo e ativação

A API consolida a série opcional em consolidatedSummary.returns.dailyTwr. Usa a mesma revisão e o mesmo corte de returns. Preserva method e managementScope anteriores. O novo objeto contém method daily_twr, scope portfolio_including_rdb, managementOnly verdadeiro, rdbSource e months. Cada competência traz returnPct, linkedPct e dietzPct em pontos percentuais, provisional, quality, estimates e blockers. Ausência de série é compatível com revisões antigas. O Flutter deve identificar o método e o escopo, preservar o primeiro mês, distinguir indisponibilidade de zero e evitar encadear lacunas. Nenhuma implementação web prevista.

- Cota inicial 1. Multiplicar por (fechamento + vendas líquidas + proventos pagos) / (fechamento anterior + compras com taxas). Compras no início e vendas no fim do dia são hipóteses. Conversões internas têm fluxo externo nulo. Acompanhar dias corridos inclusive aportes fora do pregão. Preço repetido recebe carried_price e custo recebe ledger_cost, contados por instrumento-dia, inclusive fins de semana. O relatório é gerencial mesmo quando o preço é observado.
- Dietz de controle usa os mesmos saldos, fluxos e recebimentos. Peso de compra (N−d+1)/N e de venda (N−d)/N, com N limitado ao corte. Não misturar com o Dietz legado sem RDB. O benchmark mensal do Investidor 10 foi registrado na tela geral e arredondado a duas casas. Os acumulados da comparação são produtos dessas taxas, não o total publicado.
- O carregador lê DIVIDEND_ARCHIVE_DIR/<sha256>.csv quando DAILY_BRL_SHA256 está configurado. Validar hash, cabeçalho date,ticker,close, datas ISO, preços positivos em BRL e unicidade. Sem arquivo configurado manter o contrato antigo. Saldo de titular não pertence a esse arquivo. InvestorRdbBalances é entrada de contexto por titular no ensaio. A integração de saldos privados na reconciliação hospedada e a publicação do arquivo de mercado estão pendentes.
- Insumos privados do ensaio em preparar-twr.py, Replay.csproj, Program.cs e comparar-twr.py, fora dos repositórios. Executar nessa ordem após build Release da API, usando replay integral6, ZIP e séries br-prices e us-prices. Arquivo diário local cf5f6847874c8c65fb96d0dd59f06a20c25ca8ad2b830f4b983c586f63d828f6 com 119.542 observações. Foram usados COTAHIST B3, PU Base Manhã, fechamentos Yahoo e câmbio SGS 1. Normalizar B3SA3 em 14/05/21 e KISU11 em 23/07/21 para a quantidade já creditada antes do pregão ex. Rever base de splits, câmbio em feriados, BFH e IRS. Faltam séries diárias de seis símbolos USD, da previdência, de BTC e do recibo transitório. Houve custo em 76 competências.

## Resultado de precisão

Erro absoluto médio mensal contra o Investidor 10 em pontos percentuais. O horizonte comum de meses encerrados termina em novembro. Dezembro usa preços e taxas disponíveis até o corte de 20/12, com tela de 24/12.

| Janela | Meses | TWR com RDB | Dietz com RDB | TWR sem RDB |
| --- | ---: | ---: | ---: | ---: |
| Mar/20 a ago/22 | 30 | 0,4769 | 1,5858 | 0,4769 |
| Set/22 a nov/26 | 51 | 0,1401 | 0,1370 | 0,2744 |
| Mar/20 a nov/26 | 81 | 0,2648 | 0,6736 | 0,3494 |
| Com dezembro parcial | 82 | 0,2978 | 0,6999 | 0,3888 |

82 taxas e 82 acumulados estimados, com produto dos meses conferido. 76 meses a até 1 p.p., 69 a até 0,5 p.p. e três coincidentes a duas casas. A vantagem agregada depende bastante do início da carteira. Em março de 2020 o desvio caiu de 28,33 para 0,23 p.p. Em 51 competências encerradas desde a entrada dos RDBs o Dietz de controle tem erro médio ligeiramente menor.

## Pendências de precisão e operação

- Out/20, nov/21, dez/21 e jan/22 excedem 1 p.p. Conferir IRCP, conversão para IRS, moedas, preços ausentes, bonificações e previdência. Retirar IRCP e IRS em teste alterou cada um dos três meses da virada em menos de 0,07 p.p. O resíduo não está explicado por esse par isolado.
- Dez/25 muda 1,077 p.p. ao substituir pagamentos exportados pelos direitos pagos. Rever amortização de IRDM11, UNIP6 e IRS, evitando duplicidade com conversões. Não exigir comprovante pessoal para o evento público. Rever também ENBR3 em mai/22.
- Dez/26 tem cortes diferentes. A sensibilidade sem RECR11 e TRXF11 foi de 1,299 p.p. Remover posições muda o denominador e não identifica erro causal. Repetir com datas comuns. Não excluir ativos da referência.
- Antes do deploy, versionar fontes, revisar ajustes e lacunas, preparar ingestão protegida por titular, reconciliar o livro da API e repetir no ambiente hospedado. O replay privado não altera a carteira, o histórico fiscal, risco ou FIRE.
- Evidências locais de engenharia. Build Release sem avisos, 300 testes aprovados incluindo dez específicos, validação de contrato, round-trip do relatório e execução da consolidação. O relatório de ensaio comprimido com Brotli Fastest ocupou 138.385 bytes. Não equivale a uma medição de memória no Cloud Run.
