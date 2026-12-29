# Inteligência de mercado e leitura de séries históricas

## Purpose

O Flutter usa a API .NET para consultar dados de mercado. A E03 encerra a entrada manual de arquivos e mantém os leitores de séries já materializadas, a consulta de status para clientes anteriores e as coletas automáticas.

## Requirements

### Requirement: Leitura de mercado protegida

O cliente MUST usar a sessão autorizada para consultar macro, Tesouro, fluxo e demonstrativos. A API MUST preservar a origem, datas, cobertura e lacunas dos dados. O prefixo legado `/api/market` continua compatível com as rotas correspondentes de `/api/v1/intelligence`.

#### Scenario: Consulta de taxas ao vivo e curva ETTJ na aba Notícias & Focus
- **GIVEN** um investidor autenticado na allowlist no app Flutter
- **WHEN** ele abre a aba `Notícias & Focus`
- **THEN** o app consulta `GET /api/market/macro` via `DioClient` autenticado
- **AND** exibe os 4 indicadores BCB SGS (Selic, CDI, IPCA 12m, PTAX), a tabela Focus e o gráfico da curva de juros ETTJ (`Pré`, `IPCA+` e `Inflação Implícita`) com `IBM Plex Sans` tabular.

#### Scenario: Consulta de Tesouro Direto e Fluxo de Investidores B3
- **GIVEN** o investidor navega para a sub-aba `Tesouro & Fluxo B3`
- **WHEN** a tela carrega ou alterna o período (`30D`, `12M`, `5A`)
- **THEN** o app consulta `GET /api/market/treasury` e `GET /api/market/investor-flow?range=...`
- **AND** permite filtrar títulos por categoria (`Selic`, `IPCA+`, `Prefixado`, `Renda+`, `Educa+`) e iniciar um lançamento de compra a partir do botão `Aportar`.

#### Scenario: Demonstrativos CVM de 10 Anos no Raio-X do Ativo
- **GIVEN** um ativo B3 válido selecionado no Raio-X (`^[A-Z]{4}\d{1,2}$`)
- **WHEN** o usuário abre a aba de múltiplos/fundamentalista do ativo
- **THEN** o app consulta `GET /api/market/financials/{ticker}`
- **AND** exibe ratios (ROE, Margem Líquida, Dív. Líq./EBITDA, CAGR Receita 5a) e as visões `DRE 10a`, `Balanço`, `Fluxo de Caixa` e `Docs CVM` (abrindo links apenas se `http:`/`https:`).
- **AND** se o servidor responder `404`, o estado vazio explica a indisponibilidade sem propor envio de arquivos.

### Requirement: Preservação de históricos na E03

A API MUST preservar demonstrativos, dividendos, eventos corporativos, taxas, curvas e fluxo disponíveis na instância. Cotações e composição do Ibovespa preservam a contagem do manifesto. As oito famílias permanecem acessíveis para diagnóstico. O cliente MUST NOT oferecer upload ou atualizar snapshots globais.

#### Scenario: Abertura do mercado
- **WHEN** o aplicativo inicia a carga de mercado
- **THEN** consulta macro, Tesouro e fluxo de investidores de modo independente, sem solicitar status de arquivos

#### Scenario: Consulta de status de arquivo por versão anterior
- **GIVEN** um investidor autorizado
- **WHEN** ele consulta `GET /api/market/dumps/status` ou `GET /api/v1/intelligence/dumps/status`
- **THEN** recebe o estado local das oito famílias sem acionar ingestão ou publicação

#### Scenario: Nova instância sem séries locais
- **GIVEN** apenas um manifesto e nenhuma série disponível
- **WHEN** o serviço reinicia
- **THEN** mantém as fontes automáticas e o histórico durável, sem criar observações a partir da contagem do manifesto

### Requirement: Boletim Focus ao vivo com cache visível
A aba Focus MUST renderizar as medianas e metadados devolvidos por `GET /api/market/macro`, incluindo os horizontes 2026, 2027, 2028 e 2029 quando presentes, variação semanal e tendência. A UI MUST mostrar a origem e o horário da última atualização e MUST oferecer Atualizar, respeitando o cache do servidor. Séries hardcoded MUST NOT substituir um snapshot Focus presente na resposta.

#### Scenario: Medianas Focus iguais ao snapshot
- **GIVEN** `GET /api/market/macro` devolve Focus com Selic 2026 diferente de 12,25
- **WHEN** o usuário abre a aba Focus
- **THEN** o card de Selic mostra o valor do snapshot, não a constante antiga
- **AND** a tela informa há quanto tempo o dado foi atualizado

#### Scenario: Horizontes 2028 e 2029
- **GIVEN** o snapshot Focus traz medianas de 2028 e 2029
- **WHEN** o usuário abre a aba Focus
- **THEN** cada indicador com esses anos mostra 2028 e 2029 junto de 2026 e 2027

### Requirement: Tesouro e Fluxo B3 em superfícies separadas
Tesouro Direto e Fluxo de Investidores B3 MUST ocupar abas ou seções distintas. O Fluxo MUST mostrar totais e série por participante, participação relativa quando o dado existir, seletor `30d` / `12m` / `5y`, cache e Atualizar. O Fluxo MUST também mostrar a leitura do período: saldo líquido por perfil, sequência recente de entrada ou saída e comparação com o intervalo anterior de mesma duração. Tesouro MUST manter filtros de categoria e o atalho de aporte.

#### Scenario: Abrir só o Fluxo B3
- **GIVEN** o usuário está em Notícias e Focus
- **WHEN** ele abre a superfície de Fluxo B3
- **THEN** a tela mostra o fluxo por participante e o período, sem misturar a lista de títulos do Tesouro
- **AND** um novo acesso dentro do TTL reutiliza o cache e exibe o horário da coleta

#### Scenario: Leitura do período no Fluxo B3
- **GIVEN** a série do Fluxo B3 tem o período atual e o período anterior
- **WHEN** o usuário abre `30d`, `12m` ou `5y`
- **THEN** a tela mostra saldo por perfil, a sequência recente e a diferença contra o intervalo anterior

### Requirement: Identidade dos instrumentos, origem e unidades
Todo valor consumido pelos novos contratos SHALL manter identidade, unidade, origem, natureza e referência temporal rastreáveis sem confundir ausência com zero.

#### Scenario: O mesmo emissor possui duas classes de ação e uma delas muda de ticker
- **WHEN** o mesmo emissor possui duas classes de ação e uma delas muda de ticker
- **THEN** os históricos seguem o instrumento correto e dados comuns do emissor podem ser compartilhados sem fundir posições

#### Scenario: Uma resposta contém zero observado, ausência, preço vencido e valor ilustrativo
- **WHEN** uma resposta contém zero observado, ausência, preço vencido e valor ilustrativo
- **THEN** as quatro situações continuam distinguíveis no JSON, no modelo Dart e nos consumidores

#### Scenario: Ambiguidade de identidade
- **WHEN** o mesmo símbolo está ativo em duas praças e a consulta omite a praça
- **THEN** o serviço pede desambiguação ou devolve candidatos sem juntar as séries das duas listagens

### Requirement: Séries oficiais, calendários e sincronização incremental
Cada execução da coleta SHALL publicar apenas partições verificadas e informar cobertura, revisão e lacunas por fonte sem depender de amostra silenciosa de usuários.

#### Scenario: O mesmo período é carregado duas vezes e uma observação foi retificada
- **WHEN** o mesmo período é carregado duas vezes e uma observação foi retificada
- **THEN** uma nova revisão substitui somente os pontos alterados, preserva histórico da origem e não duplica eventos

#### Scenario: O arquivo está incompleto ou o provedor indisponível
- **WHEN** o arquivo está incompleto ou o provedor indisponível
- **THEN** a última versão íntegra permanece datada e a sincronização informa intervalos pendentes sem publicar sucesso integral

#### Scenario: Comparação pública reproduzível
- **WHEN** uma série SGS aparece em unidade diária em uma consulta e anual em outra
- **THEN** a comparação registra as bases, aplica apenas transformação documentada e guarda divergências sem alterar a fonte para forçar igualdade

### Requirement: Abertura do mercado sem consulta administrativa

O carregamento inicial de inteligência de mercado MUST consultar apenas macro, Tesouro e fluxo de investidores, preservando o carregamento independente de cada seção.

#### Scenario: Mercado aberto no Flutter
- **WHEN** a página solicita a carga inicial
- **THEN** nenhuma requisição de status ou envio de arquivo é feita
- **AND** o servidor continua lendo séries e eventos anteriormente materializados
