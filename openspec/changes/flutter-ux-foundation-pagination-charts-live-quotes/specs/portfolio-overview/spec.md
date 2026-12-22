# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Pulse de cotações enquanto a Visão Geral estiver visível
Enquanto a Visão Geral estiver visível, o app MUST atualizar as cotações dos ativos listados e dos índices de referência em intervalo de 15 segundos. O pulse MUST pausar quando o app ou a aba estiver em background e MUST retomar ao voltar ao primeiro plano. Ativos de curva customizada (`Previdência / Outros`, Tesouro e Renda Fixa) MUST permanecer intocados pelas cotações de bolsa.

#### Scenario: Oscilação diária acompanha o pregão
- **GIVEN** a Visão Geral aberta com ativos listados e pregão em andamento
- **WHEN** passam 15 segundos com a tela visível
- **THEN** preços, saldos, pesos e a variação diária são recalculados com as cotações mais recentes de `GET /api/market/quotes`

#### Scenario: Pulse pausa em background
- **GIVEN** o pulse de cotações ativo na Visão Geral
- **WHEN** o app ou a aba vai para background
- **THEN** novas buscas de cotação param
- **AND** ao retornar ao primeiro plano o pulse retoma e busca cotações imediatamente
