# Spec Delta: assets-and-custom-curves

## ADDED Requirements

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
