# portfolio-client Specification

## Purpose
Define como o app carrega, grava, importa e apresenta a carteira servida pela API. Os cálculos e a persistência estão na especificação da API (`openspec/specs/portfolio-api-and-persistence` em `comprei-no-topo-api`).

## Requirements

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

#### Scenario: Cópia recusada pela API
- **WHEN** a API recusa o reset porque o manifesto está incompleto, vencido, pertence a outra conta ou diverge da revisão
- **THEN** a interface explica o impedimento e mantém a carteira

### Requirement: Visibilidade condicional da administração no Flutter

O aplicativo MUST limitar a área administrativa aos usuários autorizados. Nenhum perfil tem acesso aos painéis retirados, por rota, atalho ou menu.

#### Scenario: Verificar estado administrativo
- **WHEN** o administrador abre `/admin`
- **THEN** o cartão de estado da API e a verificação de acesso permanecem disponíveis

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

### Requirement: Envio da importação em lotes
O aplicativo Flutter MUST enviar grandes históricos em lotes por `POST /api/v1/portfolio/import`, sem exceder o limite de requisições com envios de um em um.

#### Scenario: Importação de histórico superior a 1.000 movimentações
- **GIVEN** um arquivo com 1.500 transações válidas
- **WHEN** o usuário confirma a importação
- **THEN** o aplicativo envia as transações em lotes de até 400 itens

### Requirement: Evolução patrimonial desde a primeira movimentação
O aplicativo Flutter MUST renderizar o gráfico de Evolução Patrimonial com a série mensal real publicada pela API, com seletores de horizonte até `Tudo`.

#### Scenario: Carteira com movimentações antigas
- **GIVEN** um resumo com pontos mensais a partir de `2019-03`
- **WHEN** o usuário abre a Visão Geral e escolhe `Tudo`
- **THEN** o gráfico exibe integralmente a evolução de `2019-03` até o mês atual

### Requirement: Consulta de proventos em lotes de ativos listados
O aplicativo Flutter MUST consultar proventos apenas de ativos listados, em lotes de até 12 tickers por requisição.

#### Scenario: Carteira com 35 ativos incluindo Renda Fixa, Tesouro e Previdência
- **GIVEN** uma carteira contendo 30 ativos listados (Ações BR, FIIs, Stocks EUA, ETFs) e 5 ativos não-listados (`RDB-*`, `PREV-*`, `TESOURO-*`)
- **WHEN** `DividendsLedgerCubit` solicita proventos à API
- **THEN** apenas os 30 ativos listados são consultados em chunks de até 12 tickers (3 requisições)

### Requirement: Navegação administrativa

O menu de Administração MUST permanecer exclusivo de administradores, no desktop e em Mais no celular.

#### Scenario: Investidor tenta navegar diretamente
- **WHEN** um investidor comum tenta abrir `/admin`
- **THEN** o acesso continua restrito e os atalhos administrativos permanecem ocultos

### Requirement: Atualização automática de cotações ao vivo e exibição de rentabilidade acumulada
O aplicativo Flutter MUST disparar automaticamente a busca de cotações ao vivo (`PortfolioLiveQuotesRequested`) ao carregar uma carteira com ativos listados, calcular `personalReturnPct` na desserialização do snapshot da API e exibir a rentabilidade acumulada real em cada linha de ativo (não `0,00%` congelado).

#### Scenario: Carregamento inicial da carteira com ações, FIIs, BDRs, Stocks e Cripto
- **GIVEN** uma carteira carregada via `GET /api/v1/portfolio` contendo ativos listados (ex.: `B3SA3`, `VGIP11`, `ROXO34`, `BTC`)
- **WHEN** `PortfolioBloc` recebe o snapshot inicial
- **THEN** o `PortfolioBloc` dispara automaticamente a atualização de cotações ao vivo filtrando ativos não-listados, atualiza `currentPrice`, `balanceBrl` e `personalReturnPct` e exibe a rentabilidade real em cada linha de ativo

### Requirement: Classes de ativo dedicadas para `BDRs` e `Cripto` com conversão cambial
O aplicativo Flutter MUST separar `BDRs` (`AssetClass.bdrs`) de `Ações BR` e `Cripto` (`AssetClass.cripto`) de `Previdência / Outros`, exibindo grupos distintos na carteira e calculando a rentabilidade de `Cripto` em `BRL` (convertendo cotações em `USD` pela taxa `USDBRL=X` quando o ativo estiver cadastrado em `BRL`).

#### Scenario: Classificação e cotação de `ROXO34` (BDR) e `BTC` (Cripto em BRL)
- **GIVEN** uma carteira contendo `ROXO34` (`classe_ativo = BDRs`) e `BTC` (`classe_ativo = Cripto`, `moeda = BRL`, `investedBrl = 100.00`)
- **WHEN** a carteira é carregada e atualizada com cotação ao vivo de `BTC` (`USD`) e `USDBRL=X`
- **THEN** `ROXO34` aparece no grupo `BDRs`, `BTC` aparece no grupo `Cripto` e o `balanceBrl` de `BTC` é calculado em reais refletindo sua rentabilidade real (não `0,00%`)

### Requirement: Edição de curva de juros e saldo atual para Previdência e Renda Fixa
O aplicativo Flutter MUST disponibilizar no Raio-X de `Previdência / Outros` e `Renda Fixa` a edição de curva de juros anual (`% CDI`, `IPCA +`, `Prefixado`, `CDI +`) e saldo manual opcional, mantendo o campo de saldo manual **vazio** quando não houver override manual explícito e enviando `clearManualBalance: true` ao salvar com o campo vazio para `PUT /api/v1/portfolio/assets/{ticker}/valuation`.

#### Scenario: Configuração de curva anual ou saldo atual em `PREV-EXEMPLO`
- **GIVEN** o ativo `PREV-EXEMPLO` (`Previdência / Outros`) selecionado no Raio-X
- **WHEN** o usuário configura uma curva anual (ex.: `Prefixado 12% a.a.` ou `100% CDI`) ou informa o saldo atual (`R$ 14.000,00`) e salva
- **THEN** o aplicativo envia `PUT /api/v1/portfolio/assets/PREV-EXEMPLO/valuation`, a API persiste e reconsolida o ativo com a curva/saldo configurado e atualiza a carteira na tela

#### Scenario: Configuração apenas da curva em `PREV-EXEMPLO` sem travar saldo manual
- **GIVEN** o ativo `PREV-EXEMPLO` aberto no modal de edição de curva
- **WHEN** o usuário escolhe `100% CDI`, deixa o campo de saldo manual vazio e clica em salvar
- **THEN** o aplicativo envia `PUT /api/v1/portfolio/assets/PREV-EXEMPLO/valuation` com `yieldCurve = { curveType: "pct_cdi", rateValue: 100 }` e `clearManualBalance = true`, e o saldo passa a ser calculado dinamicamente pela curva composta sobre todas as movimentações

### Requirement: Exibição de logos oficiais dos ativos no Mercado ao Vivo
A tela `Mercado ao Vivo` MUST exibir o componente `CntAssetLogo` ao lado do ticker no cabeçalho do ativo selecionado e nos cartões/lista de ativos monitorados.

#### Scenario: Visualização de ativo no Mercado ao Vivo
- **GIVEN** o usuário na tela `Mercado ao Vivo` com um ativo selecionado (ex.: `PETR4` ou `AAPL`)
- **WHEN** a interface renderiza o cabeçalho e a lista de ativos
- **THEN** o `CntAssetLogo` correspondente ao ticker é exibido com fallback elegante quando o logo não estiver disponível

### Requirement: Autoridade única para o livro autenticado
O Flutter SHALL enviar comandos apenas à API para a conta autorizada e publicar a confirmação com a revisão do livro correspondente. A leitura do perfil pelo SDK fica limitada a dados complementares.

#### Scenario: Criar produto e registrar compra
- **GIVEN** uma leitura íntegra na revisão N
- **WHEN** o investidor cria um produto pelo formulário
- **THEN** o app envia `POST /api/v1/portfolio/custom-products` com chave, revisão N e dados do produto, sem titular nem datas de servidor
- **AND** confere o ID e a ação `custom-product` no recibo e relê o livro
- **AND** a compra envia o ID do produto e a revisão confirmada

#### Scenario: Preservar metas e ajustes
- **WHEN** a conta abre sua carteira e edita uma meta
- **THEN** a API recebe `If-Match` com a revisão de metas e a confirmação incrementa apenas `targetRevision`
- **AND** o backup JSON conserva os ajustes lidos pela API

### Requirement: Coordenação por titular
O Flutter SHALL ordenar intenções sobre o mesmo livro, inclusive entre fluxos distintos. Uma resposta tardia de sessão encerrada jamais atualiza a nova.

#### Scenario: Concorrência entre comandos
- **WHEN** uma importação, um ajuste de saldo, uma reconciliação, uma transferência ou um desfazer ocupa a fila
- **THEN** a próxima intenção daquele titular aguarda o término e revalida a sessão e a revisão aplicável
- **AND** outra conta não herda a operação

#### Scenario: Perda da resposta
- **WHEN** um comando fica sem confirmação
- **THEN** a próxima leitura consulta a operação pela chave persistida antes de liberar uma repetição
- **AND** somente o recibo válido e o livro compatível confirmam a alteração
- **AND** importação e transferência consultam os manifestos próprios

### Requirement: Reconciliação de tentativas de lançamento
O fluxo SHALL distinguir reenvio acidental de uma segunda operação intencional.

#### Scenario: Dois toques durante a gravação
- **WHEN** ocorrem dois toques, atualização de preços e resposta tardia
- **THEN** há um envio, uma confirmação após sucesso e um único Desfazer vinculado à operação. Uma nova tentativa intencional idêntica pode gerar outra movimentação

#### Scenario: Resultado parcial ou incerto
- **WHEN** a resposta falha ou chega após uma troca de contexto
- **THEN** o rascunho permanece recuperável na conta de origem, sem sucesso antecipado ou repetição automática. A contagem do extrato é reconciliada antes de reenviar

#### Scenario: Operação confirmada com projeção atrasada
- **WHEN** o POST já foi aceito e o GET posterior falha
- **THEN** o cliente mantém o recibo e aguarda atualização sem reenviar nem abrir posição de outra conta

### Requirement: Retorno gerencial na abertura e consulta das pendências
O Flutter SHALL apresentar o retorno gerencial disponível na abertura e separar pendências da Visão Geral.

#### Scenario: Primeira leitura do dia
- **WHEN** há operações confirmadas e o retorno diário está ausente ou defasado na leitura autenticada
- **THEN** manter a leitura disponível e solicitar atualização silenciosa no máximo uma vez por conta e dia de Brasília por instalação
- **AND** manter o TWR diário como padrão sem seletor de método na Visão Geral

#### Scenario: Consulta das pendências
- **WHEN** o investidor abre Pendências pela Carteira ou pelo menu Mais
- **THEN** explicar o impacto, a próxima ação e os ativos ou períodos disponíveis, separando conferência do usuário e atualização das fontes
- **AND** ocultar o conteúdo sensível em modo privado e manter o histórico detalhado fora da Visão Geral

### Requirement: Exibição de cada indicador com sua qualidade
O Flutter SHALL manter cada indicador utilizável visível com sua qualidade, independentemente da paridade com uma plataforma externa.

#### Scenario: Avaliação parcial com retorno calculável
- **WHEN** uma posição está sem valor ou um provento ainda precisa de conferência e a série gerencial é válida
- **THEN** exibir a série selecionada, indicar o escopo e oferecer detalhes da avaliação
- **AND** manter ausências distintas de zero e preservar privacidade e bloqueios de integridade

### Requirement: Patrimônio e rentabilidade em blocos separados
O Flutter SHALL exibir a evolução do patrimônio e a rentabilidade em blocos separados, cada um com o próprio período.

#### Scenario: Gráfico principal e comparação por período
- **WHEN** o investidor abre a Visão Geral
- **THEN** o Flutter SHALL exibir a evolução do patrimônio e a rentabilidade em blocos separados, cada um com o próprio período
- **AND** manter o TWR diário automático e permitir CDI e IPCA no último intervalo comum consecutivo, recompondo as três séries a partir da mesma origem
- **AND** informar o intervalo e impedir que o IPCA de um mês completo represente um mês parcial

### Requirement: Administração restrita sem operações manuais
O cliente MUST manter a área administrativa restrita, sem atalhos ou ações para as operações manuais encerradas.

#### Scenario: Conta sem permissão
- **WHEN** uma conta sem privilégio administrativo abre `/admin`
- **THEN** a tela permanece restrita

#### Scenario: Administração autorizada
- **WHEN** a pessoa responsável abre `/admin`
- **THEN** pode consultar o estado da API sem opção de publicação manual

### Requirement: Leitura única das evidências da carteira
O aplicativo SHALL pedir as evidências junto com a carteira e aceitar apenas as da mesma revisão e sessão.

#### Scenario: Fonte indisponível
- **WHEN** a carteira responde com incomeEvidenceUnavailable
- **THEN** o aplicativo não repete a leitura

#### Scenario: Compatibilidade
- **WHEN** o servidor anterior ignora a opção
- **THEN** o aplicativo pode consultar o recurso antigo uma vez e recusa evidência de outra revisão

#### Scenario: Concorrência
- **WHEN** duas consultas equivalentes coincidem na mesma geração e revisão
- **THEN** o app compartilha a operação em curso e descarta o resultado se a sessão mudar

### Requirement: Nível de qualidade do retorno na tela
O Flutter SHALL mostrar o nível de qualidade recebido e explicar as estimativas.

#### Scenario: Lacuna de evidência
- **WHEN** falta insumo obrigatório ou a projeção antiga não informa proveniência
- **THEN** a aplicação não exibe o retorno afetado como comprovado
