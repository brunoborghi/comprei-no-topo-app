# Relatório de conflitos e recibos sintéticos

[Oráculo anterior à execução](oraculo.md) · [Manifesto](manifesto.md)

## Caso HTTP com emulador

Projeção resumida dos recibos, sem expor digest ou identificador de titular. Foram conferidos progresso, contagens, sequência e total final em ImportRecoveryHttp. Os intervalos abaixo derivam da ordem fixa da massa.

| Índice | Posições | Confirmadas | Ignoradas | Revisão | Saldo |
| --- | --- | --- | --- | --- | --- |
| 0 | 1–400 | 400 | 0 | 1 | 450 |
| 1 | 401–800 | 400 | 0 | 2 | 50 |
| 2 | 801–850 | 50 | 0 | 3 | 0 |

A primeira compra usou include e as seguintes distinct. O GET do novo host após descartar o corpo da segunda resposta retornou 800 confirmações e 50 restantes. O teste Flutter com essa resposta verificou um único envio de 50 linhas no índice 2. A carteira terminou com 850 unidades, R$ 8.500 investidos, 850 linhas de dados no CSV e R$ 8.500 na soma do JSON. A fixture Flutter de exportação independente preservou R$ 3.150,00 de valor e R$ 4,50 de taxas no CSV, XLSX e JSON. O XLSX usa a aba Extrato para evitar duplicar proventos.

## Conflitos por linha

| Caso | Decisão e resultado |
| --- | --- |
| 401 com 30/02/2025 | 409 antes de gravar o segundo lote. Permaneceram 400 confirmadas |
| 801 enviada antes de 401–800 | 409 por ordem, sem avanço |
| Repetição de 1–400 sem mudança | 200 com recibo anterior |
| 1 alterada de uma para duas unidades | 409 de lote divergente. Permaneceram 800 confirmadas |
| 2 com mesmo valor da 1 e include | Conflito antes da gravação. distinct foi aceito na massa principal |
| 2 com ID externo da 1 | distinct recusado. Com ignore, recibo CI, uma compra e uma ignorada |
| 1 com data impossível, EUR, taxa, quantidade ou total negativo | Rejeições independentes, nenhuma transação gravada |
| Parada solicitada no primeiro lote | Um envio de 400, 450 não enviadas. Não há compensação financeira |
| Sem resposta e sem commit no transporte Dio | Uma consulta e um POST. Erro mantido sem reenvio |
| Sem resposta com commit no transporte Dio | Uma consulta e um POST. Cliente recuperou a confirmação |

Os conflitos de conteúdo em lote já confirmado são detectados pelo digest do lote. A linha específica acima é conhecida pelo ensaio. O servidor não armazena o histórico de valores para reconstruir diferenças campo a campo.
