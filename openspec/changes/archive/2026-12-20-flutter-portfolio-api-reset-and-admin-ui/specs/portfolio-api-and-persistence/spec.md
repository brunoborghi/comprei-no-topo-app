# Spec Delta

## ADDED Requirements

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
