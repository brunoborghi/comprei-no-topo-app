# Tasks: Profundidade de Carteira, Ativos e Proventos no Flutter

## 1. Maiores altas e baixas

- [x] 1.1 Elevar o ranking de movers para até 5 altas e 5 baixas, ordenado pela variação diária; verificar com teste de valuation em carteira com 6 altas e 6 quedas.
- [x] 1.2 Fazer o card da Visão Geral reordenar com o pulse de cotações; verificar com widget/bloc test em que um tick de quote altera o top 5 sem refresh manual.

## 2. Meus Ativos e Raio-X

- [x] 2.1 Trocar o master-detail por lista full-width com filtros acima a partir de 768px; verificar com widget test em 1200px de que a lista ocupa a largura útil.
- [x] 2.2 Abrir o Raio-X em `showCntRightDrawer` no desktop/tablet e manter o drill-in no mobile; verificar com widget tests nos dois breakpoints.
- [x] 2.3 Paginar as movimentações do Raio-X; verificar com widget test de 35 lançamentos mostrando 20 na primeira página e o total 35.

## 3. Proventos

- [x] 3.1 Montar o seletor de anos a partir da série consolidada, inclusive anos anteriores a 2025; verificar com teste em que 2023 aparece e recalcula KPIs.
- [x] 3.2 Permitir comparar quaisquer dois anos disponíveis nos modos anual e mensal, sem série sintética quando houver dado real; verificar com teste 2022 vs 2025.
- [x] 3.3 Alimentar `Proventos por Classe` com a renda recebida por classe do ano; verificar com widget test em que o card preenche mesmo com `dy12m` nulo.
- [x] 3.4 Adicionar filtros e ordenação ao ranking de pagadores e paginar o resultado; verificar com widget test de filtro FIIs e de página 2.
- [x] 3.5 Paginar extrato e heatmap; verificar com widget test de extrato com 45 lançamentos no desktop.

## 4. Hidratação de ativo novo

- [x] 4.1 Após compra ou importação de ticker listado novo, buscar cotação, perfil e eventos e disparar reconcile; verificar com teste de bloc/cubit em que esses requests saem para o ticker novo.
- [x] 4.2 Mostrar estado de sincronização até cotação ou perfil chegar; verificar com widget test do rótulo de sincronização na linha do ativo.

## 5. Integração

- [x] 5.1 Rodar `flutter analyze --no-pub` e `flutter test --no-pub` com 0 issues e 100% verde.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Implementar depois de `flutter-ux-foundation-pagination-charts-live-quotes`.
