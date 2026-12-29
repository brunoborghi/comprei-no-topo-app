# Decisões do cliente Flutter

## Limite da sessão

`PortfolioBloc` preserva a interface das telas. `PortfolioReader` usa a assinatura mais recente. A geração muda na saída ou troca de conta. `PortfolioQuotes` controla cotações, complementos e a atualização das posições para exibição. `PortfolioCommands` aplica os resultados do livro somente na geração que os solicitou.

A aplicação injeta um único `PortfolioCommandCoordinator` na carteira e no importador. O coordenador mantém a ordem por titular até o fim da intenção, inclusive durante a releitura de uma gravação e entre os lotes do mesmo arquivo. Uma falha libera a fila. O adaptador bloqueia o próximo envio enquanto houver recibo pendente. Um comando enfileirado para uma sessão encerrada perde validade.

## Abas e dispositivos

Em navegadores com Web Locks, uma trava por titular cobre a intenção inteira e as leituras que podem resolver recibos. Sob a trava, o app recarrega as preferências para observar a pendência deixada por outra aba. Sem Web Locks, há fila por instância e atualização do cache. Nos demais dispositivos, a API continua responsável por conflitos de revisão e idempotência.

## Fronteiras

| Operação | Condição de envio e confirmação |
|---|---|
| Produto | `POST /api/v1/portfolio/custom-products` recebe dados do formulário, sem titular nem datas. Confirmação exige recibo `custom-product` e presença do ID no livro oficial. |
| Lançamento e desfazer | As ações `add` e `delete` usam o ID confirmado. Um lançamento composto cria e relê o produto antes de comprar. |
| Avaliação e reconciliação | As ações `valuation` e `reconcile` conferem a identidade e a próxima revisão do recibo. |
| Metas | `PUT /targets` envia `If-Match` com a revisão específica e confere o mapa completo e a próxima `targetRevision`. |
| Importação | Manifesto e recibo por lote, com até 400 linhas. Uma resposta perdida exige consultar o progresso. |
| Zerar e restaurar | Prévia, frase e revisão permanecem vinculadas. A recuperação consulta o manifesto e retoma somente uma transferência já admitida. |

O SDK deixa de conhecer produtos, posições, lançamentos e metas. A demonstração local continua isolada e não habilita entrada de convidados no produto. O JSON exportado preserva os ajustes fornecidos pela API. A importação de arquivos continua limitada a transações. A restauração integral permanece a cargo da API.
