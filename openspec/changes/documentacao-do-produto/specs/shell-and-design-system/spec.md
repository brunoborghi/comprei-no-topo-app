## ADDED Requirements

### Requirement: Ajuda acessível pelo menu
O app MUST oferecer o item "Ajuda" no menu de Minha conta e no menu Mais do celular. O item MUST abrir o site de ajuda fora do app, no endereço de configuração, e MUST enviar o evento de medição `help_open` com a origem do toque e sem a URL.

#### Scenario: Ajuda pelo menu de Minha conta
- **GIVEN** uma pessoa autenticada com o menu de Minha conta aberto
- **WHEN** ela toca em "Ajuda"
- **THEN** o site de ajuda abre fora do app e o evento `help_open` é enviado com `source` igual a `account`

#### Scenario: Ajuda pelo menu Mais no celular
- **GIVEN** uma pessoa autenticada em largura menor que 768 px com o menu Mais aberto
- **WHEN** ela toca em "Ajuda"
- **THEN** o site de ajuda abre fora do app e o evento `help_open` é enviado com `source` igual a `more_menu`

#### Scenario: Medição desligada
- **GIVEN** uma pessoa que desligou a medição em Minha conta
- **WHEN** ela toca em "Ajuda"
- **THEN** o site abre e nenhum evento é enviado
