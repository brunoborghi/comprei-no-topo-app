# Capability: Meus Ativos, Raio-X Fundamentalista e Previdência/Outros (Curva Anualizada)

## Purpose
Gerencia a carteira de posições, o Raio-X fundamentalista (múltiplos, DRE 5 anos, Graham, Bazin, Checklist 0–100, Análise IA), o catálogo de produtos não mapeados (Previdência Privada VGBL/PGBL, renda fixa customizada) e o Lançamento Rápido com curva de juros anualizada.

## Requirements

### Requirement: Mestre-Detalhe Responsivo de Ativos
On Desktop and tablet (`>= 768px`), `Meus Ativos` MUST display the filterable asset list at full available content width, with filters arranged above the list. Selecting an asset MUST open the `SecurityRaioXPane` in a right-side drawer (`460px`). On Mobile (`< 768px`), tapping an asset MUST drill into a full-screen detail view with a back navigation header. A lista MUST mostrar todas as posições do filtro atual, sem paginação. Ticker, saldo e metadados da linha MUST usar a escala tipográfica da identidade, sem tamanhos hardcoded abaixo desse piso. A tela MUST NOT exibir as faixas `Outros Ativos` e `Importar / Exportar`; esses atalhos permanecem no `⌘K` e no menu da conta.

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
- **AND** a lista não pagina e não mostra as faixas `Outros Ativos` nem `Importar / Exportar`

#### Scenario: Raio-X em drawer no desktop
- **GIVEN** a lista full-width visível no desktop
- **WHEN** o usuário seleciona um ativo
- **THEN** o Raio-X abre no drawer direito e a lista permanece visível por baixo

### Requirement: Lançamento de Previdência Privada / Outros com Curva Anualizada
The Quick Composer MUST offer a dedicated `Outros / Previdência` mode allowing the user to select or register a `CustomProduct` (VGBL, PGBL, Renda Fixa Customizada, Fundo, Outro) and MUST always require and record an annualized `YieldCurveConfig` (`prefixado`, `pct_cdi`, `ipca_plus`, `cdi_plus`) on every transaction.

#### Scenario: Capitalização composta automática por curva de juros
- GIVEN a user records a contribution of `R$ 10.000,00` on a past date with curve `ipca_plus` at `6.5%` (effective annual rate `((1 + ipcaRef) * (1 + 0.065) - 1)`)
- WHEN the Domain `AccrueYieldCurveUseCase` computes the current balance
- THEN it MUST apply daily compounding from contribution date to today and generate the asset's growth sparkline without querying stock exchanges.

### Requirement: Atalho de Importação e Desfazer (Undo)
Recording a transaction MUST update `transactions` and recalculate affected `assets` weights immediately, exposing an Undo action that restores the previous snapshot.

#### Scenario: Registro de compra atualizando preço médio
- GIVEN an asset exists with `quantity = 100` and `avgPrice = 30.00`
- WHEN the user records a `Compra` of `100` shares at `40.00`
- THEN `quantity` MUST become `200`, `avgPrice` MUST become `35.00`, portfolio weights MUST sum to `100%`, and the updated asset and transaction MUST sync to Firestore when signed in.

### Requirement: Portfolio Assets Grouped by Asset Class with Class Summaries
The Portfolio (Carteira) screen SHALL group assets by asset class by default, presenting an expandable summary header per class with class color indicator, asset count, total class value, portfolio weight percentage, and class return (`R$` and `%`), while offering a quick toggle to switch between grouped and flat list views.

#### Scenario: Viewing the Portfolio grouped by asset class
- **WHEN** the user opens the Portfolio (Carteira) screen with assets across multiple classes
- **THEN** assets are organized under expandable class headers showing each class's total value, percentage of portfolio, and consolidated return, computed directly from the active portfolio snapshot

#### Scenario: Collapsing or expanding an asset class group
- **WHEN** the user taps an asset class header
- **THEN** the group toggles its expanded asset list while keeping the class summary metrics visible

### Requirement: Clean Portfolio Top Bar Without Redundant Payers Tab
The Portfolio top bar SHALL NOT display the standalone `Carteira / Pagadores` segmented tab; filtering by dividend-paying assets SHALL instead be available as an optional filter inside the Filters panel.

#### Scenario: Viewing the Portfolio header controls
- **WHEN** the user opens the Portfolio screen
- **THEN** the `Pagadores` segmented tab is absent from the top bar and dividend-payer filtering remains accessible inside the `Filtros` panel

### Requirement: Rentabilidade de classe listada exibida a partir do BFF corrigido
O cabeçalho de classe em `Meus Ativos` MUST exibir `Var.` e `Rent.` das classes listadas (`FIIs`, `Ações BR`, `Stocks EUA`, `BDRs`, `Cripto`) exclusivamente a partir de `classSummaries` do BFF após a reconciliação. A `Rent.` MUST permanecer distinta da `Var.` quando o TWR da classe divergir do retorno sobre o custo remanescente.

#### Scenario: Cabeçalho de FIIs após reconciliação
- **GIVEN** um snapshot consolidado em que a classe `FIIs` possui `variationPct` negativa e `profitabilityPct` positiva
- **WHEN** o usuário abre `Meus Ativos` agrupado por classe
- **THEN** o cabeçalho de `FIIs` mostra a variação negativa e a rentabilidade positiva vindas do BFF, sem recalcular TWR no cliente

### Requirement: Movimentações do Raio-X paginadas
A lista de movimentações do ativo no Raio-X MUST paginar pelo contrato de plataforma: pager em `>= 768px` e lazy load em `< 768px`. O cabeçalho MUST continuar mostrando o total de lançamentos.

#### Scenario: Ativo com muitas movimentações
- **GIVEN** um ativo com 35 lançamentos
- **WHEN** o usuário abre o Raio-X no desktop
- **THEN** a primeira página mostra 10 movimentações e o pager permite avançar
- **AND** o título informa o total 35

### Requirement: Hidratação de ativo recém-incluído
Ao registrar compra, aporte ou importar um ticker listado ainda ausente da carteira, o app MUST buscar cotação, logo, perfil de mercado e eventos corporativos desse ticker e MUST disparar a reconciliação da carteira. Enquanto a hidratação ocorre, a posição MUST aparecer com estado de sincronização explícito.

#### Scenario: Primeira compra de um ticker novo
- **GIVEN** uma carteira sem `TAEE11`
- **WHEN** o usuário registra a primeira compra desse ticker
- **THEN** a posição entra na lista e o app busca cotação, perfil e eventos de `TAEE11`
- **AND** Proventos, calendário e DY passam a poder usar os eventos hidratados após a reconciliação

### Requirement: Linha de posição com sparkline e valores à direita
Na linha de uma posição em `Meus Ativos`, logo, ticker e nome MUST permanecer à esquerda. Quando o sparkline estiver visível, ele MUST formar com o saldo, a `Var.` e a `Rent.` um único grupo ancorado à direita da linha. O sparkline MUST NOT ficar no meio do vão entre o ticker e os valores.

#### Scenario: Sparkline alinhado à direita no desktop
- **GIVEN** `Meus Ativos` em um viewport `>= 768px` com uma posição que tem sparkline
- **WHEN** a lista renderiza a linha
- **THEN** o sparkline fica imediatamente à esquerda do saldo e de `Var.`/`Rent.`
- **AND** o grupo de sparkline e valores encosta na borda direita da linha
- **AND** o ticker e o nome ocupam o espaço restante à esquerda

#### Scenario: Viewport estreito sem sparkline
- **GIVEN** a largura da tela é menor que `420px`
- **WHEN** a linha da posição renderiza
- **THEN** o sparkline não aparece
- **AND** saldo, `Var.` e `Rent.` permanecem alinhados à direita

### Requirement: Raio-X sem fundamento inventado
O Raio-X MUST mostrar preço, DY, P/L, P/VP, ROE, margem, LPA, VPA, Graham, Bazin e DRE somente quando o perfil, a cotação ou o demonstrativo trouxerem o dado. Campo ausente MUST aparecer como `—`. A UI MUST NOT completar múltiplo, preço ou série com constante, divisor fixo ou semente do ticker.

#### Scenario: BBAS3 sem fallback local
- **GIVEN** o Raio-X de `BBAS3` aberto e o perfil sem um múltiplo
- **WHEN** a aba de valuation ou indicadores renderiza
- **THEN** o múltiplo ausente aparece como `—`
- **AND** DY, P/L, P/VP, Graham e Bazin não usam `5,5`, `9,2` ou `1,38` como substituto

#### Scenario: DRE só com demonstrativo
- **GIVEN** o ativo não tem série de DRE no demonstrativo
- **WHEN** o usuário abre a visão de resultados
- **THEN** a UI mostra estado vazio
- **AND** não desenha barras crescentes geradas no cliente

### Requirement: Lista vazia com próximo passo
Quando a carteira ou o filtro de `Meus Ativos` não tiver posição, a tela MUST explicar o vazio e MUST oferecer importar, lançar ou abrir Explorar. A copy MUST NOT tratar o vazio só como busca sem resultado.

#### Scenario: Carteira sem ativos
- **GIVEN** o usuário autenticado ainda não tem posição
- **WHEN** abre `Meus Ativos`
- **THEN** vê ação para importar, lançar ou explorar
- **AND** a mensagem não se limita a `Nenhum ativo encontrado.`

### Requirement: Peso, DY e datas da carteira em pt_BR
Peso e DY da linha de `Meus Ativos` MUST usar vírgula decimal. Movimentações do Raio-X MUST mostrar a data em `dd/MM/yyyy`. O drawer desktop do Raio-X MUST medir `460px`.

#### Scenario: Linha e Raio-X com formato brasileiro
- **GIVEN** uma posição com peso e DY e um lançamento no Raio-X
- **WHEN** a lista e o drawer renderizam no desktop
- **THEN** o peso aparece como `31,3%`
- **AND** a data do lançamento aparece como `dd/MM/yyyy`
- **AND** o drawer mede `460px`

### Requirement: Compras marcadas por alfinetes
O gráfico de valor de uma posição e o gráfico de velas do ativo MUST marcar cada compra do titular na data em que ocorreu. A compra MUST ser classificada como "perto da máxima" quando o preço pago está no terço superior da faixa entre a mínima e a máxima das 52 semanas anteriores à data da compra.

#### Scenario: Compra perto da máxima
- **GIVEN** uma compra cujo preço está no terço superior da faixa de 52 semanas anterior
- **WHEN** o gráfico é exibido
- **THEN** o alfinete dessa compra usa o tom reservado ao alfinete
- **AND** a leitura de compras a inclui na contagem "perto da máxima"

#### Scenario: Compra anterior ao histórico de preços
- **GIVEN** uma compra em data anterior à primeira vela disponível
- **WHEN** a leitura de compras é calculada
- **THEN** a compra fica fora da contagem
- **AND** a leitura informa quantas compras foram avaliadas

#### Scenario: Muitas compras no período
- **GIVEN** mais de 24 compras no período visível
- **WHEN** o gráfico é exibido
- **THEN** alfinetes vizinhos são agrupados em um só, com a contagem

### Requirement: Raio-X em duas lentes
O Raio-X de ações, fundos imobiliários, BDRs, ETFs e ações do exterior MUST oferecer as visões Técnica e Fundamentos. A visão MUST mudar a ordem dos blocos e a aba inicial, e MUST NOT ocultar dados.

#### Scenario: Lente Negócio em ação
- **WHEN** o Raio-X de uma ação abre com a visão Fundamentos
- **THEN** a ordem é: Valuation, preço-teto, Dividendos, Resultados em dez anos, qualidade
- **AND** o gráfico de preço continua disponível em outra aba

#### Scenario: Ativo sem lente
- **WHEN** o Raio-X é de renda fixa, Tesouro ou cripto
- **THEN** o seletor de visão não aparece

### Requirement: Origem do indicador
Cada bloco de fundamentos do Raio-X MUST informar a data da coleta e, quando conhecida, a fonte. Indicador indisponível MUST mostrar travessão e o motivo, nunca zero.

#### Scenario: Indicador indisponível
- **GIVEN** um indicador que a fonte não informa
- **WHEN** o bloco é exibido
- **THEN** o valor aparece como travessão, com o motivo
- **AND** o bloco continua dizendo de quando são os dados

### Requirement: Número mágico de fundo imobiliário
O Raio-X de fundo imobiliário MUST mostrar quantas cotas fazem o rendimento mensal comprar uma cota: 1.200 dividido pelo rendimento em 12 meses, em porcento, arredondado para cima, o que equivale ao preço da cota dividido pelo provento mensal médio. Com valores ocultos, a quantidade que falta e a proporção já alcançada MUST ficar cobertas.

#### Scenario: Menos de 12 meses de proventos
- **GIVEN** um fundo com menos de 12 meses de proventos conhecidos
- **WHEN** o bloco é exibido
- **THEN** o número não é calculado
- **AND** o bloco informa quantos meses faltam
