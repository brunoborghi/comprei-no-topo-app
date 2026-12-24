# Tasks: Conciliação administrativa de proventos por fonte

## 1. Diagnóstico admin por fonte, sem gravar cache

- [x] 1.1 Expor leitura admin do documento `market/shared/corporateEvents/{ticker}` sem TTL de 24h e verificar com teste que um cache com `updatedAt` antigo ainda retorna os eventos e `updatedAt`.
- [x] 1.2 Implementar probes independentes de B3, Yahoo, Brapi e CVM (esta só para FII listado) com status, tempo, contagem, cobertura de `paymentDate` e último `exDate`, sem chamar o caminho que persiste eventos; verificar com testes em que timeout da B3 volta como falha e a consulta não grava o cache.
- [x] 1.3 Publicar `GET /api/v1/admin/market/dividends/{ticker}/sources` sob `AdminInvestor` e verificar com teste que `isAdmin: false` recebe `403` e que o admin recebe fontes, dump overlay e cache lado a lado.
- [x] 1.4 Atualizar `openspec/contracts/openapi.yaml` com a rota de diagnóstico e verificar que o contrato descreve o payload por fonte e o `403`.

## 2. Prévia, confirmação da janela e sync oficial condicionado

- [x] 2.1 Implementar a prévia da fonte escolhida com janela do primeiro `exDate` menos 3 dias até hoje, preservando histórico anterior, splits e bonificações; verificar com teste de `TRXF11` em que CVM até setembro lista outubro–dezembro como saída sem reposição e o cache não muda.
- [x] 2.2 Gravar só após confirmação, persistir `chosenSource`/`chosenBy`/`chosenAt`, recusar fonte vazia e avisar se o merge passar de 250 eventos; verificar com teste de `PETR4` em que o passado permanece e o documento registra o admin.
- [x] 2.3 Invalidar o cache em memória `events:{ticker}|*` após a gravação e verificar com teste que a leitura seguinte usa a série recém-gravada.
- [x] 2.4 Alterar `sync-official` para substituir a janela só quando a B3 devolver proventos com `paymentDate`; verificar com testes em que B3 falha preserva a escolha do admin e B3 com `paymentDate` atualiza a janela até hoje.
- [x] 2.5 Publicar `POST` de preview e confirm, atualizar OpenAPI e `firestore-contract.json` com os metadados de escolha, e verificar `dotnet build` + `dotnet vstest` 100% verdes na API.

## 3. Tela `/admin` de conciliação

- [x] 3.1 Incluir em `/admin` a consulta de um ticker com tabela de fontes, cache e eventos lado a lado; verificar com teste de widget em que B3 timeout aparece com o tempo e Yahoo sem `paymentDate` fica visível.
- [x] 3.2 Encadear escolha da fonte, prévia do diff e confirmação explícita; verificar com teste de widget em que a prévia não grava e a confirmação chama o endpoint de confirm.
- [x] 3.3 Após confirmar, disparar o reconcile só da carteira do admin e verificar com teste que o fluxo chama `POST /api/v1/portfolio/reconcile` uma vez para a sessão admin.
- [x] 3.4 Garantir que investidor sem `isAdmin` continua vendo o aviso de acesso restrito em `/admin`; verificar com teste de widget.

## 4. Recalcular carteira no menu do usuário

- [x] 4.1 Remover o botão `Recalcular` do card `Evolução Patrimonial` e verificar com teste de widget que desktop e mobile não mostram esse botão no gráfico, mantendo `Rebalancear` e as abas `Patrimônio` / `Retorno %`.
- [x] 4.2 Adicionar `Recalcular carteira` em `AuthControlSheet`, distinto de `Forçar sincronização de cotações`, e verificar com teste de widget que a ação dispara `PortfolioReconcileRequested`.
- [x] 4.3 Verificar no fluxo mobile `Mais` → `Conta e Nuvem` que `Recalcular carteira` fica visível e acionável.

## 5. Contratos cruzados e qualidade

- [x] 5.1 Executar `flutter analyze --no-pub` + `flutter test --no-pub` no app com 100% verde e 0 issues, cobrindo `/admin`, menu do usuário e Visão Geral.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Refinar em change própria a confiabilidade das fontes (B3, Yahoo `paymentDate`, atraso CVM) depois que o diagnóstico administrativo estiver disponível.
- Evoluir depois o Recalcular em lote das demais carteiras e a conciliação de tickers fora da B3.
