# Spec Delta: auth-and-security

## MODIFIED Requirements

### Requirement: Fintech Showcase Login Gate Experience
A entrada sem sessão MUST usar uma cena grafite nos dois temas. A partir de `768px`, título e cartão ficam lado a lado sobre a ilustração de ponta a ponta. No celular, a cena fica acima da folha. Cartão e folha seguem o tema ativo. O botão Google Sign-In com a marca oficial MUST ficar visível sem rolagem. A tela MUST NOT mostrar rentabilidade, ticker, valores de eixo, patrimônio fictício ou fundo violeta fora dos tokens.

#### Scenario: Ilustração opcional da marca
- **GIVEN** a entrada sem sessão
- **WHEN** a ilustração aparece
- **THEN** a linha marca a compra no pico, o topo anterior é tracejado com o nome "TOPO" e o vale é hachurado
- **AND** os cinco momentos nomeiam o que o app oferece em cada um
- **AND** a cena não contém números e é anunciada como ilustração

#### Scenario: Unauthenticated user views Login Gate on mobile or desktop
- **WHEN** no authenticated session exists
- **THEN** the app displays the Fintech Showcase Login Gate with the official Google Sign-In action and triggers no requests to `/api/market/*`, `/api/ai/*`, or Firestore prior to authentication
- **AND** the Google action is visible in the first viewport on mobile and on desktop
- **AND** the screen does not show a fabricated `12M` return

#### Scenario: Access above the story
- **GIVEN** a window at least `768px` wide
- **WHEN** the Login Gate is displayed
- **THEN** the access card sits at the right margin, above the illustration
- **AND** the illustration spans the full width of the window

#### Scenario: Non-allowlisted user receives HTTP 403
- **WHEN** a user signs in with a Google account not present in the server allowlist
- **THEN** the app renders the Restricted Access screen in the same editorial visual language showing the user email and a tactile sign-out action
