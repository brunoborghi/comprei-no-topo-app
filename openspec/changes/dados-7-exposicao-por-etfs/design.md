# Design: exposição por dentro dos ETFs

## D7.1 Condição de entrada

A sonda 0.2 precisa mostrar composição para BOVA11, IVVB11 e WRLD11. A cobertura da brapi diz que não há; a documentação diz que há (plano, A10). Sem composição, a parte da B3 espera e a dos EUA segue.

## D7.2 ETFs da B3

`GET /api/v2/funds/holdings?symbols=X`, visão `lookthrough`, paginada até o fim. A brapi já abre até cinco níveis e detecta ciclo.

Guardar `referenceDate`, `summary.oldestReferenceDate`, `summary.resolvedPercent`, `summary.unresolved` e `confidentialWeightPercent`. `issuerComposition` tem outra data e outra origem: não misturar.

Só o ticker do fundo sai da API. Peso, valor e quantidade nunca. Por isso a rota `/funds/exposure` está vedada.

## D7.3 ETFs dos EUA

1. Ticker para CIK, série e classe por `company_tickers_mf.json`.
2. NPORT-P mais recente **já publicado** na data da análise, e a retificação que o substitua.
3. Peso de cada posição pelo percentual do patrimônio no relatório. Posição vendida mantém o sinal.

`EdgarDisclosures` faz as consultas, com o contato, o intervalo e o recuo de hoje.

## D7.4 Guardar

`market/shared/fundHoldings/{ticker}/reports/{referenceDate}`, em partes abaixo de 1 MiB, com índice de campos desligado na lista. Um relatório publicado não muda; retificação é documento novo.

## D7.5 Soma

Exposição da empresa = peso direto + soma de (peso do ETF × peso da empresa no ETF).

- Empresa por identidade validada: CNPJ, CUSIP ou ISIN do relatório ligado ao emissor em `InstrumentDirectory`. Ações ON e PN, BDR e ação de origem somam na mesma empresa. Nome parecido não liga.
- O ETF não aparece junto com os seus componentes no mesmo total.
- O que não abriu fica em "Não identificado", com motivo. Os pesos não são forçados a 100%.
- Relatório com mais de 200 dias: usado, com aviso. Sem relatório: o ETF fica inteiro como posição direta.
- Cálculo por titular, na leitura, sem guardar o resultado na coleção comum.

Exemplo de aceite: 30% em VTI, com 7,14515% em NVIDIA, e 10% em NVDA dão 12,143545%, exibido como 12,14%.

## D7.6 App

O cartão "Maiores exposições" ganha duas opções: "Ativos" (padrão, igual a hoje) e "Por dentro dos ETFs".

- Linha da empresa com o total e, ao abrir, os caminhos: "Direto 10,0% · VTI 2,1%".
- Rodapé: "84% da carteira identificada · dados de 30/09/2026", com a data mais antiga usada.
- Sem ETF na carteira, a opção não aparece.
- Percentuais continuam visíveis com "Valores ocultos".

## Reversão

`FundHoldings=legacy`: a opção some.
