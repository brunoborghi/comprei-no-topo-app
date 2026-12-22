# Proposal: Fundação Flutter de Paginação, Gráficos e Cotações ao Vivo

## Why

O app Flutter hoje despeja listas longas, desenha vários gráficos só com traço e busca cotações da carteira em disparos pontuais. Sem um vocabulário comum de página, gráfico e pulse de mercado, cada tela seguinte (Ativos, Proventos, Notícias, IR, Explorar) reimplementaria o mesmo limite de forma diferente.

## What Changes

- Introduzir paginação de plataforma: pager numerado em viewports `>= 768px` e lazy load em `< 768px`, com lote padrão de 20 itens.
- Unificar a linguagem visual dos gráficos analíticos: área com degradê quando a série for contínua, tooltip editorial alinhado à esquerda e hover magnético já existente.
- Criar um pulse compartilhado de cotações da carteira, visível enquanto a tela estiver ativa e pausado em background, para a Visão Geral e as superfícies que consomem `liveQuotes`.
- **Não** redesenhar ainda Meus Ativos, Proventos, Mercado, Notícias, Explorar, FIRE ou IR. Essas telas consomem a fundação nas changes seguintes.

## Capabilities

### New Capabilities

- `list-pagination`: contrato único de listas paginadas no Flutter, com pager no desktop/web e lazy load no mobile.

### Modified Capabilities

- `shell-and-design-system`: gráficos analíticos passam a ter preenchimento, tooltip editorial e a mesma cadência visual em todas as séries contínuas; o design system ganha os controles de paginação.
- `portfolio-overview`: a Visão Geral MUST atualizar cotações e deltas diários em intervalo enquanto estiver visível, em vez de um único fetch após o login.

## Impact

- **`comprei-no-topo-app`:** `lib/core/widgets/` (pager, lazy list, charts), `PortfolioBloc` / overview, testes de widget e de bloc.
- **API:** nenhuma nesta change. Paginação de notícias e catálogo entra nas changes de Mercado e Explorar.
- **Changes seguintes:** `flutter-portfolio-assets-dividends-depth`, `flutter-market-news-focus-treasury-calendar` e `flutter-explore-fire-tax-product` MUST reutilizar `CntPager` / lazy load e o pulse de cotações.
- **Paralelo:** a frente de origem de dados (B3/Yahoo/BCB) segue independente. Esta fundação consome os contratos atuais.
