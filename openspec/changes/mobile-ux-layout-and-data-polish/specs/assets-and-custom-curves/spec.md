# Spec Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Ergonomia do Raio-X do Ativo no Mobile
A tela de detalhes do ativo (`SecurityRaioXPane`) em viewports mobile (`< 768px`) MUST renderizar o cabeçalho, a faixa de posição e os cards de valuation sem overflow horizontal, sem truncamento do preço atual e sem botão flutuante sobreposto ao conteúdo.

#### Scenario: Cabeçalho do ativo e faixa de posição sem overflow ou corte
- **GIVEN** o usuário abre o Raio-X de um ativo (ex.: `HGLG11`) em viewport `< 768px`
- **WHEN** o cabeçalho com preço, `Score` e `DY 12m` e a faixa `Preço médio vs Atual` são renderizados
- **THEN** os metadados do cabeçalho MUST quebrar linha de forma limpa sem gerar `RenderFlex` overflow
- **AND** tanto o preço médio quanto o preço atual MUST ser exibidos integralmente sem reticências (`...`).

#### Scenario: Cards de Valuation em largura total e ausência de FAB redundante
- **GIVEN** o usuário rola a aba `Valuation, Checklist & IA` no Raio-X de um ativo em viewport `< 768px`
- **WHEN** os cards `Preço Teto (Bazin)`, `Valor Patrimonial / Graham` e `Checklist Fundamentalista Automático` são exibidos
- **THEN** ambos os cards de valuation MUST ocupar 100% da largura disponível (`CrossAxisAlignment.stretch`)
- **AND** a tela MUST NOT exibir botão flutuante (`FAB`) redundante sobrepondo os itens do checklist, mantendo o lançamento acessível pelo botão `+ Lançar` do cabeçalho e pelo `+` da AppBar.
