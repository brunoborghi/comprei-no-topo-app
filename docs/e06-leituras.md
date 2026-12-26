# E06 · Leitura de carteira no Flutter

[Contrato](../tool/contracts/README.md) · [OpenSpec](../openspec/changes/e06-leitura-carteira/specs/portfolio-api-and-persistence/spec.md) · [Autoridade da E05](e05-autoridade.md)

## Abertura

As consultas autenticadas pedem `includeIncomeEvidence=true`. O app só aceita evidências com escopo gerencial, revisão do livro idêntica e listas de evidências e contribuições. Dado incompatível ou indisponível não equivale a renda zero. Se ambos os campos da inclusão estiverem ausentes, o app consulta uma vez a rota independente por compatibilidade. Erros de sessão interrompem o fluxo.

Aberturas simultâneas do mesmo titular compartilham a leitura antes de entrar na trava entre abas. A chave incorpora a geração da sessão, a revisão financeira, a revisão de metas, a revisão aguardada, o ciclo de escrita e o tipo da consulta. A confirmação de um comando já detém a trava e tem fluxo separado. A promessa é removida ao terminar, inclusive em falha. A atualização manual seguinte consulta o servidor. Não há cache financeiro novo.

A leitura autenticada da carteira e a consulta legada de evidência dispensam a repetição automática por falhas de rede ou HTTP 5xx. O tratamento de 401 mantém a renovação única da E02. As demais rotas conservam suas políticas. Uma projeção atual com resposta completa de eventos vazia deixa de acionar a reconciliação após carregar um novo ticker. A atualização diária por dados ausentes ou defasados, os intervalos das cotações e o comando manual continuam preservados.

## Validação e retorno

Os testes de leitura simulam latência, troca de conta, nova sessão do mesmo titular, alteração de metas, servidor anterior, resposta incompatível, falha e repetição manual. A suíte de integração exercita também a abertura com os corpos sintéticos da API. Seguir os [comandos de validação](../tool/contracts/README.md#verificação-local).

O cliente da E05 continua podendo usar a API nova. O retorno à versão anterior do app restaura as duas consultas independentes, sem mudar o formato de armazenamento. Esta entrega é local. A meta global de redução e a medição de temporizadores continuam pendentes.
