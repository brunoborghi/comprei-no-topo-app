# Proventos e Extrato · revisão da fase 3

[Aplicação local](http://localhost:51939/#/proventos) · [Extrato direto](http://localhost:51939/#/proventos?tab=extrato) · [Pendências da etapa 2](etapa-2-api-proventos.md)

## Matriz de inspeção autenticada

| Flutter Web | Análise e ano a ano | Extrato e fluxos | Mapa anual |
| --- | --- | --- | --- |
| 390 × 844 · Papel quente | Cartões e troca de ano | Busca, limpeza e detalhe | Grade por ativo e auditoria |
| 390 × 844 · Grafite | Seleção pela barra mensal | Total do mês, filtro ativo e cartões | Escala individual e ano |
| 1440 × 900 · Papel quente | Comparativo mensal, ranking e pagador | Contagem e linhas | Tabela e escala por ativo |
| 1440 × 900 · Grafite | Comparativo anual e classes | Lançamento e Raio-X | Escalas e tabela |

Cenários distribuídos entre os quatro ambientes no navegador. As contagens são observações da sessão e podem mudar com atualização da carteira. Os testes com atraso e erro utilizam dados controlados. Nenhum registro da conta foi criado, editado ou excluído.

## 1. Análise e ano a ano

- A navegação fica acima dos indicadores. As outras abas abrem diretamente no conteúdo que a pessoa escolheu.
- O cartão de recebidos lista o ano da comparação. A falta de base anterior aparece como “Sem base”. Mudanças de ano evitam comparar um período com ele mesmo.
- A média mensal divide o recebido por 12. A diária usa o número de dias do ano selecionado. São médias anuais, inclusive para ano em andamento. O YoC e o DY usam a base de 12 meses do serviço. O progresso FIRE usa a meta patrimonial padrão.
- Removida a multiplicação fixa por 1,085 e a referência estática ao CDI. O app usa os valores registrados. A estimativa mensal sem fonte aparece como N/D.
- No gráfico anual, as classes fora de ações brasileiras e FIIs aparecem em “Outras classes”. O gráfico de comparação, a composição por classe e o ranking usam o mesmo conjunto de lançamentos consolidados.
- No ranking, testar classe, recebido/anunciado e ordenação. Na carteira inspecionada, a situação anunciada não retornou pagadores para 2026. A abertura de um pagador revelou 11 lançamentos. Um deles levou ao painel de valor, situação, data ex, origem e quantidade. Fechar retornou ao pagador.

## 2. Extrato e fluxos

- A barra de agosto abriu 24 movimentações de agosto de 2026. O cartão de recebidos coincidiu com o total do mês no gráfico. O teste de regressão contém pagamentos de maio de dois anos distintos e exige que maio de 2023 retorne só o evento daquele ano.
- A busca por PETR reduziu 2.182 movimentações para 22 durante a inspeção. Limpar restabeleceu o conjunto. Grupo, busca e mês afetam contagem, cartões e paginação. Sem mês ativo o extrato considera todos os anos.
- Aportes menos retiradas, proventos efetivamente recebidos, compras e vendas têm cartões separados. Compras e vendas não entram no saldo de aportes externos.
- O painel detalha classe, situação, quantidade, moeda de origem, valor unitário, taxas e observação quando disponíveis. Para lançamentos vinculados por identificador, data e ticker, mostra também os metadados disponíveis no consolidado. O Raio-X exige uma posição localizada na carteira. Na última conferência, BTLG11 abriu sobre o Extrato sem mudar de rota. Escape no desktop claro e o botão de retorno no celular escuro voltaram ao detalhe do lançamento. Depois de fechar o detalhe, o Extrato continuou aberto.

## 3. Mapa anual

- Conferir o ano na própria aba. A carteira exibiu 23 ativos em 2026 e 26 em 2025. Trocar o período remove o filtro mensal anterior.
- A escala global considera todos os ativos do ano, inclusive os de outras páginas. Por ativo, considera o maior mês da linha. Células representam recebimentos. Os anunciados permanecem separados.
- Em larguras estreitas, os 12 meses ficam em grade por ativo. Em larguras amplas, a tabela usa os meses nas colunas. Os valores da grade são arredondados e o painel conserva os centavos.
- Conferida uma célula de fevereiro com o pagamento consolidado e sua participação no ano. O detalhe exclui eventos futuros e a receber. Em privacidade, valores e percentuais ficam mascarados e a intensidade deixa de codificar o montante.

## 4. Carregamento e falhas

- Primeira carga de Análise com abas, cinco indicadores e gráfico. Entrada direta no Extrato com quatro cartões, busca e linhas. Ambos usam CntAreaSkeleton.
- Atualização com dados mantém o conteúdo e mostra progresso. Falha de leitura oferece nova tentativa. A carga alternativa de eventos sinaliza falha parcial e ignora respostas de uma seleção anterior de tickers.
- Widgetbook com exemplo ilustrativo e geometria compartilhada para o skeleton de Proventos. Testes de transição aos 320, 390 e 1200 px, nos dois temas, incluindo movimento reduzido. Regressões da aplicação cobrem os dois pontos de entrada e preservação na atualização.

## Limites

O teste foi realizado em Flutter Web. O fluxo completo de gravação, importação e exportação permanece no item 2.2 da fase 3. A segunda etapa trata cobertura, retenção, câmbio, reconciliação e desempenho. Esta entrega não altera o backend.
