## ADDED Requirements

### Requirement: Conferência do resumo ao lançamento
O detalhamento SHALL respeitar a base e o mês selecionados.

#### Scenario: Conferência de proventos
- **WHEN** a pessoa abre um total e volta do Extrato
- **THEN** recebido, anunciado e estimado continuam separados e o período permanece selecionado

#### Scenario: Navegação por mês e ano
- **WHEN** uma barra mensal ou uma ligação com mês abre o Extrato
- **THEN** aplicar mês e ano simultaneamente e preservar o período ao fechar o detalhe
- **AND** recalcular cartões e contagens usando os mesmos lançamentos filtrados da lista

#### Scenario: Conferência de lançamentos por pagador e mês
- **WHEN** a pessoa abre um pagador ou uma célula do mapa anual
- **THEN** listar eventos do mesmo conjunto consolidado usado no resumo e separar valores anunciados dos recebidos
- **AND** permitir chegar ao detalhe com data, classe, situação, valor e dados de origem disponíveis, respeitando a privacidade

#### Scenario: Dados incompletos
- **WHEN** não houver base comparável, retenção detalhada ou estimativa mensal
- **THEN** sinalizar a ausência sem extrapolar tributos ou apresentar crescimento artificial
- **AND** usar o skeleton oficial na primeira carga, preservar conteúdo na atualização e oferecer nova tentativa em falhas

#### Scenario: Comparação anual sem soma de provisões
- **WHEN** a pessoa consulta o resumo anual em tela estreita ou ampla
- **THEN** o cartão de recebimentos e o de valores a receber aparecem juntos antes das médias
- **AND** manter ano, comparação, anunciado, estimado indisponível e exclusão do total sem cortar os rótulos

### Requirement: Revisão e recuperação de lançamentos e arquivos
O app SHALL validar o lançamento antes do envio, permitir desistir antes da confirmação e comunicar o resultado de cada operação de arquivo.

#### Scenario: Entrada inválida ou cancelada
- **WHEN** faltar ticker obrigatório ou um arquivo estiver malformado
- **THEN** informar o problema e permitir corrigir ou escolher outro arquivo sem gravar
- **AND** descartar retornos tardios após cancelar a leitura

#### Scenario: Revisão antes de gravar
- **WHEN** a pessoa abrir um extrato nativo CSV ou XLSX ou um backup JSON
- **THEN** mostrar a prévia local com data, moeda, situação e quantidade de registros a incluir
- **AND** manter duplicatas e conflitos ignorados até uma escolha explícita

#### Scenario: Interrupção de lote
- **WHEN** um lote ficar sem confirmação
- **THEN** interromper os seguintes, identificar o lote e os totais anteriores, atualizar a carteira quando necessário e orientar a conferência no extrato

#### Scenario: Exportação local
- **WHEN** a pessoa solicitar CSV, XLSX ou JSON
- **THEN** identificar o formato e distinguir arquivo preparado, cancelamento comunicado pelo sistema e falha com nova tentativa
