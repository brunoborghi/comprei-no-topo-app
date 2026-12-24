# Diagnóstico por origem e publicação

Último ensaio controlado com origem lenta, limite por origem de 120 ms e total de 300 ms. Tempos locais em ms, arredondados pelo cronômetro. Não representam o desempenho dos provedores reais.

| Origem | Resultado | ms | Interpretação |
|---|---|---:|---|
| B3 | timeout | 123 | cobertura desconhecida |
| Yahoo | empty | 0 | consulta sem eventos |
| Brapi | ok | 0 | dados disponíveis |
| CVM | not_applicable | 0 | fora do universo |
| Dump | empty | 0 | sem eventos locais |
| Cache | empty | 0 | sem base anterior |

Falhas viram unavailable, sem texto bruto do provedor. A interface separa corte, vazio e consulta inconclusiva. O diagnóstico não publica. A prévia repete o diagnóstico e exige cache legível. Só a origem escolhida precisa oferecer cobertura completa.

## Diferenças observadas

* TRXF11 sintético com seis eventos. Uma entrada de setembro da CVM para dois pagamentos de setembro e nenhuma para outubro, novembro e dezembro. Quatro saídas sem reposição, desdobramento mantido, versão ausente, seis eventos intactos no cache.
* PETR4 sintético com 251 registros na origem e 250 na base. A resposta indica truncated, eventCount 251 e lista 250. A versão não pode ser publicada. Os controles com 249 e 250 completos passam.
* Disputa no emulador com duas prévias válidas da mesma base. Uma publicação, conflito na outra. A reversão recupera o evento original, preserva 2019 e 2099 e recusa segunda reversão.

## Exemplo reduzido do protocolo

Valores ilustrativos, identificadores substituídos. O cliente mantém a versão entre tentativas. O servidor conserva a proposta inteira e a base anterior, sem depender de nova consulta na confirmação.

~~~json
{"ticker":"PETR4","chosenSource":"brapi","version":"0123456789abcdef0123456789abcdef","baseRevision":"absent","expiresAt":"2026-12-22T12:05:00Z","proposedCount":1,"unreplacedExits":[],"exceedsEventCap":false}
~~~

~~~http
POST /api/v1/admin/market/dividends/PETR4/confirm
If-Match: "0123456789abcdef0123456789abcdef"
Idempotency-Key: 0123456789abcdef0123456789abcdef
Content-Type: application/json

{"chosenSource":"brapi"}
~~~

~~~json
{"replayed":true,"memoryInvalidated":true,"cache":{"ticker":"PETR4","chosenSource":"brapi","chosenAt":"2026-12-22T12:01:00Z"}}
~~~

O primeiro sucesso devolve replayed falso. Uma repetição recupera o resultado histórico, inclusive se outra revisão tiver sido aplicada depois. Reconsultar para obter o estado atual.
