# Spec Delta: shell-and-design-system

## ADDED Requirements

### Requirement: Caixa de avisos
O cabeçalho SHALL ter um sino com o número de avisos não lidos, que abre a lista de avisos em painel lateral. O aviso SHALL trazer só dado público de mercado e levar ao ativo.

#### Scenario: Aviso novo
- **WHEN** o servidor grava um aviso para o titular
- **THEN** o contador do sino aumenta sem recarregar a tela

#### Scenario: Toque no aviso
- **WHEN** o titular toca em um aviso
- **THEN** o app abre o Raio-X do ativo e marca o aviso como lido

#### Scenario: Valores ocultos
- **WHEN** os valores estão ocultos
- **THEN** o aviso aparece inteiro, porque não contém saldo nem quantidade

### Requirement: Permissão de notificação pedida no contexto
O app SHALL pedir a permissão de notificação só quando o titular cria o primeiro alerta, depois de explicar o motivo, e SHALL NOT repetir o pedido se ela for negada.

#### Scenario: Permissão negada
- **WHEN** o titular nega a permissão
- **THEN** o alerta é criado e os avisos chegam pela caixa de avisos
- **AND** a tela de alertas mostra como ligar a notificação nas configurações do sistema

#### Scenario: Saída da conta
- **WHEN** o titular sai da conta
- **THEN** o registro de notificação daquele aparelho é apagado
