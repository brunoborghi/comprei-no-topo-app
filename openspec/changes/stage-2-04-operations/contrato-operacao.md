# Contrato de gravação recuperável · v1

## Escopo

POST e DELETE de lançamentos individuais em /api/v1/portfolio. A identidade vem da sessão AllowlistedInvestor. A chave identifica uma tentativa dentro do titular. A ação é vinculada à chave e uma ação diferente gera conflito. Outra conta pode usar o mesmo texto de chave em seu espaço privado. O servidor não aceita o titular pelo corpo.

| Entrada | Regra |
|---|---|
| Idempotency-Key | 1 a 96 caracteres ASCII alfanuméricos, hífen ou sublinhado. Flutter sorteia 16 bytes antes da chamada e envia 32 dígitos hexadecimais |
| X-Expected-Revision | Inteiro de 64 bits não negativo, opcional com chave. Flutter utiliza a última revisão lida da conta quando disponível. Sem revisão informada, continua a comparação transacional do snapshot da 02 |
| Assinatura v1 | SHA-256 da serialização UTF-8 no servidor de versão, ação, revisão esperada e DTO tipado completo ou ID da exclusão. Omissões seguem os defaults do DTO. Espaços nos valores ou outra revisão podem mudar a assinatura. Não é uma chave de deduplicação entre operações |
| Persistência | users/{uid}/operations/{operationId}. Titular validado pelo caminho e ownerId. Apenas a API grava. O documento não entra no snapshot, exportação ou limpeza da carteira |
| Janela | Sete dias corridos a partir de recordedAt UTC, escolha desta implementação. A expiração lógica retorna 410. O registro continua reservado. Não há TTL físico configurado ou reciclagem automática |
| Privacidade | Recibo HTTP sem assinatura, UID, valor, ticker, notas ou corpo da solicitação. Cache-Control private, no-store. Não registrar corpos, chaves, recibos ou credenciais em telemetria. Revisar mascaramento dos segmentos de URL na infraestrutura antes de publicar |

### Exemplo sintético

```http
POST /api/v1/portfolio/transactions
Idempotency-Key: op-A
X-Expected-Revision: 0
Content-Type: application/json

{"date":"2025-01-01","group":"Negociação","type":"Compra","ticker":"SYN3","assetClass":"Ações BR","quantity":1,"unitPrice":10,"totalBrl":10}
```

Recibo exemplificativo com dados substituídos. A primeira resposta também preserva os campos originais do lançamento.

```json
{
  "receipt": {
    "operationId": "op-A",
    "action": "add",
    "status": "confirmed",
    "transactionId": "tx_sintetica",
    "revision": 1,
    "assetCount": 1,
    "recordedAt": "2026-12-23T12:00:00+00:00",
    "expiresAt": "2026-12-30T12:00:00+00:00",
    "expired": false
  }
}
```

| Operação | Respostas esperadas |
|---|---|
| POST /transactions | 201 com lançamento e recibo. Repetição válida retorna 200 com o recibo original |
| DELETE /transactions/{id} | 200 com identificação da exclusão e recibo. Repetição válida retorna 200 com o mesmo recibo mesmo que o movimento já não exista. Outra tentativa sem movimento recebe 404 |
| GET /operations/{operationId} | 200 confirmado ou cancelado, 404 operation_not_found para referência ausente no titular, 410 operation_expired após a janela |
| DELETE /operations/{operationId} | Se ausente, cria marcador cancelled em transação. Se confirmado, devolve o recibo e mantém o lançamento. Cancelamento repetido mantém o mesmo marcador. Desfazer um lançamento confirmado requer DELETE de lançamento com nova chave |
| Demais estados | 400 entrada inválida, 401/403 autenticação e permissão, 409 portfolio_conflict para conteúdo, revisão, cancelamento, venda acima da quantidade ou cobertura inconsistente. 503 durante pausa ou indisponibilidade. Timeout e erro de transporte mantêm o resultado em aberto |

A inclusão e a exclusão permanecem disponíveis sem chave para clientes anteriores. Nesse caminho não há garantia de recuperação por ID de tentativa. O app atualizado precisa do servidor atualizado para que uma resposta perdida possa ser resolvida. Não há promessa de processamento único entre dispositivos ou chaves diferentes.

## Atomicidade e retomada

O primeiro GET pontual do recibo evita varrer o livro na repetição. A segunda conferência após a leitura integral resolve uma conclusão durante essa leitura. Na publicação, a transação lê novamente a referência, confere a revisão e as versões dos documentos e cria o recibo junto ao lançamento ou à exclusão, às posições, ao resumo e ao contador. A criação condicional é a reserva. Não há intervalo em que uma reserva abandonada pareça uma gravação concluída.

Uma venda com quantidade positiva compara a quantidade pedida à posição consolidada do mesmo código e classe no livro disponível. A revisão impede que duas gravações concorrentes publiquem sobre a mesma base. A regra não substitui validações históricas de saldo por data ou tratamento de venda a descoberto.

O estado confirmed indica efeito financeiro persistido. A atualização da tela é separada. A revisão do recibo é comparada à revisão do GET. Na mesma revisão o lançamento precisa estar presente para inclusão ou ausente para exclusão. Se a carteira já avançou e o efeito foi superado, a tentativa é encerrada como superseded no cliente sem recriar o movimento.
