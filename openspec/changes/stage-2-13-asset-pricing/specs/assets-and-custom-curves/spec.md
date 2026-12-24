## ADDED Requirements

### Requirement: Avaliação por classe e produtos personalizados
A avaliação SHALL expor base, moeda, data e método aplicáveis à classe sem substituir ausência por preço fictício ou saldo presumido.

#### Scenario: Um produto tem saldo manual e outra posição da mesma classe usa curva
- **WHEN** um produto tem saldo manual e outra posição da mesma classe usa curva
- **THEN** cada posição explica sua base, data e método e apenas a elegível recebe atualização automática

#### Scenario: O preço do título não foi publicado ou o custo está em moeda diferente do saldo
- **WHEN** o preço do título não foi publicado ou o custo está em moeda diferente do saldo
- **THEN** a API não substitui preço por custo nem calcula retorno com moedas incompatíveis

#### Scenario: Duas posições do mesmo emissor
- **WHEN** dois instrumentos privados têm vencimentos e taxas distintos e um recebe ajuste manual
- **THEN** a revisão afeta somente o contrato selecionado e conserva a trilha da avaliação anterior
