# Proposal: Profundidade de Carteira, Ativos e Proventos no Flutter

## Why

Na Visão Geral as maiores altas e baixas mostram só 3 ativos e não acompanham o pregão. Meus Ativos espreme a lista ao lado do Raio-X, e o Raio-X despeja todas as movimentações. Em Proventos o seletor para em 2025/2026, a distribuição por classe projeta DY em vez da renda recebida, e o ranking de pagadores não tem filtro.

## What Changes

- Mostrar pelo menos 5 maiores altas e 5 maiores baixas, atualizadas pelo pulse de cotações da fundação.
- **BREAKING** (layout): Meus Ativos passa a ocupar a largura toda. O Raio-X abre em drawer direito no desktop/tablet e em página cheia no mobile.
- Paginar movimentações do Raio-X, extrato e heatmap de proventos com o contrato de `list-pagination`.
- Liberar anos de proventos a partir do primeiro ano com dado e comparar quaisquer dois anos.
- Corrigir Proventos por Classe para a renda recebida por classe.
- Dar filtros ao ranking de pagadores (classe, período, recebido/anunciado, ordenação).
- Ao incluir um ativo novo, disparar cotação, logo, perfil, eventos e reconciliação.

## Capabilities

### New Capabilities

*(Nenhuma.)*

### Modified Capabilities

- `portfolio-overview`: maiores altas e baixas MUST listar no mínimo 5 ativos de cada lado e acompanhar o pulse de cotações.
- `assets-and-custom-curves`: a lista de Meus Ativos MUST ocupar a largura disponível; o Raio-X MUST abrir em drawer ou página dedicada; a inclusão de ativo MUST hidratar mercado e eventos.
- `dividends-and-ledger`: análise MUST permitir anos anteriores e comparação livre; classe MUST refletir renda recebida; top pagadores MUST aceitar filtros; listas longas MUST paginar.

## Impact

- **`comprei-no-topo-app`:** overview movers, `assets_page.dart`, `security_raiox_pane.dart`, `dividends_ledger_page.dart`, analytics de proventos, fluxo de lançamento/importação, testes.
- **API:** reutilizar `GET /api/market/quotes`, `profile`, `events` e `POST /api/v1/portfolio/reconcile`. Sem novo motor de origem de dados.
- **Dependência:** `flutter-ux-foundation-pagination-charts-live-quotes`.
- **Paralelo:** números de DY/proventos podem oscilar enquanto a frente de dados redefine fontes; a UI MUST usar a série consolidada disponível e empty state honesto.
