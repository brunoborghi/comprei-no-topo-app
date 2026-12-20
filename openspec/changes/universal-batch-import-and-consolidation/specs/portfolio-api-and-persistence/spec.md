# Spec Delta

## ADDED Requirements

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
