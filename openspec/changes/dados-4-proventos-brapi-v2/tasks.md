# Tarefas

Depende do cliente v2 e da cota da onda 2. Um PR na API.

- [ ] 1.1 D4.1: divisão por classe, `startDate` obrigatória em FII, paginação de fundos, um FII no lote de ações, lista vazia que não confirma mês sem distribuição.
- [ ] 1.2 D4.2: `rawRate` com bonificação posterior sai igual ao pago e não é multiplicado; sem `rawRate`, usa a v1; `NominalDividendTests` sem alteração.
- [ ] 1.3 D4.3: exemplo de ITUB4: 1.000 ações na data-com de 29/11/2024, data ex em 02/12 e crédito em 02/01/2025 dão um JCP bruto de R$ 17,65. Data ex nula, igual à data-com, prazo de pagamento e informe mensal de FII.
- [ ] 1.4 D4.3: identificadores e `ExDate` de eventos existentes idênticos; ajuste manual gravado neles continua valendo.
- [ ] 1.5 D4.4: parcelas gêmeas, amortização fora do rendimento, cancelamento, retificação, importação repetida sem duplicar. `CorporateDividendCanonicalizerTests` sem alteração de expectativa.
- [ ] 1.6 D4.5: relatório da comparação, com as contagens por classe e sem dado do titular.
- [ ] 1.7 Contrato: `firestore-contract.json` e `openapi.yaml` (`sources.brapiV2`, `exDateActual`).
- [ ] 1.8 Aceite comum da API.
- [ ] 1.9 Com o pedido do titular: comparação da referência local e contagem das transições em `evidencias.md`.
