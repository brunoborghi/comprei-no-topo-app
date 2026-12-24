# Spec Delta: auth-and-sync

## MODIFIED Requirements

### Requirement: Modo Visitante Local e Upgrade Transparente para Nuvem
The system MUST require Google sign-in before portfolio reads, Firestore access, or `/api/*` calls. There MUST be no guest mode. After authentication, allowlist and `GET /api/auth/me` continue to gate the workspace. Local data from an earlier session MAY migrate on the first successful login.

#### Scenario: Primeiro login com migração atômica
- GIVEN a user has local portfolio data and signs in with Google for the first time
- WHEN no document exists at `/users/{uid}` in the named Firestore database
- THEN the app MUST atomically migrate profile preferences, `assets`, `transactions`, `customProducts`, and `priceAlerts` in a batched write (`WriteBatch`)
- AND stamp every document with `ownerId: uid`, `createdAt`, and `updatedAt`.

#### Scenario: Login em novo dispositivo (Web <-> Flutter)
- GIVEN a user signs in with a Google account that already has `/users/{uid}` populated
- WHEN the auth state resolves
- THEN the app MUST hydrate profile, `assets`, `transactions`, `customProducts`, and `priceAlerts` using bounded reads (`where('ownerId', isEqualTo: uid)` + `limit`)
- AND recalculate portfolio weights deterministically.

#### Scenario: Visitante não entra na carteira
- **GIVEN** nenhuma sessão autenticada
- **WHEN** o app resolve o estado inicial
- **THEN** a pessoa permanece no login gate
- **AND** a interface não oferece modo visitante
