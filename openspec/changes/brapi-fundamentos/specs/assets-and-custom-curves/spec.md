# Spec Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Resultados anuais e trimestrais no Raio-X
O Raio-X de uma ação da B3 SHALL mostrar DRE, balanço e fluxo de caixa por exercício e por trimestre, com a escolha entre Anual e Trimestral, e SHALL mostrar "—" com o motivo no indicador que a API devolver ausente.

#### Scenario: Troca para trimestral
- **WHEN** o titular escolhe Trimestral
- **THEN** as tabelas e o gráfico passam a mostrar os trimestres devolvidos pela API

#### Scenario: Banco
- **WHEN** a API devolve ROIC ausente com o motivo
- **THEN** o ROIC aparece como "—"
- **AND** a ajuda do indicador mostra o motivo

#### Scenario: Sem demonstrações
- **WHEN** a API responde que o ativo não tem demonstrações
- **THEN** a seção mostra o estado vazio, sem tabela zerada

### Requirement: Leitura de fundo imobiliário no Raio-X
O Raio-X de um FII SHALL mostrar os indicadores do fundo, o histórico mensal de P/VP e DY, a vacância, os imóveis e a alocação, cada bloco com a data de referência.

#### Scenario: Fundo de tijolo
- **WHEN** a API devolve vacância e imóveis
- **THEN** a seção mostra os cinco blocos, e a tabela de imóveis vem ordenada pelo peso na receita

#### Scenario: Fundo de papel
- **WHEN** a API devolve a vacância ausente com o motivo `no_properties`
- **THEN** os blocos Vacância física e Imóveis não aparecem
- **AND** os demais blocos aparecem

#### Scenario: Vacância do gestor e do informe
- **WHEN** a leitura por ativo traz a vacância do relatório do gestor e a leitura do fundo traz a do informe trimestral
- **THEN** Valuation mostra "Vacância financeira", com "Relatório do gestor", e a seção mostra "Vacância física", com a data de referência

#### Scenario: Mesma vacância nas duas leituras
- **WHEN** a leitura por ativo traz a vacância da BRAPI, retém o indicador ou não o traz, e a leitura do fundo tem a taxa
- **THEN** Valuation repete o número da seção, como "Vacância física", com a data de referência dele

#### Scenario: DY só na leitura do fundo
- **WHEN** a leitura por ativo não traz o DY e a leitura do fundo traz
- **THEN** Valuation, Dividendos e Magic Number usam o DY do fundo, e Valuation mostra a data de referência dele
- **AND** "Sem dado na fonte" só aparece quando nenhuma das leituras tem o número

#### Scenario: Tela estreita
- **WHEN** a largura é menor que 768 px
- **THEN** Imóveis e Alocação abrem recolhidos

### Requirement: Indicadores da posição vindos da API
O Raio-X e a visão Fundamentos de Meus ativos SHALL mostrar os indicadores devolvidos pela API para cada posição, e SHALL NOT fixar indicador como ausente quando a API o devolver.

#### Scenario: EV/EBITDA disponível
- **WHEN** a API devolve o EV/EBITDA de uma ação em carteira
- **THEN** o Raio-X mostra o valor

#### Scenario: Indicador divergente
- **WHEN** a API marca o P/L como divergente na conferência
- **THEN** o P/L aparece com o valor da API
- **AND** a ajuda diz que a conferência interna difere

### Requirement: Ativo fora da carteira sem dado fixo
O Raio-X de um ativo fora da carteira SHALL usar o perfil devolvido pela API. O app SHALL NOT trazer preço ou indicador de ativo escrito no código.

#### Scenario: Perfil indisponível
- **WHEN** a API não devolve o perfil do ativo
- **THEN** o Raio-X abre com o nome e a classe do catálogo
- **AND** preço e indicadores aparecem como "—"
