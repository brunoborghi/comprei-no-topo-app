# Metas e sincronização por conta

## Precisão de persistência

Uma unidade representa 0,01 ponto percentual. 100% corresponde a 10.000 unidades. A entrada é um mapa de percentuais por classe, com ao menos uma chave. Rejeitar chaves desconhecidas, valores não finitos ou fora de [0, 100] antes do arredondamento. Completar classes ausentes com zero na API. Para cada parcela, usar a representação decimal do número recebido e arredondar a metade para cima. Somar os inteiros. O intervalo válido é inclusivo de 9.995 a 10.005. Fora dele a gravação é recusada.

Aplicar a diferença para 10.000 à maior parcela arredondada. Empates seguem Ações BR, FIIs, ETFs, BDRs, Stocks EUA, Cripto, Tesouro, Renda Fixa e Previdência / Outros. A ordem de chegada das chaves não altera o resultado. Reaplicar a regra ao mapa confirmado mantém os valores. A ação explícita de normalizar o rascunho usa proporções e distribui os centésimos restantes pelas maiores partes fracionárias. Ela não é executada implicitamente para salvar um total inválido.

| FIIs | Cripto | Unidades antes do ajuste | Resultado FIIs / Cripto |
|---:|---:|---:|---|
| 50 | 49,94 | 9.994 | Recusar |
| 50 | 49,95 | 9.995 | 50,05 / 49,95 |
| 50 | 50 | 10.000 | 50 / 50 |
| 50 | 50,05 | 10.005 | 50 / 50 |
| 50 | 50,06 | 10.006 | Recusar |

- Empate em 49,975 para Ações BR e FIIs produz 4.998 + 4.998. Os quatro centésimos vão para Ações BR, com confirmação de 50,02 e 49,98.
- 33,314 + 33,314 + 33,324 soma 99,952. Após arredondamento são 3.331 + 3.331 + 3.332 = 9.994. Preservar o estado anterior.
- ETFs 40 e Ações BR 60 permanecem separados. Um cadastro antigo que só contenha Ações BR não permite deduzir quanto deveria ser ETF.

## Contrato de edição

Exemplo sintético de requisição e confirmação esperada. O instante é ilustrativo.

```http
PUT /api/v1/portfolio/targets
If-Match: "7"
Content-Type: application/json

{"classTargets":{"FIIs":49.975,"Ações BR":49.975}}
```

```json
{"updated":true,"targetRevision":8,"classTargets":{"Ações BR":50.02,"FIIs":49.98,"ETFs":0,"BDRs":0,"Stocks EUA":0,"Cripto":0,"Tesouro":0,"Renda Fixa":0,"Previdência / Outros":0},"updatedAt":"2026-12-22T12:00:00.0000000+00:00"}
```

HTTP 200 e ETag `"8"` confirmam a substituição. Outra sessão com `"7"` recebe 409, updated=false, versão 8, mapa atual e mensagem. Um conflito de perfil indisponível também pode resultar em 409 sem mapa. Recarregar e revisar antes de reenviar. Ausência ou formato inválido de If-Match dá 428. Alocação inválida dá 400. O updatedAt da resposta é o instante de resposta da API, não o relógio do último recálculo.

## Histórico e fonte por campo

| Campo | Antes | Após a change 20 | Escopo e recuperação |
|---|---|---|---|
| classTargets | Mapa sem versão e escritores diretos | users/{uid} via API .NET em transação, targetRevision ausente equivale a 0 | Revisão independente do livro. Primeiro salvamento vira 1. A resposta do servidor confirma o mapa. Visitante permanece local no Flutter. |
| cerradoNotes | Cache por usuário no Flutter e mapa de perfil na Web | users/{uid}.cerradoNotes, inteiro de 1 a 10 por ticker normalizado | Transação compara os valores editados à leitura base. Mantém símbolos de outras sessões. Não há contador histórico por nota. |
| Cache de notas | comprei_no_topo_cerrado_notes_v1_{uid} | cnt_notes_confirmed_{uid}, com leitura da chave antiga | Flutter pede importação se o mapa remoto está vazio. Cache sem dono não é importado. A chave antiga é preservada. |
| Alertas | priceAlerts | users/{uid}/priceAlerts, filtro por ownerId, limite de 100 no leitor Flutter | Fluxo próprio. Visitante local. Gravar preferências não substitui alertas. |
| Preferências | Perfil compartilhado com metas | Atualizações parciais de tema, densidade e máscara. Flutter também grava escala, contraste e movimento | Última confirmação de preferências vale para a sessão. Alterar escala não inclui tema no patch. Não há histórico por campo no servidor. |
| Livro e projeção | revision e projectionRevision | coverage acrescenta targetRevision e lastProjectionAt | O instante vem de UpdateTime do resumo quando atual. Se faltar, não inferir pela hora do login. Medir o instante exato de execução exigiria registro separado. |
| FIRE | Cartões com bases diferentes | Referência padrão de R$ 8.000/mês e retirada simulada de 4% ao ano na visão geral dos dois clientes | R$ 2.400.000 é o cenário inicial do cartão. Não é meta individual sincronizada. O simulador Web por dividend yield conserva premissas independentes para a change 22. |

O perfil representa uma carteira por uid no modelo atual. O ticker continua sendo a chave legada. Bloquear ambiguidades detectáveis na carteira e não converter automaticamente para ISIN. Reutilização histórica de símbolo e múltiplas carteiras sob o mesmo uid exigem identidade persistente adicional. Conflitos por valor não detectam uma sequência A → B → A de notas.
