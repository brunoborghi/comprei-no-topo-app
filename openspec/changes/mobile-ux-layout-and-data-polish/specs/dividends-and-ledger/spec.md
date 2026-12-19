# Spec Delta: dividends-and-ledger

## ADDED Requirements

### Requirement: Densidade Mobile de KPIs e Cards de Fluxo em Proventos e Extrato
A tela `Proventos e Extrato` em viewports mobile (`< 768px`) MUST compactar os 4 KPIs principais em grade `2x2` acima do bloco `Provisionados` para aproximar o gráfico mensal da primeira dobra, e os cards de resumo da aba `Extrato & Fluxos` MUST ocupar 100% da largura disponível.

#### Scenario: Grade 2x2 de KPIs no topo de Proventos no mobile
- **GIVEN** o usuário acessa `Proventos e Extrato` em viewport `< 768px`
- **WHEN** o resumo superior é renderizado
- **THEN** os 4 KPIs principais (`Recebido`, `Média mensal`, `Yield on Cost`, `Renda diária média`) MUST ser exibidos em grade `2x2` compacta com formatação decimal `pt_BR`
- **AND** o bloco `Provisionados (separados)` MUST aparecer em faixa compacta full-width logo abaixo, reduzindo o scroll até o gráfico `Evolução Mensal de Proventos`.

#### Scenario: Cards de resumo de fluxo em largura total em Extrato & Fluxos
- **GIVEN** o usuário seleciona a sub-aba `Extrato & Fluxos` em viewport `< 768px`
- **WHEN** os cards `Aportes & Compras`, `Retiradas & Vendas` e `Fluxo Líquido` são renderizados
- **THEN** eles MUST preencher 100% da largura útil em arranjo `2+1` (`Aportes & Compras` e `Retiradas & Vendas` lado a lado + `Fluxo Líquido` em largura total abaixo), sem espaço vazio à direita.
