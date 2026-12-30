## ADDED Requirements

### Requirement: Primeira dobra de Meus ativos
Meus ativos MUST abrir com o valor principal fora de card, seguido dos indicadores de apoio e depois da lista. A tela MUST NOT apresentar o valor principal como um de vários cards iguais. A margem lateral MUST ser a do andaime de página em toda largura.

#### Scenario: Abertura da tela
- **WHEN** Meus ativos é exibido com a carteira carregada
- **THEN** o valor total aparece uma vez, no papel de valor principal, antes de qualquer card

#### Scenario: Janela de 2560
- **WHEN** Meus ativos é exibido numa janela de 2560 px
- **THEN** a lista ocupa a largura toda da área, com margem lateral de 32 px

### Requirement: Falha da carteira em Meus ativos
Quando a leitura da carteira falha e não há dado a mostrar, a mensagem de falha MUST ficar no meio da área da página, com o título no tamanho de página e a ação de tentar de novo.

#### Scenario: Falha sem dado na tela
- **WHEN** Meus ativos é aberto e a leitura da carteira falha
- **THEN** a mensagem aparece no meio da área da página, com "Tentar de novo"

### Requirement: Estados distintos no Raio-X
O Raio-X MUST distinguir carregando, falha e ausência de dado no preço, nas velas e em cada bloco de fundamentos. Uma aba MUST NOT ficar em branco: sem dado, mostra o vazio com o motivo.

#### Scenario: Consulta de mercado sem gráfico ao vivo
- **WHEN** o Raio-X abre como consulta de mercado para um ativo sem gráfico ao vivo
- **THEN** a visão Técnica mostra o estado de indisponível com o motivo, e não uma área em branco

#### Scenario: Falha no preço
- **WHEN** a consulta do preço falha
- **THEN** o cabeçalho mostra a falha com a ação de tentar de novo, e não o travessão de dado ausente

#### Scenario: Velas carregando
- **WHEN** as velas ainda não chegaram
- **THEN** a área do gráfico mostra o esqueleto, com a mesma altura do gráfico

### Requirement: Falha de Produtos sem código
A lista de Produtos sem código MUST distinguir falha de leitura de lista vazia.

#### Scenario: Leitura falha
- **WHEN** a leitura dos produtos falha
- **THEN** a lista mostra a falha com "Tentar de novo"
- **AND** a mensagem "Nenhum produto cadastrado" não aparece

### Requirement: Tabela sem maiúsculas forçadas
Os títulos de coluna da Tabela e de toda grade de dados MUST usar só a primeira letra em maiúscula. O controle que revela colunas escondidas MUST ser alcançável pelo teclado.

#### Scenario: Título de coluna
- **WHEN** a Tabela é exibida
- **THEN** nenhum título de coluna aparece todo em maiúsculas

#### Scenario: Colunas escondidas pelo teclado
- **WHEN** a pessoa navega pela Tabela com Tab numa largura em que há colunas escondidas
- **THEN** o controle que revela as colunas escondidas recebe foco, com o anel de foco do sistema

## MODIFIED Requirements

### Requirement: Mestre-Detalhe Responsivo de Ativos
On Desktop and tablet (`>= 768px`), `Meus Ativos` MUST display the filterable asset list at full available content width, with filters arranged above the list. Selecting an asset MUST open the `SecurityRaioXPane` in a right-side drawer, half the window wide, from `720px` to `960px`. On Mobile (`< 768px`), tapping an asset MUST drill into a full-screen detail view with a back navigation header. A lista MUST mostrar todas as posições do filtro atual, sem paginação. Ticker, saldo e metadados da linha MUST usar a escala tipográfica da identidade, sem tamanhos hardcoded abaixo desse piso.

#### Scenario: Valuation Graham e Bazin em Dart puro (Domain)
- GIVEN a security has `lpa > 0` and `vpa > 0`
- WHEN the Domain `ComputeValuationUseCase` executes
- THEN `grahamPrice` MUST equal `sqrt(22.5 * lpa * vpa)` and `grahamMarginPct = ((grahamPrice - price) / price) * 100`
- AND GIVEN average 5-year DPS (`avgDps5y > 0`) and desired DY (`desiredDyPct`, default `6%`)
- THEN `bazinPrice` MUST equal `avgDps5y / (desiredDyPct / 100)`.

#### Scenario: Lista em largura total no desktop
- **GIVEN** o usuário abre `Meus Ativos` em um viewport `>= 768px`
- **WHEN** a tela renderiza
- **THEN** a lista de ativos ocupa a largura útil do conteúdo, sem coluna fixa de 370px ao lado do Raio-X
- **AND** os filtros ficam acima da lista, em uma faixa horizontal
- **AND** a lista não pagina e não mostra as faixas `Outros Ativos` nem `Importar / Exportar`, que continuam no `⌘K` e no menu da conta

#### Scenario: Raio-X em drawer no desktop
- **GIVEN** a lista full-width visível no desktop
- **WHEN** o usuário seleciona um ativo
- **THEN** o Raio-X abre no drawer direito, com metade da janela, de `720px` a `960px`, e a lista continua montada por baixo

#### Scenario: Raio-X ao lado da Tabela
- **GIVEN** o modo Tabela numa janela a partir de `1440px`
- **WHEN** o usuário abre um ativo
- **THEN** o Raio-X aparece ao lado, com `480px`, e a tabela fica com o resto da largura

### Requirement: Peso, DY e datas da carteira em pt_BR
Peso e DY da linha de `Meus Ativos` MUST usar vírgula decimal. Movimentações do Raio-X MUST mostrar a data em `dd/MM/yyyy`. O drawer do Raio-X MUST medir metade da janela, de `720px` a `960px`.

#### Scenario: Linha e Raio-X com formato brasileiro
- **GIVEN** uma posição com peso e DY e um lançamento no Raio-X
- **WHEN** a lista e o drawer renderizam no desktop
- **THEN** o peso aparece como `31,3%`
- **AND** a data do lançamento aparece como `dd/MM/yyyy`
- **AND** o drawer mede metade da janela, de `720px` a `960px`

### Requirement: Continuidade entre lista e ativo
A consulta SHALL preservar a origem e identificar cobertura parcial.

#### Scenario: Detalhe e retorno
- **WHEN** a pessoa filtra Meus Ativos ou Explorar, consulta um detalhe e volta
- **THEN** classe, filtros e posição são restaurados. Métricas disponíveis têm prioridade e ausências são explícitas

#### Scenario: Filtro sem correspondência
- **WHEN** existe custódia e nenhuma posição corresponde à pesquisa
- **THEN** permitir remover a consulta ou todos os critérios sem sugerir uma nova operação
- **AND** manter o modo de exibição selecionado e impedir que totais globais sejam apresentados como valores do subconjunto

#### Scenario: Operação contextual e privacidade
- **WHEN** a pessoa escolhe lançar pela linha de um ativo
- **THEN** abrir o formulário com ticker e classe da posição, sem confirmar ou salvar ao abrir
- **AND** ao ocultar valores na lista, mascarar saldo, custo, quantidade e resultado em dinheiro
- **AND** manter à vista peso, variação e rentabilidade, que são percentuais

### Requirement: Raio-X de ativo declarativo dirigido pelo contrato BFF (`displayProfile`)
O `SecurityRaioXPane` no aplicativo Flutter MUST renderizar cabeçalho, faixa de posição, métricas e abas estritamente conforme o `displayProfile` e os campos calculados retornados pelo BFF, proibindo fallbacks sintéticos no cliente (como `dy = 5.5%`, `lpa` ou `vpa` estimados a partir do preço, ou `Nota` calculada para classes não elegíveis).

#### Scenario: Raio-X de Renda Fixa ou Previdência / Outros
- **WHEN** o usuário abre o Raio-X de um ativo com `displayProfile.profileKind == "fixed_income"` (ex.: `RDB-EXEMPLO` ou `PREV-EXEMPLO`)
- **THEN** o cabeçalho exibe a classe, sem preço unitário e sem `Nota`
- **AND** a posição exibe `Saldo bruto`, `Valor investido`, `Rentabilidade`, `Rendimento líquido` (`R$` e `%`) e `Saldo líquido estimado`, com `Indexador` e `Taxa contratada` quando há curva (sem `Preço médio` e sem `YoC`)
- **AND** o plano em cotas exibe `Cotas`, `Cota do plano` e `Competência` no lugar da curva
- **AND** apenas a aba `Movimentações` é exibida (sem Valuation, Checklist, IA, demonstrativos ou Proventos)

#### Scenario: Raio-X de Tesouro Direto
- **WHEN** o usuário abre o Raio-X de um ativo com `displayProfile.profileKind == "treasury"` (ex.: `TESOURO-IPCA45`)
- **THEN** o cabeçalho exibe o PU atual em `R$`, sem `Nota`
- **AND** a posição exibe `Saldo bruto`, `Valor investido`, `Rentabilidade`, `Rendimento líquido` (`R$` e `%`), `Títulos`, `PU médio`, `PU atual` e `Saldo líquido estimado`
- **AND** apenas a aba `Movimentações` é exibida

#### Scenario: Raio-X de Cripto ou ETF
- **WHEN** o usuário abre o Raio-X de um ativo com `displayProfile.profileKind == "crypto"` ou `"etf"`
- **THEN** o cabeçalho exibe o preço na moeda nativa e a variação do dia, sem `Nota`
- **AND** a posição exibe `Quantidade`, `Preço médio` na moeda nativa, `Saldo` com o custo, `Resultado sobre o custo` (`R$` e `%`) e `% da carteira`
- **AND** o painel omite Valuation, preço-teto, Checklist fundamentalista, demonstrativos e IA fundamentalista
- **AND** a criptomoeda exibe só a aba `Movimentações`, e o ETF, `Técnica`, `Fundamentos`, `Proventos` e `Movimentações`

### Requirement: Variação diária posicionada no cabeçalho junto ao preço principal
Para ativos com `displayProfile.hasDailyChange == true`, o `SecurityRaioXPane` MUST exibir a variação diária (`dailyChangePct`) ao lado do preço principal no cabeçalho do ativo, e MUST NOT exibir a variação diária dentro de `Minha posição`. Na consulta de mercado, sem posição na carteira, a variação diária MUST NOT aparecer.

#### Scenario: Visualização de variação do pregão em Renda Variável
- **GIVEN** um ativo de Renda Variável com `currentPrice = 111.08`, `avgPrice = 121.87` e `dailyChangePct = -2.60`
- **WHEN** o usuário abre o Raio-X do ativo
- **THEN** `−2,60%` é exibido ao lado de `R$ 111,08` no cabeçalho, com `hoje`
- **AND** `Minha posição` exibe `Preço médio` (`R$ 121,87`) sem a variação diária

### Requirement: Qualidade e motivo da rentabilidade no Raio-X
O Raio-X MUST indicar quando a rentabilidade do ativo é estimada e, quando ela está indisponível, MUST informar o motivo recebido da API.

#### Scenario: Rentabilidade estimada
- **GIVEN** um ativo com qualidade `estimated`
- **WHEN** o usuário abre o Raio-X
- **THEN** o texto da rentabilidade termina em "· Estimada"

#### Scenario: Rentabilidade indisponível com motivo
- **GIVEN** um ativo sem rentabilidade e com motivo de bloqueio
- **WHEN** o usuário abre o Raio-X ou o detalhe da linha em `Meus ativos`
- **THEN** o motivo aparece em português, com o mesmo texto usado na tabela de rentabilidade da carteira

#### Scenario: Modo privacidade
- **GIVEN** valores ocultos
- **WHEN** o usuário abre o Raio-X
- **THEN** a rentabilidade em percentual continua à vista
- **AND** o resultado em dinheiro fica mascarado

### Requirement: Raio-X orientado ao conteúdo
O Raio-X MUST usar abas com nomes curtos: `Técnica`, `Fundamentos`, `Proventos` e `Movimentações`. MUST abrir na aba da visão escolhida e, no ativo sem visão, na primeira aba que existir. A falta de dados de análise MUST ser explicada sem siglas.

#### Scenario: Ativo sem dados de análise
- **GIVEN** um ativo sem lucro ou patrimônio por ação
- **WHEN** a pessoa abre o Raio-X com a visão Fundamentos
- **THEN** a aba `Fundamentos` aparece selecionada
- **AND** quando nenhum método de preço-teto pode ser calculado, a aba informa quais dados faltam por extenso
