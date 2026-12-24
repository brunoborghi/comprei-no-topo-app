# portfolio-api-and-persistence Specification

## Purpose

Define a arquitetura em camadas da API `.NET 10`, a persistência server-side da carteira do investidor no Firestore nomeado (`/api/v1/portfolio/*`), a segregação entre dados compartilhados de sistema/mercado e dados privados do investidor, e o controle de acesso RBAC (`investor` vs `admin`).

## Requirements

### Requirement: Endpoints versionados semanticamente com compatibilidade retroativa
A API `.NET 10` MUST expor suas rotas agrupadas semanticamente sob `/api/v1/` (`health`, `auth`, `oauth`, `market`, `intelligence`, `portfolio`, `ai`, `admin`) e MUST manter aliases retrocompatíveis `/api/*` para os endpoints legados de saúde, autenticação, mercado e IA durante a transição dos clientes.

#### Scenario: Consulta via rota semântica v1 e alias legado
- **GIVEN** um investidor autenticado com Bearer JWT válido
- **WHEN** o cliente consulta `GET /api/v1/health` ou `GET /api/health` e `GET /api/v1/market/quotes` ou `GET /api/market/quotes`
- **THEN** ambos os caminhos retornam `200 OK` com payload compatível com `openspec/contracts/openapi.yaml`

#### Scenario: Isolamento de rotas de domínio na documentação OpenAPI
- **GIVEN** a API `.NET 10` em execução
- **WHEN** o documento `/openapi/v1.json` ou o sandbox `/scalar` é acessado
- **THEN** as rotas aparecem organizadas por domínio semântico (`Sistema`, `Autenticação`, `Mercado`, `Inteligência`, `Carteira`, `IA`, `Administração`)

### Requirement: Persistência server-side da carteira no Firestore nomeado
A API `.NET 10` MUST persistir e consultar os dados privados da carteira (`/users/{uid}/*`) exclusivamente no banco Firestore nomeado definido em `openspec/contracts/firestore-contract.json`, impondo isolamento estrito por `uid` do token autenticado (`ownerId == uid`).

#### Scenario: Leitura do snapshot consolidado da carteira
- **GIVEN** um investidor autenticado com transações e ativos persistidos em `/users/{uid}`
- **WHEN** o cliente chama `GET /api/v1/portfolio`
- **THEN** a API retorna `200 OK` com ativos, transações, produtos customizados, alertas, overrides e metas pertencentes exclusivamente ao `uid` do token

#### Scenario: Registro de transação e reconsolidação de posição
- **GIVEN** um investidor autenticado enviando uma transação válida (Compra, Venda, Aporte, Retirada, Dividendo, Rendimento, JCP ou Taxa/Corretagem)
- **WHEN** o cliente chama `POST /api/v1/portfolio/transactions`
- **THEN** a API persiste a transação com `ownerId == uid`, reconsolida quantidade, preço médio e saldo investido do ativo correspondente e retorna `201 Created`

#### Scenario: Remoção de transação e reconsolidação
- **GIVEN** uma transação existente pertencente ao `uid` autenticado
- **WHEN** o cliente chama `DELETE /api/v1/portfolio/transactions/{id}`
- **THEN** a API remove a transação, reconsolida os ativos afetados e retorna `200 OK` com o resumo atualizado

#### Scenario: Atualização de metas de alocação por classe
- **GIVEN** um investidor autenticado enviando um mapa de metas percentuais por `AssetClass`
- **WHEN** o cliente chama `PUT /api/v1/portfolio/targets`
- **THEN** a API valida o intervalo numérico, persiste `classTargets` em `/users/{uid}` e retorna `200 OK`

### Requirement: Importação, exportação e limpeza segura da carteira via API
A API `.NET 10` MUST fornecer operações server-side para importar transações com deduplicação, exportar a carteira em formato canônico (JSON ou CSV) e zerar a carteira do investidor mediante confirmação explícita retornando backup prévio.

#### Scenario: Importação em lote com deduplicação
- **GIVEN** um lote de transações contendo itens novos e itens já existentes na carteira do investidor
- **WHEN** o cliente chama `POST /api/v1/portfolio/import`
- **THEN** a API descarta duplicatas determinísticas, persiste apenas as transações inéditas, reconsolida os ativos e retorna contagens de importados e ignorados

#### Scenario: Exportação canônica da carteira
- **GIVEN** um investidor autenticado com dados na carteira
- **WHEN** o cliente chama `GET /api/v1/portfolio/export?format=json` ou `format=csv`
- **THEN** a API retorna o snapshot completo da carteira no formato solicitado pronto para backup ou reimportação

#### Scenario: Limpeza segura da carteira com backup prévio
- **GIVEN** um investidor autenticado chamando `POST /api/v1/portfolio/reset` com `confirmPhrase: "ZERAR"`
- **WHEN** a requisição é processada
- **THEN** a API captura o snapshot completo de backup, remove todas as coleções da carteira do usuário (`assets`, `transactions`, `customProducts`, `corporateEventOverrides`) e retorna `200 OK` contendo o backup gerado e a contagem de registros removidos

#### Scenario: Recusa de limpeza sem frase de confirmação válida
- **GIVEN** uma chamada a `POST /api/v1/portfolio/reset` com `confirmPhrase` ausente ou diferente de `"ZERAR"`
- **WHEN** a requisição é validada
- **THEN** a API retorna `400 Bad Request` e nenhum dado da carteira é removido

### Requirement: Segregação entre dados compartilhados de sistema/mercado e dados privados do usuário
O sistema MUST armazenar dados públicos compartilhados de sistema e mercado nas coleções globais (`/system/config`, `/market/snapshots/{snapshotKey}`, `/market/catalog/{ticker}`, `/market/financials/{ticker}`), mantendo `/users/{uid}/*` estritamente restrito aos dados pessoais da carteira do investidor.

#### Scenario: Leitura de snapshots globais compartilhados por qualquer investidor autenticado
- **GIVEN** snapshots de mercado (`macro`, `treasury`, `investor_flow`) persistidos em `/market/snapshots/{snapshotKey}`
- **WHEN** qualquer investidor autenticado consulta `GET /api/v1/intelligence/macro`, `treasury` ou `investor-flow`
- **THEN** a API serve os dados compartilhados sem duplicar documentos dentro de `/users/{uid}`

#### Scenario: Bloqueio de escrita direta do cliente em coleções globais
- **GIVEN** as regras de segurança do Firestore para `/market/**` e `/system/**`
- **WHEN** um cliente autenticado tenta gravar diretamente nessas coleções via SDK cliente
- **THEN** a escrita é negada, permitindo alterações apenas por meio da API `.NET 10`

### Requirement: Controle de acesso RBAC para administração de dados de mercado
A API `.NET 10` MUST distinguir as roles `investor` e `admin`, expondo `roles` e `isAdmin` em `GET /api/v1/auth/me` e restringindo toda operação de inserção/atualização de dados compartilhados de mercado (`/api/v1/admin/*` e rota legada `POST /api/market/dumps/ingest`) exclusivamente a usuários com role `admin`.

#### Scenario: Investidor comum tenta ingerir dump ou atualizar dados compartilhados
- **GIVEN** um investidor autenticado cujo e-mail não consta em `ADMIN_EMAILS` nem possui claim `role: admin`
- **WHEN** ele chama `POST /api/v1/admin/market/dumps/ingest`, `POST /api/v1/admin/market/snapshots/refresh` ou `POST /api/market/dumps/ingest`
- **THEN** a API rejeita a requisição com `403 Forbidden`

#### Scenario: Administrador autenticado insere dados compartilhados de mercado
- **GIVEN** um usuário autenticado cujo e-mail consta em `ADMIN_EMAILS` (ou possui claim `role: admin`)
- **WHEN** ele consulta `GET /api/v1/auth/me` e executa `POST /api/v1/admin/market/dumps/ingest` ou `POST /api/v1/admin/market/snapshots/refresh`
- **THEN** `/api/v1/auth/me` retorna `isAdmin: true` com `roles` contendo `"admin"` e a operação administrativa persiste os dados compartilhados no escopo global `/market/*` com status `200 OK`

### Requirement: Sincronização da carteira Flutter via API .NET 10
O aplicativo Flutter MUST utilizar os endpoints `/api/v1/portfolio/*` como fonte primária para carregar, registrar transações, atualizar metas, importar e zerar a carteira do investidor autenticado, sem re-injetar dados de demonstração quando a carteira real estiver vazia.

#### Scenario: Carregamento inicial de carteira real vazia
- **GIVEN** um investidor autenticado cuja carteira em `/api/v1/portfolio` não possui ativos nem transações
- **WHEN** o aplicativo inicializa o estado da carteira
- **THEN** a carteira permanece vazia (zero ativos demo injetados) e exibe ações claras para importar extrato real ou lançar a primeira transação

#### Scenario: Importação em lote via API com deduplicação
- **GIVEN** um investidor que carregou um arquivo CSV, XLSX ou JSON com transações válidas
- **WHEN** o investidor confirma a importação no aplicativo
- **THEN** o app envia as transações para `POST /api/v1/portfolio/import`, recarrega o snapshot consolidado e exibe a contagem de itens importados e duplicatas ignoradas

### Requirement: Fluxo seguro de limpeza da carteira ("Zerar Carteira") no Flutter
O aplicativo Flutter MUST disponibilizar na interface um fluxo explícito para zerar a carteira do investidor exigindo a digitação da frase `"ZERAR"`, chamando `POST /api/v1/portfolio/reset`, disponibilizando o backup JSON retornado pela API e atualizando a UI para estado vazio real.

#### Scenario: Confirmação e limpeza completa com backup
- **GIVEN** um investidor autenticado na folha de Importar/Exportar ou Gestão de Dados
- **WHEN** ele aciona "Zerar Carteira", digita exatamente `"ZERAR"` e confirma
- **THEN** o app chama `POST /api/v1/portfolio/reset`, oferece o download/compartilhamento do backup JSON retornado e limpa imediatamente os ativos e transações em memória e cache local

#### Scenario: Bloqueio de confirmação com frase inválida
- **GIVEN** o modal/sheet de confirmação de "Zerar Carteira" aberto
- **WHEN** o texto digitado é diferente de `"ZERAR"`
- **THEN** o botão de confirmação permanece desabilitado e nenhuma chamada de reset é enviada à API

### Requirement: Visibilidade condicional da área administrativa por role admin no Flutter
O aplicativo Flutter MUST interpretar `roles` e `isAdmin` retornados por `GET /api/v1/auth/me` e exibir os controles administrativos de dados compartilhados de mercado (ingestão de dumps e refresh de snapshots globais) exclusivamente quando `isAdmin == true`.

#### Scenario: Investidor comum não vê controles administrativos
- **GIVEN** uma sessão autenticada onde `GET /api/v1/auth/me` retorna `isAdmin: false`
- **WHEN** o usuário navega pelas telas de Mercado, Inteligência e Configurações
- **THEN** nenhum botão de ingestão de dumps ou refresh administrativo de snapshots globais é exibido

#### Scenario: Administrador acessa controles de dados compartilhados
- **GIVEN** uma sessão autenticada onde `GET /api/v1/auth/me` retorna `isAdmin: true`
- **WHEN** o administrador acessa a seção de Dados de Mercado
- **THEN** a interface exibe os controles administrativos conectados a `POST /api/v1/admin/market/dumps/ingest`, `POST /api/v1/admin/market/snapshots/refresh` e `GET /api/v1/admin/system/status`

### Requirement: Importação exclusiva de movimentações (posições e proventos derivados pela plataforma)
O pipeline de importação MUST aceitar exclusivamente registros de movimentações (compras, vendas, conversões e eventos corporativos). Posições consolidadas e proventos SHALL NOT ser importados de arquivos externos, sendo sempre calculados pela plataforma com base nas movimentações e nas informações de mercado.

#### Scenario: Arquivo consolidado contendo coluna `tipo_registro`
- **GIVEN** um arquivo CSV consolidado (ex.: `carteira_investidor10_completa.csv`) contendo linhas com `tipo_registro` igual a `movimentacao`, `posicao`, `provento`, `meta_classe`, `meta_carteira` e `provento_mensal`
- **WHEN** o preset processa o arquivo
- **THEN** apenas as linhas com `tipo_registro = movimentacao` são extraídas para o lote de importação e todos os demais tipos de registro são ignorados

#### Scenario: Arquivo exclusivo de posições ou proventos
- **GIVEN** um arquivo CSV contendo apenas cabeçalhos de posições (`preco_medio`, `saldo`, `sinal_compra`) ou proventos (`data_com`, `data_pagamento`, `valor_liquido`) sem coluna de movimentação (`tipo_operacao`)
- **WHEN** o usuário tenta selecionar o arquivo para importação
- **THEN** o importador recusa o arquivo e exibe uma mensagem clara informando que apenas movimentações são importadas e que posições e proventos são calculados automaticamente pela plataforma

### Requirement: Importação universal de CSV/XLSX em 2 níveis (Presets plugáveis + IA)
O aplicativo Flutter MUST suportar importação de qualquer arquivo CSV ou XLSX de corretoras ou consolidadores, aplicando primeiro um registry extensível de detectores determinísticos (como Investidor10) quando o cabeçalho for reconhecido (incluindo remoção de BOM UTF-8) e acionando automaticamente o mapeamento via IA (`/api/v1/ai/analyze-import`) com fallback heurístico local para qualquer outro layout.

#### Scenario: CSV com formato conhecido no registry de presets
- **GIVEN** um arquivo CSV em UTF-8 (com ou sem BOM) contendo o cabeçalho reconhecido por um preset registrado (ex.: Investidor10 com `id_movimentacao`, `data`, `ticker`, `classe_ativo`, `tipo_operacao`, `efeito_na_quantidade`, `quantidade`, `moeda`)
- **WHEN** o usuário seleciona o arquivo para importação
- **THEN** o detector determinístico mapeia todas as colunas sem acionar a IA, utilizando `quantidade` com precisão fracionária completa (ignorando `quantidade_exibida_investidor10`), preservando `externalId`, moeda (`BRL`/`USD`), `vencimento` do Tesouro, normalização de classe e curva de Renda Fixa

#### Scenario: CSV ou XLSX de corretora desconhecida
- **GIVEN** um arquivo CSV ou XLSX cujo cabeçalho não corresponde a nenhum preset determinístico registrado
- **WHEN** o usuário seleciona o arquivo para importação
- **THEN** o aplicativo envia a amostra de colunas para `/api/v1/ai/analyze-import` (com fallback heurístico local em caso de indisponibilidade) e gera o mesmo lote canônico para revisão e importação

### Requirement: Persistência em lote (batch) sem truncamento de transações
O aplicativo Flutter e a API `.NET 10` MUST importar grandes históricos de movimentações em lotes chunked via `POST /api/v1/portfolio/import` sem truncar a leitura da carteira em 250 transações e sem exceder o rate limit por requisições 1 a 1.

#### Scenario: Importação de histórico superior a 1.000 movimentações
- **GIVEN** um arquivo com 1.682 transações válidas
- **WHEN** o usuário confirma a importação
- **THEN** o aplicativo envia as transações em chunks de até 400 itens para `POST /api/v1/portfolio/import`, a API lê integralmente o histórico existente, consolida todas as posições e conclui sem erro `429` nem truncamento

### Requirement: Deduplicação segura com `externalId`, multi-moeda (`BRL`/`USD`), conversões e eventos corporativos
O motor de consolidação e importação MUST preservar ordens idênticas executadas no mesmo dia quando diferenciadas por `externalId`, respeitar a moeda original (`BRL`/`USD`), normalizar aliases de classe de ativo, interpretar conversões de ticker via `efeito_na_quantidade`, evitar saldo negativo em resgates de Renda Fixa com rendimento e aplicar splits, grupamentos e bonificações sem descartar linhas com `totalBrl == 0`.

#### Scenario: Duas compras idênticas no mesmo pregão com `externalId` distintos
- **GIVEN** duas compras do mesmo ativo, mesma data, mesma quantidade e mesmo preço com `externalId` diferentes (`inv10:8` e `inv10:11`)
- **WHEN** o lote é importado e reimportado
- **THEN** na primeira importação ambas são gravadas (somando as quantidades corretamente) e na reimportação do mesmo arquivo ambas são ignoradas como duplicatas

#### Scenario: Importação de ativo em dólar (`USD`) e aliases de classe
- **GIVEN** transações contendo `moeda = USD` (ex.: `NVDA`, `REITs`, `ETFs Internacionais`), `classe_ativo = Tesouro Direto` e `classe_ativo = Outros`
- **WHEN** a importação é consolidada
- **THEN** os ativos em dólar mantêm `currency = USD`, `Tesouro Direto` é normalizado para `Tesouro`, `REITs` para `Stocks EUA` (em `USD`) e `Outros` para `Previdência / Outros`

#### Scenario: Conversão de ticker ou incorporação (`tipo_operacao = Conversão`)
- **GIVEN** um par de lançamentos de `Conversão` onde o ticker antigo possui `efeito_na_quantidade = Saída` e o novo ticker possui `efeito_na_quantidade = Entrada`
- **WHEN** o preset mapeia e o motor consolida as movimentações
- **THEN** a linha de `Saída` é tratada como baixa (`Venda`) encerrando/reduzindo o ativo antigo e a linha de `Entrada` é tratada como aquisição (`Compra`) no novo ativo

#### Scenario: Replay de desdobramento, grupamento ou bonificação com valor zero
- **GIVEN** uma posição consolidada seguida cronologicamente por um evento corporativo (`Desdobramento`, `Grupamento` ou `Bonificação`) com `totalBrl == 0` e `fator_multiplicador` válido (`> 1` em desdobramentos ou `0 < fator < 1` em grupamentos) ou `quantidade` adicional/retirada
- **WHEN** o motor consolida as posições
- **THEN** o evento não é descartado, a quantidade é ajustada corretamente pelo fator multiplicador (ou delta de quantidade em fallback) e o custo investido (`investedBrl`) permanece preservado ajustando proporcionalmente o preço médio

#### Scenario: Resgate de Renda Fixa contendo rendimento acumulado
- **GIVEN** um ativo de Renda Fixa onde os aportes foram registrados com `quantidade = valor em R$` e `preco_unitario = 1`, seguido de um resgate cujo valor em R$ inclui rendimentos e excede o principal aplicado
- **WHEN** o motor consolida a posição
- **THEN** a quantidade consolidada é limitada a no mínimo `0` (sem gerar posição negativa) e o custo investido é zerado proporcionalmente ao encerramento da posição

### Requirement: Rentabilidade de Renda Fixa por curva contratada e PU de mercado secundário do Tesouro Direto
A API `.NET 10` MUST persistir e hidratar `yieldCurve` nas transações e ativos do Firestore, calcular a rentabilidade composta diária (base `252` dias úteis/ano) para ativos de `Renda Fixa` conforme a curva cadastrada (`pct_cdi`, `ipca_plus`, `cdi_plus`, `prefixado`), e aplicar o preço unitário (PU) de mercado secundário para títulos do `Tesouro`.

#### Scenario: Caixinha Nubank com curva `120% CDI`
- **GIVEN** um ativo de `Renda Fixa` (`RDB-NU-TURBOUV`) com `yieldCurve = { curveType: "pct_cdi", rateValue: 120 }` e aportes realizados em datas anteriores
- **WHEN** o motor consolida a carteira
- **THEN** o `yieldCurve` permanece persistido no Firestore e o `balanceBrl` reflete o principal ajustado pela rentabilidade composta acumulada de `120%` do CDI de referência no período (maior que o `investedBrl`)

#### Scenario: Título do Tesouro Direto com PU de mercado secundário
- **GIVEN** uma posição consolidada de `TESOURO-IPCA45` com quantidade `11.87` títulos
- **WHEN** o motor consolida ou reconcilia a carteira com a taxa/PU do mercado secundário disponível
- **THEN** `currentPrice` é atualizado com o PU de mercado secundário vigente e `balanceBrl` reflete `quantidade × PU`

### Requirement: Consolidação fiel de Previdência Privada e ativos sem cotação em bolsa
O motor de consolidação MUST NOT congelar o preço atual de ativos de `Previdência / Outros` no valor unitário do primeiro aporte histórico. Na ausência de saldo manual informado, `balanceBrl` MUST ser igual ao capital líquido aplicado (`investedBrl`), e quando o investidor informar o saldo atual via `PUT /api/v1/portfolio/assets/{ticker}/valuation`, esse valor MUST ser preservado nas consolidações subsequentes.

#### Scenario: 76 aportes mensais de Previdência Privada (`PREV-IFM-B3`)
- **GIVEN** 76 aportes mensais de `PREV-IFM-B3` (2020–2026) com `quantidade = 1` por aporte e soma total de `R$ 63.007,54`
- **WHEN** o motor consolida a posição sem saldo manual prévio
- **THEN** `investedBrl` é `R$ 63.007,54` e `balanceBrl` é `R$ 63.007,54` (jamais `76 × valor_do_primeiro_aporte`)

#### Scenario: Atualização manual de saldo atual da Previdência Privada
- **GIVEN** a posição consolidada `PREV-IFM-B3` com `investedBrl = R$ 63.007,54`
- **WHEN** o investidor atualiza o saldo atual para `R$ 82.058,66` via `PUT /api/v1/portfolio/assets/PREV-IFM-B3/valuation`
- **THEN** o ativo passa a refletir `balanceBrl = R$ 82.058,66` e mantém o valor atualizado após novas leituras e consolidações

### Requirement: Posição consolidada materializada e série histórica mensal real desde a 1ª movimentação
A API `.NET 10` MUST materializar o resumo consolidado da carteira (incluindo a curva mensal de patrimônio e capital aplicado desde o mês da primeira movimentação cadastrada até o mês atual) sempre que uma movimentação for adicionada, importada, excluída ou reconciliada (`POST /api/v1/portfolio/reconcile`), e o aplicativo Flutter MUST renderizar o gráfico de Evolução Patrimonial usando essa série real com seletores de horizonte até `Tudo`.

#### Scenario: Carteira com movimentações desde 2020
- **GIVEN** um histórico de movimentações iniciando em `2020-04-01` até `2026-12-18`
- **WHEN** a API consolida e materializa o resumo em `users/{uid}/consolidated/summary` e o usuário abre a Visão Geral no Flutter
- **THEN** a série histórica contém pontos mensais reais a partir de `2020-04` (não limitada a 2024) e o seletor `Tudo` exibe integralmente a evolução de 2020 até o mês atual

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
O aplicativo Flutter MUST segregar a `Central de Dumps (.jsonl.zip)`, o controle de snapshots globais e a conciliação de proventos por fonte em uma rota e item de menu dedicado **`Administração`** (`/admin`), visível exclusivamente para usuários com `isAdmin == true`, removendo esses controles da tela pública de Notícias e Macro.

#### Scenario: Navegação para usuário administrador vs investidor padrão
- **GIVEN** um usuário autenticado no aplicativo
- **WHEN** `authState.isAdmin == true`
- **THEN** o menu lateral (desktop) e o menu "Mais" (mobile) exibem o item `Administração` apontando para `/admin` com a `Central de Dumps` e a conciliação de proventos por fonte, enquanto a tela `Notícias e Focus BCB` não exibe abas administrativas; quando `authState.isAdmin == false`, o item `Administração` não aparece no menu e `/admin` exibe aviso de acesso restrito

### Requirement: Atualização automática de cotações ao vivo e exibição de rentabilidade acumulada
O aplicativo Flutter MUST disparar automaticamente a busca de cotações ao vivo (`PortfolioLiveQuotesRequested`) ao carregar uma carteira com ativos listados, calcular `personalReturnPct` na desserialização do snapshot da API e exibir a rentabilidade acumulada real em cada linha de ativo (não `0,00%` congelado). A API `.NET 10` MUST aplicar cotações ao vivo de mercado aos ativos listados durante `POST /api/v1/portfolio/reconcile`.

#### Scenario: Carregamento inicial da carteira com ações, FIIs, BDRs, Stocks e Cripto
- **GIVEN** uma carteira carregada via `GET /api/v1/portfolio` contendo ativos listados (ex.: `B3SA3`, `VGIP11`, `ROXO34`, `BTC`)
- **WHEN** `PortfolioBloc` recebe o snapshot inicial
- **THEN** o `PortfolioBloc` dispara automaticamente a atualização de cotações ao vivo filtrando ativos não-listados, atualiza `currentPrice`, `balanceBrl` e `personalReturnPct` e exibe a rentabilidade real em cada linha de ativo

### Requirement: Classes de ativo dedicadas para `BDRs` e `Cripto` com conversão cambial
O aplicativo Flutter MUST separar `BDRs` (`AssetClass.bdrs`) de `Ações BR` e `Cripto` (`AssetClass.cripto`) de `Previdência / Outros`, exibindo grupos distintos na carteira e calculando a rentabilidade de `Cripto` em `BRL` (convertendo cotações em `USD` pela taxa `USDBRL=X` quando o ativo estiver cadastrado em `BRL`).

#### Scenario: Classificação e cotação de `ROXO34` (BDR) e `BTC` (Cripto em BRL)
- **GIVEN** uma carteira contendo `ROXO34` (`classe_ativo = BDRs`) e `BTC` (`classe_ativo = Cripto`, `moeda = BRL`, `investedBrl = 101.11`)
- **WHEN** a carteira é carregada e atualizada com cotação ao vivo de `BTC` (`USD`) e `USDBRL=X`
- **THEN** `ROXO34` aparece no grupo `BDRs`, `BTC` aparece no grupo `Cripto` e o `balanceBrl` de `BTC` é calculado em reais refletindo sua rentabilidade real (não `0,00%`)

### Requirement: Edição de curva de juros e saldo atual para Previdência e Renda Fixa
O aplicativo Flutter MUST disponibilizar no Raio-X de ativos de `Previdência / Outros`, `Renda Fixa` e `Tesouro` uma ação para configurar a curva de juros anual (`% CDI`, `IPCA +`, `Prefixado`, `CDI +`) ou o saldo manual atual, persistindo via `PUT /api/v1/portfolio/assets/{ticker}/valuation` e recalculando a consolidação imediatamente.

#### Scenario: Configuração de curva anual ou saldo atual em `PREV-IFM-B3`
- **GIVEN** o ativo `PREV-IFM-B3` (`Previdência / Outros`) selecionado no Raio-X
- **WHEN** o usuário configura uma curva anual (ex.: `Prefixado 12% a.a.` ou `100% CDI`) ou informa o saldo atual (`R$ 82.058,66`) e salva
- **THEN** o aplicativo envia `PUT /api/v1/portfolio/assets/PREV-IFM-B3/valuation`, a API persiste e reconsolida o ativo com a curva/saldo configurado e atualiza a carteira na tela

### Requirement: Exibição de logos oficiais dos ativos no Mercado ao Vivo
A tela `Mercado ao Vivo` MUST exibir o componente `CntAssetLogo` ao lado do ticker no cabeçalho do ativo selecionado e nos cartões/lista de ativos monitorados.

#### Scenario: Visualização de ativo no Mercado ao Vivo
- **GIVEN** o usuário na tela `Mercado ao Vivo` com um ativo selecionado (ex.: `PETR4` ou `AAPL`)
- **WHEN** a interface renderiza o cabeçalho e a lista de ativos
- **THEN** o `CntAssetLogo` correspondente ao ticker é exibido com fallback elegante quando o logo não estiver disponível

### Requirement: Identidade canônica de provento multi-fonte
A API `.NET 10` MUST consolidar dividendos, JCP e rendimentos de FIIs provenientes de B3, Yahoo, Brapi e CVM em um único fato econômico por `ticker`, tipo, competência mensal e valor por cota. Eventos do mesmo pagamento MUST NOT permanecer duplicados só porque a `exDate` ou a fonte diferem em um dia ou um mês.

#### Scenario: FII com rendimento mensal publicado por B3 e CVM
- **GIVEN** `HGRU11` com rendimento de competência `2026-06` presente na B3 com `exDate` de fim de mês e na CVM com `exDate` de referência deslocada
- **WHEN** a API sincroniza ou consulta os eventos corporativos do ticker
- **THEN** o cache `market_corporate_events/HGRU11` contém um único evento daquela competência, com a fonte oficial B3 prevalecendo quando disponível

#### Scenario: Duas fontes com a mesma exDate e valores arredondados diferentes
- **GIVEN** o mesmo dividendo de `PETR4` retornado pela B3 e pelo Yahoo com `amountPerShare` diferindo apenas no arredondamento
- **WHEN** o merge de eventos é persistido
- **THEN** um único evento é mantido e o valor por cota da B3 é o utilizado no cálculo

### Requirement: Ledger e TWR consomem a mesma série deduplicada de proventos
O motor de consolidação MUST usar a série canônica de proventos, já deduplicada por competência, tanto no ledger `dividendsSummary` quanto no cálculo de `totalDividendsBrl` e `profitabilityPct` de cada ativo listado e de cada classe listada.

#### Scenario: Rendimento de FII duplicado nas fontes não infla TWR nem ledger
- **GIVEN** `VISC11` com dois eventos brutos da mesma competência mensal e posição histórica de `360` cotas
- **WHEN** a carteira é reconciliada
- **THEN** o ledger registra um único pagamento daquela competência e o TWR do ativo e da classe `FIIs` incorpora esse rendimento uma única vez

### Requirement: Status Pago e A Receber preservado no resumo consolidado
O resumo `dividendsSummary.entries` MUST expor `status` `Pago` quando a data de pagamento for menor ou igual à data de corte e `A Receber` quando a data de pagamento for posterior. Totais de renda recebida MUST NOT incluir lançamentos `A Receber`.

#### Scenario: Dividendo de PETR4 com pagamento futuro
- **GIVEN** um evento de `PETR4` com `paymentDate` posterior à data de reconciliação e quantidade histórica elegível
- **WHEN** o BFF materializa `consolidated/summary`
- **THEN** o lançamento aparece com `status = A Receber`, entra em `upcomingTotalBrl` e fica de fora dos totais de renda já recebida

### Requirement: Paridade de Rentabilidade das classes listadas após reconciliação
Após `POST /api/v1/portfolio/reconcile`, `classSummaries[].profitabilityPct` das classes listadas (`FIIs`, `Ações BR`, `Stocks EUA`, `BDRs`, `Cripto`) MUST refletir o TWR da classe com proventos canônicos, fechamentos mensais e, quando aplicável, PTAX. A `variationPct` da classe permanece o retorno simples sobre o custo remanescente.

#### Scenario: Classe FIIs da carteira real após correção de proventos
- **GIVEN** a carteira real com posições de FIIs e série canônica de rendimentos mensais sem duplicata
- **WHEN** a API reconcilia a carteira
- **THEN** `classSummaries` de `FIIs` expõe `variationPct` próxima da variação de preço sobre o custo e `profitabilityPct` distinta, alinhada ao TWR da classe e sem o salto causado por rendimento contado duas vezes

### Requirement: Notícias paginadas no endpoint de mercado
`GET /api/market/news` e o alias `/api/v1/market/news` MUST aceitar `page` e `limit` além de `tickers`. A resposta MUST incluir `items`, `page`, `limit`, `total`, `cached` e `fetchedAt`. O teto fixo de 28 itens MUST deixar de ser o único recorte. A busca MUST considerar mais do que os 3 primeiros tickers da carteira, até o limite seguro já usado para quotes. `total` MUST ser o tamanho do feed deduplicado, não o tamanho da página.

#### Scenario: Segunda página de notícias
- **GIVEN** o feed deduplicado tem 45 itens
- **WHEN** o cliente chama `GET /api/market/news?page=2&limit=10`
- **THEN** a API retorna os itens 11 a 20, `total = 45` e `page = 2`

### Requirement: Endpoint autenticado de calendário de mercado
A API MUST expor `GET /api/market/calendar` (e alias v1) autenticado, com filtros `from`, `to`, `tickers`, `category`, `page` e `limit`. Os itens MUST incluir data, título, categoria e ticker quando houver. Eventos macro sem ticker MUST ser retornados mesmo com filtro de carteira, salvo `portfolioOnly` estrito documentado. A resposta MUST incluir Copom, Fed, balanços e datas-com quando essas origens tiverem eventos no intervalo.

#### Scenario: Calendário da carteira no mês corrente
- **GIVEN** um investidor autenticado com `WEGE3` na carteira
- **WHEN** o cliente chama `GET /api/market/calendar?tickers=WEGE3&from=2026-12-01&to=2026-12-31`
- **THEN** a resposta inclui eventos de `WEGE3` no intervalo e os eventos macro do mesmo período
- **AND** um cliente sem Bearer recebe `401`

#### Scenario: Calendário com mais de uma origem
- **GIVEN** o intervalo pedido contém reunião do Copom, evento do Fed, balanço e data-com
- **WHEN** o cliente autenticado consulta o calendário sem filtro de categoria
- **THEN** a resposta inclui as quatro origens

### Requirement: Focus com horizontes 2028 e 2029
`GET /api/market/macro` MUST devolver, para cada indicador Focus, os anos 2026, 2027, 2028 e 2029 quando a fonte oficial publicar esses horizontes.

#### Scenario: Macro com quatro anos
- **GIVEN** o Boletim Focus publica medianas de IPCA, Selic, PIB e Câmbio para 2028 e 2029
- **WHEN** o cliente autenticado consulta `GET /api/market/macro`
- **THEN** cada um desses indicadores inclui `y2028` e `y2029` além de 2026 e 2027

### Requirement: Diagnóstico administrativo de proventos por fonte
A API `.NET 10` MUST expor, só para `admin`, a consulta de um ticker listado brasileiro com o resultado ao vivo de B3, Yahoo, Brapi e CVM quando aplicável, o overlay de dump e o documento atual do cache compartilhado. A consulta MUST NOT gravar o cache. Cada fonte MUST informar status, tempo, quantidade de eventos, cobertura de `paymentDate` e último `exDate`.

#### Scenario: Admin consulta PETR4 com B3 indisponível
- **GIVEN** um administrador autenticado e a B3 sem resposta útil para `PETR4`
- **WHEN** ele consulta o diagnóstico de `PETR4` em `/admin`
- **THEN** a tela mostra a falha da B3 com o tempo decorrido, a série Yahoo sem `paymentDate` quando for o caso, e o cache gravado, sem alterar o documento compartilhado

#### Scenario: Investidor comum não acessa o diagnóstico
- **GIVEN** um investidor autenticado com `isAdmin: false`
- **WHEN** ele chama a rota administrativa de diagnóstico de proventos
- **THEN** a API responde `403 Forbidden` e nenhum fetch de fonte nem leitura privilegiada do cache é executado

### Requirement: Prévia e confirmação da fonte vencedora no cache
O admin MUST escolher a fonte vencedora somente entre fontes com eventos. A API MUST devolver a prévia do cache proposto sem gravar. A gravação MUST ocorrer só após confirmação explícita e MUST substituir apenas o caixa da janela que começa no primeiro `exDate` da fonte menos 3 dias e segue até a data atual. Histórico anterior, splits e bonificações MUST permanecer.

#### Scenario: Prévia de fonte curta até o presente
- **GIVEN** o cache de `TRXF11` com proventos até dezembro e a CVM cobrindo só até setembro
- **WHEN** o admin seleciona CVM e pede a prévia
- **THEN** a prévia marca outubro a dezembro como saída sem reposição e o cache gravado permanece inalterado

#### Scenario: Confirmação grava a janela e preserva o passado
- **GIVEN** uma prévia válida de `PETR4` com a fonte escolhida começando em abril de 2026
- **WHEN** o admin confirma a gravação
- **THEN** o cache compartilhado troca o caixa a partir dessa janela até hoje, mantém os proventos anteriores a ela e registra o administrador que confirmou

### Requirement: Sync oficial só substitui conciliação quando a B3 traz paymentDate
Depois de uma gravação administrativa, `POST /api/v1/admin/market/sync-official` MUST substituir a janela daquele ticker somente se a B3 devolver proventos com `paymentDate`. Se a B3 falhar, voltar vazia ou sem `paymentDate`, o cache conciliado MUST permanecer e o fallback Yahoo/Brapi MUST NOT regravar essa janela.

#### Scenario: Sync preserva a escolha do admin quando a B3 falha
- **GIVEN** o cache de `PETR4` gravado pelo admin a partir de uma fonte com `paymentDate`
- **WHEN** o sync oficial executa e a B3 não devolve proventos com `paymentDate`
- **THEN** o documento compartilhado de `PETR4` permanece o da conciliação administrativa

#### Scenario: Sync substitui a janela quando a B3 oficial responde
- **GIVEN** o cache de `PETR4` gravado pelo admin
- **WHEN** o sync oficial obtém da B3 proventos com `paymentDate`
- **THEN** a janela até o presente é atualizada com a série oficial, preservando o histórico anterior

### Requirement: Recalcular do admin após confirmar o cache
Depois de gravar o cache, a área administrativa MUST disparar `POST /api/v1/portfolio/reconcile` somente da carteira do administrador autenticado. O reconcile MUST ler a série recém-gravada, sem reutilizar cache em memória anterior daquele ticker.

#### Scenario: Confirmação recalcula só a carteira do admin
- **GIVEN** o admin confirmou a fonte vencedora de um ticker da própria carteira
- **WHEN** a gravação do cache conclui
- **THEN** a API reconcilia apenas a carteira desse admin e as carteiras dos demais investidores permanecem como estavam
