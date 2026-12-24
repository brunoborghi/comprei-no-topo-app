## ADDED Requirements

### Requirement: Jornada de risco, metas e simulações
A tela SHALL separar Risco, Metas, Notas por ativo e Simulações e compartilhar o editor de metas por classe com a Visão Geral.

#### Scenario: Leitura parcial da carteira
- **WHEN** a carteira ainda não foi confirmada
- **THEN** usar o skeleton oficial na carga inicial, manter a carteira já obtida ao atualizar e oferecer nova tentativa em falhas
- **AND** distinguir ausência de dados de risco de um resultado medido igual a zero

#### Scenario: Comparar exposições
- **WHEN** a pessoa consulta Risco
- **THEN** mostrar a concentração, o HHI e as cinco maiores posições com escala explícita
- **AND** permitir selecionar pares da matriz e identificar seu caráter ilustrativo

#### Scenario: Editar metas por classe
- **WHEN** uma edição deixa o total fora da tolerância de 100%
- **THEN** mostrar a soma, impedir o salvamento e oferecer normalização ou restauração
- **AND** cancelar restaura os valores confirmados e salvar não gera movimentos financeiros

#### Scenario: Prévia e confirmação de notas
- **WHEN** a pessoa altera a nota ou o aporte simulado
- **THEN** recalcular os pesos e distribuir os centavos sem gravar durante a prévia
- **AND** salvar o conjunto uma vez por confirmação e manter o rascunho disponível após falha

#### Scenario: Testar cenários sem beta
- **WHEN** a pessoa escolhe uma queda de mercado ou alta da taxa de juros
- **THEN** informar as classes expostas, as hipóteses, o impacto e o patrimônio simulado
- **AND** identificar a duração assumida e preservar as metas, notas e posições reais
