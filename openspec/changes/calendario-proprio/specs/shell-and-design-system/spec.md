## ADDED Requirements

### Requirement: Calendário do sistema
O calendário aberto por um campo de data MUST ser desenhado com os componentes e as medidas do sistema, sem o seletor de data do Material. Todo movimento dele MUST vir da escala de movimento e MUST NOT acontecer com movimento reduzido. A grade MUST ser navegável por teclado, e cada dia MUST dizer ao leitor de tela a data e se é hoje, se está escolhido ou se está indisponível.

#### Scenario: Movimento reduzido
- **GIVEN** a preferência de movimento reduzido ligada
- **WHEN** a pessoa passa de mês, abre a escolha de ano ou passa o ponteiro por um botão do calendário
- **THEN** a troca é imediata, e nenhum tooltip ou painel anima

#### Scenario: Teclado
- **GIVEN** o calendário aberto com um dia em foco
- **WHEN** a pessoa usa as setas, Page Up ou Page Down
- **THEN** o foco anda um dia, uma semana ou um mês, e o mês exibido acompanha o foco
- **AND** Enter escolhe o dia em foco e Esc cancela sem alterar o campo

#### Scenario: Limites
- **WHEN** um dia está fora do período permitido
- **THEN** ele aparece desativado, não recebe foco e é lido como indisponível

#### Scenario: Seletor do Material recusado
- **WHEN** o código do app usa o seletor de data do Material
- **THEN** o verificador de componentes genéricos falha
