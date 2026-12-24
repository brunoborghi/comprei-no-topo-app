# Spec Delta: app-branding-and-splash

## ADDED Requirements

### Requirement: Viewport web ativo no primeiro acesso
O documento web de produção MUST declarar o viewport do dispositivo. O login e o shell MUST usar a largura real da tela, sem depender de um viewport comentado.

#### Scenario: Abrir o app web no telefone
- **GIVEN** o app web aberto num telefone
- **WHEN** o login ou o shell renderiza
- **THEN** o layout usa a largura do dispositivo
- **AND** o CTA de Google e a barra inferior permanecem alcançáveis
