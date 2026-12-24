## ADDED Requirements

### Requirement: Cotações, macroeconomia, Focus, Tesouro e fluxo
Cada série SHALL informar sua própria origem e referência temporal e distinguir estimativa, negociação, observação e coleta.

#### Scenario: Uma única série foi atualizada e as outras usam referência ou estão vencidas
- **WHEN** uma única série foi atualizada e as outras usam referência ou estão vencidas
- **THEN** o carimbo recente só vale para a série correspondente e nenhuma referência vira cotação operacional

#### Scenario: Faltam preços de comparação ou dois intervalos têm frequências incompatíveis
- **WHEN** faltam preços de comparação ou dois intervalos têm frequências incompatíveis
- **THEN** a variação fica indisponível sem inventar zero, enquanto uma variação medida de zero é mantida

#### Scenario: Mudança de ano no Focus
- **WHEN** a fonte publica um horizonte posterior a 2029 com apenas três observações semanais
- **THEN** o novo ano é consultável e o histórico mostra somente as semanas realmente disponíveis
