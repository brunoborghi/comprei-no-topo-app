# Spec Delta: shell-and-design-system

## ADDED Requirements

### Requirement: Recalcular carteira no menu do usuário
O menu do usuário (`Conta, Nuvem & Preferências`) MUST oferecer a ação `Recalcular carteira` para a sessão autenticada. A ação MUST chamar `POST /api/v1/portfolio/reconcile` da carteira corrente e MUST permanecer distinta de `Forçar sincronização de cotações`.

#### Scenario: Investidor recalcula pelo menu do usuário
- **GIVEN** uma sessão autenticada com carteira carregada
- **WHEN** o usuário abre o menu da conta e aciona `Recalcular carteira`
- **THEN** o app dispara a reconciliação da própria carteira, atualiza o snapshot consolidado e mantém `Forçar sincronização de cotações` como ação separada

#### Scenario: Menu do usuário no mobile chega ao Recalcular
- **GIVEN** o app em viewport `< 768px`
- **WHEN** o usuário abre `Mais` e depois `Conta e Nuvem`
- **THEN** o sheet `Conta, Nuvem & Preferências` exibe `Recalcular carteira` visível e acionável
