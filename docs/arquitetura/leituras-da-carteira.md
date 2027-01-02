# E06 · Leitura de carteira no Flutter

[Contrato](../../tool/contracts/README.md) · [OpenSpec](../../openspec/changes/archive/2026-12-29-e06-leitura-carteira/specs/portfolio-api-and-persistence/spec.md) · [Autoridade da E05](autoridade-financeira.md)

## Abertura

As consultas autenticadas pedem `includeIncomeEvidence=true`. O app só aceita evidências com escopo gerencial, revisão do livro idêntica e listas de evidências e contribuições. Dado incompatível ou indisponível não equivale a renda zero. Se ambos os campos da inclusão estiverem ausentes, o app consulta uma vez a rota independente por compatibilidade. Erros de sessão interrompem o fluxo.

Aberturas simultâneas do mesmo titular compartilham a leitura antes de entrar na trava entre abas. A chave incorpora a geração da sessão, a revisão financeira, a revisão de metas, a revisão aguardada, o ciclo de escrita e o tipo da consulta. A confirmação de um comando já detém a trava e tem fluxo separado. A promessa é removida ao terminar, inclusive em falha. A atualização manual seguinte consulta o servidor. O cliente não persiste cópias adicionais da carteira.

A leitura autenticada da carteira e a consulta legada de evidência dispensam a repetição automática por falhas de rede ou HTTP 5xx. O tratamento de 401 mantém a renovação única da E02. O item 4 aplica o mesmo limite a cotações, velas e busca de símbolos. Uma projeção atual com resposta completa de eventos vazia deixa de acionar a reconciliação após carregar um novo ticker. A atualização diária por dados ausentes ou defasados, os intervalos das cotações e o comando manual continuam preservados.

## Resumo na abertura autenticada

A assinatura da carteira pede `GET /api/v1/portfolio?includeIncomeEvidence=true&useProjection=true`. A API valida o resumo do titular e a revisão dentro da leitura. O Flutter continua recebendo todas as posições e transações necessárias à tela, inclusive em uma API anterior que ignore a opção. A confirmação de escrita usa a leitura integral. A chave de deduplicação distingue os dois usos.

O [contrato do resumo](../../openspec/changes/archive/2026-12-29-e06-resumo-versionado/specs/portfolio-api-and-persistence/spec.md) também oferece `GET /api/v1/portfolio/summary` e `GET /api/v1/portfolio/positions?revision=R&size=50`. Para continuar a lista, usar o valor de `nextAfter` em `after` com a mesma revisão. Em 409 descartar as páginas e obter uma revisão válida antes de prosseguir. A assinatura atual evita essas chamadas HTTP adicionais. O servidor lê posições em lotes e pode reaproveitar os lançamentos validados por até cinco minutos na mesma réplica, enquanto a revisão e o instante de publicação forem iguais.

Para desligar o reaproveitamento no servidor, definir `Portfolio__DisableOpeningCache=true` e reiniciar as réplicas. Para reverter só o cliente, retirar `useProjection` e manter a inclusão de evidências. A resposta completa tem o mesmo formato. A redução diz respeito aos documentos retornados pelo Firestore no emulador. A transferência do corpo HTTP completo até o app continua.

## Extrato paginado

O [OpenSpec do extrato](../../openspec/changes/archive/2026-12-29-e06-extrato-paginado/specs/portfolio-api-and-persistence/spec.md) mantém `GET /api/v1/portfolio/ledger`. A paginação ocorre dentro da API. O Flutter continua solicitando 50 linhas por padrão, com os mesmos parâmetros e escopo de sessão. `cursor` e `queryId` são opacos. Para avançar, enviar o `nextCursor` com os mesmos filtros. Para exportar, enviar apenas `exportQuery` com a identificação da consulta além dos filtros, sem cursor. Um 409 requer reiniciar a consulta.

Os movimentos sem filtros ou apenas com datas podem usar os totais diários da revisão. O app não lê esse campo no Firestore. Busca, renda, direitos, filtros adicionais e CSV seguem a validação integral. A API pode voltar ao caminho integral sem mudar o cliente. O painel preserva a máscara de privacidade e o bloqueio de exportação incompleta.

A [amostra de integração](../../test/fixtures/e06/ledger-pages.json) vem do teste HTTP em banco sintético. O teste do Flutter encaminha cursor e exportação pelo adaptador Dio, confere 50 e 11 linhas, total de R$ 1.905,03, mês sem cobertura distinto do zero e os 61 IDs do CSV. Não há alteração visual ou temporizador novo.

## Atualização automática

O [OpenSpec da atualização](../../openspec/changes/archive/2026-12-29-e06-atualizacao-automatica/specs/market-refresh/spec.md) cobre carteira e Mercado ao Vivo. O [controle de visibilidade](../../lib/core/widgets/visible_refresh.dart) combina ciclo de vida, aba ativa, rota local e sobreposição do navegador principal. A tela suspende o relógio ao perder visibilidade. Ao voltar, mantém o prazo pendente ou executa uma vez cada trabalho vencido. A ação de pausar gráfico e referências continua independente do pulso da carteira.

- A carteira pede cotações a cada 15 s, com até 25 símbolos por lote. O gráfico e as referências preservam 15 ou 30 s. Cada segundo do contador atualiza apenas o texto. Uma referência nova carrega ao aparecer, desde que a atualização esteja habilitada.
- [MarketReads](../../lib/features/market_news/data/datasources/market_reads.dart) compartilha o GET em andamento por geração, rota, parâmetros e política de cancelamento. O lote preserva a ordem original. O mapa libera a entrada em sucesso ou falha. A próxima tentativa manual pode ir à rede imediatamente. A autenticação mantém a renovação única em 401.
- O BLoC verifica a sessão entre lotes e antes da hidratação enfileirada. A conta seguinte não espera a consulta da anterior. O fluxo de alertas continua vinculado à sessão, com cancelamento no logout. Desde a Onda 3 de `brapi-acompanhamento`, o servidor avalia os alertas, e a cotação não os altera no aparelho.
- Filtros da lista e do extrato aguardam 300 ms. FIIs e busca de símbolos aguardam 350 ms. Uma busca vencida com a tela oculta aguarda a volta. Limpar ou descartar o campo cancela o trabalho pendente. Uma resposta anterior não repõe sugestões já descartadas.

### Como reproduzir

Use o mesmo SDK e as dependências do projeto. Execute os comandos na raiz do Flutter. Os dois últimos usam HTTP na interface de loopback com cotações e velas sintéticas. A execução padrão da suíte usa o adaptador em memória.

```powershell
flutter test --no-pub test/features/market_news/market_concurrency_test.dart test/features/portfolio/presentation/widgets/portfolio_quote_pulse_test.dart test/features/auth/session_alerts_test.dart test/features/dividends/statement_visibility_test.dart
flutter test --no-pub --reporter expanded --dart-define=E06_LOOPBACK=true test/features/market_news/refresh_activity_test.dart
flutter test --no-pub --reporter expanded --concurrency=2 --dart-define=E06_LOOPBACK=true tool/e06/tab_a_test.dart tool/e06/tab_b_test.dart
```

Para reproduzir a referência, use outra pasta com o código de `b3e48a68` e copie somente [o ensaio](../../test/features/market_news/refresh_activity_test.dart) e os executores [A](../../tool/e06/tab_a_test.dart) e [B](../../tool/e06/tab_b_test.dart). Acrescente `--dart-define=E06_BEFORE=true` aos comandos HTTP apenas nessa pasta. Isso reproduz a ligação anterior entre contador e aba e permite registrar as contagens antigas.

Cada linha `E06` mostra mercado, cenário, duração simulada em segundos, GETs de cotações, gráfico e referências, bytes JSON, idade da cotação e da vela em segundos, duração real em ms, processo e instantes de início e fim. O relógio avança com `pump`. O servidor HTTP usa tempo real. As duas abas são processos Flutter independentes com os eventos de visibilidade simulados.

Com um lote e quatro referências, a tela ativa a 15 s manteve 24 GETs por minuto. A aba oculta caiu de 20 para zero e o app em segundo plano de quatro para zero. Ao voltar após um minuto, ocorreram seis GETs, um por consulta vencida. A volta após um segundo não iniciou nenhum. Com duas abas, uma visível, o total caiu de 44 para 24 GETs por minuto. Estes valores excluem a montagem e a atualização manual. A quantidade de lotes e referências varia por carteira e largura.

## Validação e retorno

Os testes de leitura simulam latência, troca de conta, nova sessão do mesmo titular, alteração de metas, servidor anterior, resposta incompatível, falha e repetição manual. A suíte de integração exercita também a abertura com os corpos sintéticos da API. Seguir os [comandos de validação](../../tool/contracts/README.md#verificação-local).

O cliente da E05 continua podendo usar a API nova. O retorno à versão anterior do app restaura as duas consultas independentes, sem mudar o formato de armazenamento. Esta entrega é local. Para reverter só o item 4, use `b3e48a68`. Na conclusão do item 4 a meta global ainda estava em aberto. A validação integrada de 27/12 atingiu a meta nos dois perfis locais. O efeito na fatura continua sem medição.

## Adoção e reversão por titular

A API escolhe o formato em cada leitura da revisão. Sem `ledgerLayout`, cada documento representa um lançamento. Com o valor 1, cada documento contém até 16 lançamentos do mesmo dia em um mapa por ID, com orçamento de 64 KiB. A conversão mantém IDs, datas, campos financeiros, revisão lógica e progresso das importações. O [contrato físico](../../openspec/contracts/firestore-contract.json) continua vedando acesso direto pelo SDK.

Durante a conversão, a carteira fica temporariamente indisponível. A nova publicação invalida a prévia de exclusão, as bases de escrita anteriores, os cursores e a consulta de exportação. Recarregue o livro e reinicie a paginação em caso de conflito. Uma resposta pendente não justifica reenviar o comando financeiro. Consulte o recibo ou o progresso correspondente antes de retomar.

Para validar o aplicativo, use os [testes de integração](../../tool/contracts/README.md#verificação-local) com `ledger-pages.json`, `23-restore-2.json` e `23-restore-4.json` da suíte `Layout` da API. A referência individual é gerada nas suítes `Operations` e `Recovery`. O cliente recebe as mesmas linhas e totais. A reversão física é administrativa e preserva o livro mais recente. Trocar a versão do Flutter não altera os documentos.
