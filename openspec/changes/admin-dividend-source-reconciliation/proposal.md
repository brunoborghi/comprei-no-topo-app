# Proposal: Conciliação administrativa de proventos por fonte

## Why

O cache compartilhado de proventos hoje chega ao ledger e ao TWR já misturado. Quando a B3 falha, o fallback grava Yahoo sem `paymentDate`, parcelas de `PETR4` colapsam e FIIs como `TRXF11` param no último mês da CVM. A área `/admin` mostra saúde, dumps e snapshots, mas não mostra o que cada fonte devolveu nem o que está gravado. Sem essa leitura, não dá para decidir a correção.

A confiabilidade das fontes em si ainda precisa de refinamento próprio. Esta change cria o instrumento para ver o problema, escolher a fonte e aplicar a janela no cache, sem tratar a correção da coleta B3/Yahoo/CVM como resolvida.

## What Changes

- **Diagnóstico por fonte na área administrativa:** `/admin` passa a consultar, para um ticker, B3, Yahoo, Brapi, CVM (quando couber), o dump overlay e o documento atual do cache, com status, tempo, eventos, cobertura de `paymentDate` e último `exDate`.
- **Prévia do cache antes de gravar:** a consulta não usa o caminho que persiste eventos. A leitura admin do cache ignora o TTL de 24h para mostrar o documento real.
- **Ação em duas etapas:** o admin escolhe a fonte vencedora, vê a prévia do diff e só então confirma. Fonte falha, vazia ou sem eventos não pode vencer.
- **Janela até o presente:** a fonte escolhida substitui o caixa a partir do primeiro `exDate` menos 3 dias até hoje. O histórico anterior, splits e bonificações permanecem. A prévia lista meses que sairiam sem reposição.
- **Sync oficial condicionado:** o próximo `sync-official` pode substituir a escolha do admin somente quando a B3 devolver proventos com `paymentDate`. Falha, vazio ou série sem `paymentDate` preserva o cache conciliado.
- **Recalcular depois da confirmação:** a tela admin dispara `POST /api/v1/portfolio/reconcile` apenas da carteira do admin autenticado. Recalcular as demais carteiras fica para depois.
- **Recalcular sai do gráfico:** o botão deixa o card `Evolução Patrimonial` e entra no menu do usuário (`Conta, Nuvem & Preferências`), distinto de `Forçar sincronização de cotações`.

## Capabilities

### New Capabilities

*(Nenhuma. O comportamento entra em capabilities já existentes.)*

### Modified Capabilities

- `portfolio-api-and-persistence`: a área `/admin` e as rotas `/api/v1/admin/*` passam a diagnosticar proventos por fonte, prever e gravar a janela do cache compartilhado, condicionar o sync oficial à B3 com `paymentDate` e reconciliar só a carteira do admin após a confirmação.
- `portfolio-overview`: o card `Evolução Patrimonial` deixa de hospedar o botão `Recalcular`.
- `shell-and-design-system`: o menu do usuário passa a oferecer `Recalcular carteira` para a sessão autenticada.

## Impact

- **`comprei-no-topo-api`:** rotas admin de diagnóstico, prévia e confirmação; leitura de cache sem TTL de 24h; fetch isolado por fonte sem gravar; merge de janela; invalidação do cache em memória `events:{ticker}`; regra do `sync-official`; contratos `openapi.yaml` e, se o documento de cache ganhar metadados de escolha, `firestore-contract.json`.
- **`comprei-no-topo-app`:** `AdminPanelPage`, drawer `AuthControlSheet`, `portfolio_overview_page.dart` e testes de widget/cubit.
- **Fora desta change:** recuperar a coleta oficial da B3, lote de vários tickers, conciliação de ações EUA/cripto e Recalcular em lote das carteiras dos demais investidores.
