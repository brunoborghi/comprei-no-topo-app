# Spec Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Rentabilidade de classe listada exibida a partir do BFF corrigido
O cabeçalho de classe em `Meus Ativos` MUST exibir `Var.` e `Rent.` das classes listadas (`FIIs`, `Ações BR`, `Stocks EUA`, `BDRs`, `Cripto`) exclusivamente a partir de `classSummaries` do BFF após a reconciliação. A `Rent.` MUST permanecer distinta da `Var.` quando o TWR da classe divergir do retorno sobre o custo remanescente.

#### Scenario: Cabeçalho de FIIs após reconciliação
- **GIVEN** um snapshot consolidado em que a classe `FIIs` possui `variationPct` negativa e `profitabilityPct` positiva
- **WHEN** o usuário abre `Meus Ativos` agrupado por classe
- **THEN** o cabeçalho de `FIIs` mostra a variação negativa e a rentabilidade positiva vindas do BFF, sem recalcular TWR no cliente
