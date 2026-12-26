# E06 · Leitura de carteira no Flutter

[Contrato](../tool/contracts/README.md) · [OpenSpec](../openspec/changes/e06-leitura-carteira/specs/portfolio-api-and-persistence/spec.md) · [Autoridade da E05](e05-autoridade.md)

## Abertura

As consultas autenticadas pedem `includeIncomeEvidence=true`. O app só aceita evidências com escopo gerencial, revisão do livro idêntica e listas de evidências e contribuições. Dado incompatível ou indisponível não equivale a renda zero. Se ambos os campos da inclusão estiverem ausentes, o app consulta uma vez a rota independente por compatibilidade. Erros de sessão interrompem o fluxo.

Aberturas simultâneas do mesmo titular compartilham a leitura antes de entrar na trava entre abas. A chave incorpora a geração da sessão, a revisão financeira, a revisão de metas, a revisão aguardada, o ciclo de escrita e o tipo da consulta. A confirmação de um comando já detém a trava e tem fluxo separado. A promessa é removida ao terminar, inclusive em falha. A atualização manual seguinte consulta o servidor. O cliente não persiste cópias adicionais da carteira.

A leitura autenticada da carteira e a consulta legada de evidência dispensam a repetição automática por falhas de rede ou HTTP 5xx. O tratamento de 401 mantém a renovação única da E02. As demais rotas conservam suas políticas. Uma projeção atual com resposta completa de eventos vazia deixa de acionar a reconciliação após carregar um novo ticker. A atualização diária por dados ausentes ou defasados, os intervalos das cotações e o comando manual continuam preservados.

## Resumo na abertura autenticada

A assinatura da carteira pede `GET /api/v1/portfolio?includeIncomeEvidence=true&useProjection=true`. A API valida o resumo do titular e a revisão dentro da leitura. O Flutter continua recebendo todas as posições e transações necessárias à tela, inclusive em uma API anterior que ignore a opção. A confirmação de escrita usa a leitura integral. A chave de deduplicação distingue os dois usos.

O [contrato do resumo](../openspec/changes/e06-resumo-versionado/specs/portfolio-api-and-persistence/spec.md) também oferece `GET /api/v1/portfolio/summary` e `GET /api/v1/portfolio/positions?revision=R&size=50`. Para continuar a lista, usar o valor de `nextAfter` em `after` com a mesma revisão. Em 409 descartar as páginas e obter uma revisão válida antes de prosseguir. A assinatura atual evita essas chamadas HTTP adicionais. O servidor lê posições em lotes e pode reaproveitar os lançamentos validados por até cinco minutos na mesma réplica, enquanto a revisão e o instante de publicação forem iguais.

Para desligar o reaproveitamento no servidor, definir `Portfolio__DisableOpeningCache=true` e reiniciar as réplicas. Para reverter só o cliente, retirar `useProjection` e manter a inclusão de evidências. A resposta completa tem o mesmo formato. A redução diz respeito aos documentos retornados pelo Firestore no emulador. A transferência do corpo HTTP completo até o app continua.

## Extrato paginado

O [OpenSpec do extrato](../openspec/changes/e06-extrato-paginado/specs/portfolio-api-and-persistence/spec.md) mantém `GET /api/v1/portfolio/ledger`. A paginação ocorre dentro da API. O Flutter continua solicitando 50 linhas por padrão, com os mesmos parâmetros e escopo de sessão. `cursor` e `queryId` são opacos. Para avançar, enviar o `nextCursor` com os mesmos filtros. Para exportar, enviar apenas `exportQuery` com a identificação da consulta além dos filtros, sem cursor. Um 409 requer reiniciar a consulta.

Os movimentos sem filtros ou apenas com datas podem usar os totais diários da revisão. O app não lê esse campo no Firestore. Busca, renda, direitos, filtros adicionais e CSV seguem a validação integral. A API pode voltar ao caminho integral sem mudar o cliente. O painel preserva a máscara de privacidade e o bloqueio de exportação incompleta.

A [amostra de integração](../test/fixtures/e06/ledger-pages.json) vem do teste HTTP em banco sintético. O teste do Flutter encaminha cursor e exportação pelo adaptador Dio, confere 50 e 11 linhas, total de R$ 1.905,03, mês sem cobertura distinto do zero e os 61 IDs do CSV. Não há alteração visual ou temporizador novo.

## Validação e retorno

Os testes de leitura simulam latência, troca de conta, nova sessão do mesmo titular, alteração de metas, servidor anterior, resposta incompatível, falha e repetição manual. A suíte de integração exercita também a abertura com os corpos sintéticos da API. Seguir os [comandos de validação](../tool/contracts/README.md#verificação-local).

O cliente da E05 continua podendo usar a API nova. O retorno à versão anterior do app restaura as duas consultas independentes, sem mudar o formato de armazenamento. Esta entrega é local. A meta global de redução e a medição de temporizadores continuam pendentes.
