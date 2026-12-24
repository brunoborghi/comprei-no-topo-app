## ADDED Requirements

### Requirement: Matriz fiscal e contenção de resultados indevidos
A simulação SHALL distinguir produto sem regra, dado incompleto e zero confirmado, preservando as salvaguardas de renda fixa no relatório e na exportação.

#### Scenario: Uma carteira contém apenas produtos de renda fixa e Tesouro dos casos de homologação
- **WHEN** uma carteira contém apenas produtos de renda fixa e Tesouro dos casos de homologação
- **THEN** o fluxo mensal de renda variável não cria DARF nem pendência desses produtos e o CSV mantém a separação

#### Scenario: Um CDB com unidades internas aparece em Bens e Direitos
- **WHEN** um CDB com unidades internas aparece em Bens e Direitos
- **THEN** a descrição e a cópia não apresentam unidades ou preço médio e a quantidade anual exportada fica vazia, preservando o lançamento

#### Scenario: Ausência de regra aprovada
- **WHEN** o exercício escolhido não possui regra homologada para a combinação de classe e modalidade
- **THEN** o relatório sinaliza revisão necessária sem concluir saldo devido, quitação ou isenção
