# Importação de operações v1

## Identidade e contrato

O Flutter calcula SHA-256 sobre os bytes selecionados, sem enviar o arquivo bruto ao endpoint de lotes. O ID usa o hash em hexadecimal e, depois de um reset, o prefixo r{importEpoch}_. O proprietário vem da autenticação. O arquivo pode ser renomeado. Qualquer mudança de bytes cria outra identidade e exige nova revisão econômica. O hash do arquivo é uma convenção do cliente e não atesta a autenticidade do documento de origem.

O servidor mantém users/{uid}/imports/{id} com ownerId e manifest (JSON interno). A versão 1 aceita 1 a 100.000 posições lógicas após a seleção das abas relevantes. Índice do lote a partir de zero, posição a partir de um. A posição corresponde ao extrato normalizado, não ao número físico de uma célula. A chave técnica é titular, importação e posição. O ID da transação persistida continua independente. O servidor calcula o digest SHA-256 do lote tipado com conteúdo, revisão, posição e decisão. O reenvio idêntico recupera o recibo original. Alterar um lote confirmado resulta em conflito mesmo se apenas uma quantidade mudar.

GET /api/v1/portfolio/imports/{id} retorna 404 import_not_found somente na ausência do manifesto do titular. O Flutter interrompe o fluxo para outros erros de consulta. Não há gravação na análise ou na edição da prévia. POST no mesmo caminho recebe um bloco de 400 ou o último saldo exato. Exemplo mínimo de entrada

```json
{"version":1,"total":1,"index":0,"revision":0,"rows":[
  {"position":1,"decision":"include","transaction":{
    "date":"2025-01-01","group":"Negociação","type":"Compra","ticker":"SYN3",
    "assetClass":"Ações BR","quantity":1,"unitPrice":10,"totalBrl":10,"feesBrl":0,"currency":"BRL"
  }}
]}
```

## Decisões

- include confirma uma nova linha. O servidor recusa coincidência econômica sem decisão.
- distinct permite uma segunda operação com os mesmos valores. Não permite reutilizar um identificador externo.
- ignore registra a posição como ignorada, sem gerar movimento. As decisões dos lotes inéditos devem ser revistas ao selecionar o arquivo novamente.
- Uma linha inválida gera conflito com posição lógica. Nenhuma linha desse lote avança. A rejeição é transitória e não integra o manifesto confirmado.
- A interface pede uma decisão para duplicados e conflitos. Interromper durante o envio espera o lote atual e impede os seguintes. Fechar a prévia não desfaz lotes anteriores.

## Recibos

Cada recibo contém index, start, outcomes (C confirmado, I ignorado), imported, ignored, revision, digest e assets. As posições são start + deslocamento. O progresso agrega id, version, total, revision, batches, processed, confirmed, ignored e remaining. Não guarda arquivo, nome, ticker, preço, observações ou token no manifesto. O caminho contém um identificador correlacionável e deve ser tratado como privado.

O commit compara o token completo da 02 e o histórico anterior dentro da transação. Publica manifesto, adições, posições, resumo e revisão juntos. A repetição após perda da resposta consulta o servidor, sem novo POST automático. Se a revisão mudou por outra operação, o cliente não retoma automaticamente. O usuário deve conferir o extrato e preparar apenas o saldo ainda ausente. Não há mesclagem automática de revisões.

## Reset e restauração

A revisão consolidada mantém importEpoch. O reset da 05 guarda previousImportEpoch e adota a revisão do reset como novo ciclo. A restauração elegível recupera o ciclo anterior. Importar JSON cria operações e não repõe identidade, permissões, preferências ou a cópia privada. Uma nova escrita após reset pode impedir a restauração, como definido na 05. O mesmo arquivo concluído no mesmo ciclo recupera o resultado anterior, mesmo se um movimento individual tiver sido removido depois.
