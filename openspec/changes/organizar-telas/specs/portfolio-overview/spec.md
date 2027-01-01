# Spec Delta: portfolio-overview

## MODIFIED Requirements

### Requirement: Visão geral ordenada pela lente
A Visão geral MUST ter uma ordem padrão de blocos para cada visão, Técnica ou Fundamentos, e a visão MUST NOT remover nenhum bloco. A pessoa MAY organizar os blocos de cada visão, como definido em `shell-and-design-system`. Evolução do patrimônio e rentabilidade MUST ser blocos separados, cada um com o próprio período. No padrão, "Renda passiva" e "Risco" MUST ser vizinhos. Os dois MUST dividir a linha só quando cabem inteiros; senão, MUST ficar um embaixo do outro.

#### Scenario: Troca de lente
- **GIVEN** a Visão geral com a visão Fundamentos, sem arranjo próprio
- **WHEN** a pessoa escolhe a visão Técnica
- **THEN** rentabilidade, rentabilidade mensal e risco e retorno passam a vir antes de proventos e alocação
- **AND** todos os blocos da visão anterior continuam na página

#### Scenario: Ordem em Fundamentos
- **GIVEN** nenhum arranjo próprio na visão Fundamentos
- **WHEN** a Visão geral é exibida na visão Fundamentos, em qualquer largura
- **THEN** depois da evolução do patrimônio vêm, nesta ordem, proventos por mês, "Renda passiva", "Risco", alocação, posições, rentabilidade, risco e retorno, rentabilidade mensal e contribuição

#### Scenario: Ordem em Técnica
- **GIVEN** nenhum arranjo próprio na visão Técnica
- **WHEN** a Visão geral é exibida na visão Técnica, em qualquer largura
- **THEN** depois da evolução do patrimônio vêm, nesta ordem, rentabilidade, rentabilidade mensal, risco e retorno, contribuição, alocação, proventos por mês, "Risco", "Renda passiva" e posições

#### Scenario: Renda passiva e Risco sem espaço lado a lado
- **WHEN** a Visão geral é exibida numa janela de 1440 ou de 1920 px com a barra lateral aberta, em qualquer das duas visões
- **THEN** "Renda passiva" e "Risco" ocupam a largura toda, um logo depois do outro, na ordem de leitura do arranjo

#### Scenario: Arranjo próprio numa visão
- **GIVEN** a pessoa moveu alocação para o início e ocultou contribuição na visão Fundamentos
- **WHEN** a Visão geral é exibida na visão Fundamentos
- **THEN** alocação vem logo depois da evolução do patrimônio e contribuição não aparece
- **AND** a visão Técnica continua com o padrão dela
