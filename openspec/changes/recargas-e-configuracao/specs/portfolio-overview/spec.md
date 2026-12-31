# Spec Delta: portfolio-overview

## MODIFIED Requirements

### Requirement: Pulse de cotações enquanto a Visão Geral estiver visível
Enquanto a Visão Geral estiver visível, o app MUST atualizar as cotações dos ativos listados e dos índices de referência no intervalo configurado para o mercado de cada um, só com esse mercado aberto (`market-refresh`). O pulse MUST pausar quando o app ou a aba estiver em background e MUST retomar ao voltar ao primeiro plano. Ativos de curva customizada (`Previdência / Outros`, Tesouro e Renda Fixa) MUST permanecer intocados pelas cotações de bolsa.

#### Scenario: Oscilação diária acompanha o pregão
- **GIVEN** a Visão Geral aberta com ativos listados e pregão em andamento
- **WHEN** passa o intervalo configurado com a tela visível
- **THEN** preços, saldos, pesos e a variação diária são recalculados com as cotações mais recentes de `GET /api/market/quotes`

#### Scenario: Pulse pausa em background
- **GIVEN** o pulse de cotações ativo na Visão Geral
- **WHEN** o app ou a aba vai para background
- **THEN** novas buscas de cotação param
- **AND** ao retornar ao primeiro plano com o intervalo vencido e o mercado aberto, o pulse busca cotações imediatamente
