# 0009. TradingView local no mercado ao vivo e `fl_chart` no resto

Para quem vai desenhar ou alterar um gráfico. Ao fim, você sabe qual das duas bibliotecas usar.

- **Estado:** em vigor
- **Data:** 2026-12-22

## Contexto e problema

O app tem dois tipos de gráfico. O do mercado ao vivo mostra velas, indicadores e cursor, com atualização constante. Os demais são linhas, barras e roscas pequenas dentro de um card.

## Opções

- **TradingView Lightweight Charts em arquivo local, só no mercado ao vivo, e `fl_chart` no restante.** Escolhida.
- TradingView de um endereço externo ou em iframe remoto. Recusada: quebra por CORS, por política de conteúdo e sem rede.
- Syncfusion nos gráficos analíticos. Recusada: o app já usava `fl_chart`, e a licença da Syncfusion é comunitária ou comercial, com condições de elegibilidade.

## Decisão

O mercado ao vivo usa a versão 5 do Lightweight Charts, de licença Apache 2.0, embarcada em `assets/charts/`. Todo gráfico analítico usa `fl_chart`, de licença MIT.

## Consequências

- O gráfico do mercado roda numa página dentro do app: WebView no celular e iframe local na Web. O tema vai por mensagem.
- Na Web, o iframe precisa parar de receber o ponteiro quando há uma camada aberta por cima.
- Atualizar o Lightweight Charts é trocar o arquivo e rodar `tool/charts/tv_chart_check.cjs`.
- Dois desenhos diferentes precisam parecer um só. As cores vêm do mesmo tema.

## De onde veio

- [Regra 06](../../.agents/rules/06-charts-and-screen-parity.md).
- [Paginação, gráficos e cotações](../../openspec/changes/archive/2026-12-22-flutter-ux-foundation-pagination-charts-live-quotes/design.md), decisão 3.
- [Design system e licenças](../../openspec/changes/archive/2026-12-29-improve-portfolio-ux/design-system.md).

Conferido em 2027-01-02.
