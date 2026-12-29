# Spec Delta: assets-and-custom-curves

## MODIFIED Requirements

### Requirement: Rentabilidade de classe listada exibida a partir do BFF corrigido
O cabeçalho de classe em `Meus ativos` MUST exibir o resultado sobre o custo das classes listadas (`FIIs`, `Ações BR`, `Stocks EUA`, `BDRs`, `Cripto`) a partir de `classSummaries`, e a rentabilidade conforme `Rentabilidade da classe pelo resumo gerencial`, com `classSummaries` como fonte quando o relatório não traz `managementScope.classes`. Os dois números MUST permanecer distintos quando divergirem. O cliente MUST NOT recalcular TWR.

#### Scenario: Cabeçalho de FIIs após reconciliação
- **GIVEN** um snapshot consolidado em que a classe `FIIs` tem resultado sobre o custo negativo e rentabilidade positiva
- **WHEN** o usuário abre `Meus ativos` agrupado por classe
- **THEN** o cabeçalho de `FIIs` mostra os dois números vindos da API, cada um com o próprio sinal
