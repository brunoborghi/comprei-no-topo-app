## ADDED Requirements

### Requirement: Posição sem preço identificada
Posição ou classe sem valor disponível MUST mostrar `Sem preço` no lugar do saldo e MUST NOT exibir `R$ 0,00`. Quando a classe tiver parte dos valores, o total MUST indicar quantas posições ficaram de fora.

#### Scenario: Classe inteira sem preço
- **GIVEN** a única posição de renda fixa não tem taxa nem saldo informado
- **WHEN** a pessoa abre Meus ativos por classe
- **THEN** a classe mostra `Sem preço` e o caminho para informar o saldo

### Requirement: Rentabilidade sem substituição
A interface MUST NOT exibir o resultado sobre o custo no lugar de uma rentabilidade ausente, qualquer que seja o método informado. A média da classe MUST desconsiderar rentabilidades ausentes.

#### Scenario: Rentabilidade ausente
- **GIVEN** uma posição com rentabilidade nula e método `unavailable`
- **WHEN** a linha e o Raio-X são exibidos
- **THEN** a rentabilidade aparece como indisponível e o resultado sobre o custo permanece com o próprio nome

### Requirement: Raio-X orientado ao conteúdo
O Raio-X MUST usar abas com nomes curtos e abrir na primeira que tiver conteúdo. A falta de dados de análise MUST ser explicada sem siglas.

#### Scenario: Ativo sem dados de análise
- **GIVEN** um ativo sem lucro ou patrimônio por ação
- **WHEN** a pessoa abre o Raio-X
- **THEN** a primeira aba com conteúdo aparece selecionada
- **AND** a aba Análise informa quais dados faltam por extenso

### Requirement: Registro guiado pelo tipo
O formulário MUST usar o tipo da operação no título e no botão. A classe MUST vir preenchida quando o ativo for reconhecido e MUST continuar editável.

#### Scenario: Compra de ativo reconhecido
- **WHEN** a pessoa escolhe `HGLG11` em uma compra
- **THEN** a classe `FIIs` vem preenchida e editável
- **AND** o título e o botão exibem `Registrar compra`

## MODIFIED Requirements

### Requirement: Linha de posição com sparkline e valores à direita
Na linha de uma posição, logo, ticker e nome MUST ficar à esquerda, com o nome antes da cotação. O sparkline visível MUST formar com saldo, resultado sobre o custo e rentabilidade um único grupo ancorado à direita, sem ocupar o meio do vão. A linha MUST NOT usar `Var.` e `Rent.`. A data da cotação MUST aparecer somente quando diferir da informada no topo da lista.

#### Scenario: Sparkline alinhado à direita no desktop
- **GIVEN** `Meus ativos` em um viewport `>= 768px` com uma posição que tem sparkline
- **WHEN** a lista renderiza a linha
- **THEN** o sparkline fica imediatamente à esquerda do saldo e dos resultados
- **AND** o grupo de sparkline e valores encosta na borda direita da linha
- **AND** o ticker e o nome ocupam o espaço restante à esquerda

#### Scenario: Viewport estreito sem sparkline
- **GIVEN** a largura da tela é menor que `420px`
- **WHEN** a linha da posição renderiza
- **THEN** o sparkline não aparece
- **AND** saldo, resultado sobre o custo e rentabilidade permanecem alinhados à direita

#### Scenario: Cotação de outro dia
- **GIVEN** uma posição com cotação anterior à do restante da lista
- **WHEN** a linha renderiza
- **THEN** a data aparece como informação secundária abaixo do nome

### Requirement: Lançamento de Previdência Privada / Outros com Curva Anualizada
The Quick Composer MUST offer a dedicated `Previdência e outros` mode allowing the user to select or register a `CustomProduct` (VGBL, PGBL, Renda Fixa Customizada, Fundo, Outro) and MUST always require and record an annualized `YieldCurveConfig` (`prefixado`, `pct_cdi`, `ipca_plus`, `cdi_plus`) on every transaction.

#### Scenario: Capitalização composta automática por curva de juros
- GIVEN a user records a contribution of `R$ 10.000,00` on a past date with curve `ipca_plus` at `6.5%` (effective annual rate `((1 + ipcaRef) * (1 + 0.065) - 1)`)
- WHEN the Domain `AccrueYieldCurveUseCase` computes the current balance
- THEN it MUST apply daily compounding from contribution date to today and generate the asset's growth sparkline without querying stock exchanges.
