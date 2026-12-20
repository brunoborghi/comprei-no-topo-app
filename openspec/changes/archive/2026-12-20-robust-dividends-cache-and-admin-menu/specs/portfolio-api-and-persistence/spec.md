# Spec Delta

## ADDED Requirements

### Requirement: Cache compartilhado de proventos e busca resiliente em lotes
A API `.NET 10` MUST persistir os eventos corporativos e proventos (dividendos, JCP e rendimentos) na coleção compartilhada `market_corporate_events/{ticker}` no Firestore com validade de 24 horas, filtrar tickers não-listados (`RDB-*`, `PREV-*`, `TESOURO-*`) e executar consultas externas com concorrência controlada para evitar timeouts em carteiras com 30+ ativos. O aplicativo Flutter MUST consultar apenas ativos listados em lotes de até 12 tickers por requisição.

#### Scenario: Carteira com 39 ativos incluindo Renda Fixa, Tesouro e Previdência
- **GIVEN** uma carteira contendo 30 ativos listados (Ações BR, FIIs, Stocks EUA, ETFs) e 9 ativos não-listados (`RDB-NU-*`, `PREV-IFM-B3`, `TESOURO-IPCA45`)
- **WHEN** `DividendsLedgerCubit` solicita proventos à API
- **THEN** apenas os 30 ativos listados são consultados em chunks de até 12 tickers (3 requisições), a API serve tickers já cacheados em `market_corporate_events` instantaneamente e persiste novos tickers obtidos de Dumps/Yahoo/Brapi

### Requirement: Cálculo de proventos pela quantidade histórica na `data-com`
O motor de proventos MUST calcular o valor recebido de cada dividendo, JCP ou rendimento multiplicando o `amountPerShare` pela quantidade do ativo efetivamente detida pelo investidor até a `exDate` (`data-com`), considerando o replay cronológico de compras, vendas, desdobramentos, grupamentos e bonificações até aquela data.

#### Scenario: Ativo comprado após uma `data-com` histórica e ampliado antes de outra
- **GIVEN** uma compra de `100` cotas de `ITUB4` em `2025-03-01` e outra de `50` cotas em `2025-08-01`
- **WHEN** a API retorna proventos com `exDate = 2025-02-01` (`R$ 0,50/ação`), `exDate = 2025-05-01` (`R$ 0,50/ação`) e `exDate = 2025-10-01` (`R$ 0,50/ação`)
- **THEN** o provento de `2025-02-01` é ignorado (`qty = 0`), o de `2025-05-01` gera `R$ 50,00` (`100 × 0,50`) e o de `2025-10-01` gera `R$ 75,00` (`150 × 0,50`)

### Requirement: Área Administrativa segregada em item próprio de menu (`/admin`)
O aplicativo Flutter MUST segregar a `Central de Dumps (.jsonl.zip)` e o controle de snapshots globais em uma rota e item de menu dedicado **`Administração`** (`/admin`), visível exclusivamente para usuários com `isAdmin == true`, removendo esses controles da tela pública de Notícias e Macro.

#### Scenario: Navegação para usuário administrador vs investidor padrão
- **GIVEN** um usuário autenticado no aplicativo
- **WHEN** `authState.isAdmin == true`
- **THEN** o menu lateral (desktop) e o menu "Mais" (mobile) exibem o item `Administração` apontando para `/admin` com a `Central de Dumps`, enquanto a tela `Notícias e Focus BCB` não exibe abas administrativas; quando `authState.isAdmin == false`, o item `Administração` não aparece no menu e `/admin` exibe aviso de acesso restrito
