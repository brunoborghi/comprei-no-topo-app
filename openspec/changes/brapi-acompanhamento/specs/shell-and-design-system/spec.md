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
Em Web e Android, o app SHALL oferecer a notificação a quem já tem um alerta, com o motivo, e SHALL pedir a permissão só quando o titular toca em "Ativar notificações". O app SHALL NOT pedir ao abrir nem repetir o pedido se ela for negada.

#### Scenario: Primeiro alerta
- **WHEN** o titular cria o primeiro alerta em um aparelho que ainda não decidiu
- **THEN** a tela de alertas explica o motivo e oferece "Ativar notificações"
- **AND** o sistema só pergunta depois do toque

#### Scenario: Sem suporte
- **WHEN** o app roda no iOS ou em um navegador sem push
- **THEN** nenhum pedido é feito e nenhum token é criado
- **AND** os avisos aparecem na caixa de avisos

#### Scenario: Toque na notificação
- **WHEN** o titular toca em uma notificação
- **THEN** o app abre a caixa de avisos

#### Scenario: Permissão negada
- **WHEN** o titular nega a permissão
- **THEN** o alerta é criado e os avisos chegam pela caixa de avisos
- **AND** a tela de alertas mostra como ligar a notificação nas configurações do sistema

#### Scenario: Saída da conta
- **WHEN** o titular sai da conta
- **THEN** o registro de notificação daquele aparelho é apagado
