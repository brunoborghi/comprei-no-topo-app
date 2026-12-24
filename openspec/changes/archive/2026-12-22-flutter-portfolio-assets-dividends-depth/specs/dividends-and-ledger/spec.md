# Spec Delta: dividends-and-ledger

## ADDED Requirements

### Requirement: Seletor de anos e comparação livre
A análise de Proventos MUST oferecer todos os anos com dado consolidado, inclusive anteriores a 2025. O usuário MUST poder comparar quaisquer dois anos disponíveis, no modo anual e no modo mensal. Séries sintéticas de demonstração MUST NOT substituir a série consolidada quando ela existir.

#### Scenario: Abrir um ano anterior a 2025
- **GIVEN** a série consolidada contém proventos de 2023 e 2024
- **WHEN** o usuário abre `Proventos e Extrato`
- **THEN** 2023 e 2024 aparecem no seletor de ano
- **AND** escolher 2023 atualiza KPIs, heatmap, classe e ranking para esse ano

#### Scenario: Comparar dois anos quaisquer
- **GIVEN** dados de 2022 e 2025
- **WHEN** o usuário escolhe comparar 2022 com 2025
- **THEN** o gráfico mensal e o anual mostram as duas séries reais desses anos

### Requirement: Proventos por classe a partir da renda recebida
O card `Proventos por Classe` MUST somar a renda recebida do ano selecionado agrupada por classe. A projeção por DY MUST NOT ser a fonte desse card. Se não houver renda recebida no ano, o card MUST mostrar empty state honesto.

#### Scenario: Classe com pagamentos no ano
- **GIVEN** FIIs e Ações BR pagaram proventos no ano selecionado
- **WHEN** o card de classe renderiza
- **THEN** cada classe mostra o total recebido e o percentual sobre o total do ano
- **AND** o card não fica vazio só porque `dy12m` está ausente

### Requirement: Filtros do ranking de pagadores
O ranking de top pagadores MUST permitir filtrar por classe, período e status recebido/anunciado, e MUST permitir ordenar por valor, participação, DY ou YoC. A lista MUST paginar quando exceder o lote.

#### Scenario: Filtrar pagadores por classe
- **GIVEN** o ranking com pagadores de FIIs e Ações BR
- **WHEN** o usuário filtra a classe FIIs
- **THEN** só tickers de FIIs permanecem no ranking, reordenados pelo critério ativo

### Requirement: Extrato e heatmap paginados
O extrato e o heatmap de Proventos MUST paginar listas longas com pager em `>= 768px` e lazy load em `< 768px`, preservando filtros de grupo, mês e busca.

#### Scenario: Extrato com mais de um lote
- **GIVEN** um extrato filtrado com 45 lançamentos no desktop
- **WHEN** a aba Extrato renderiza
- **THEN** a primeira página mostra 20 lançamentos e o total 45 permanece visível
