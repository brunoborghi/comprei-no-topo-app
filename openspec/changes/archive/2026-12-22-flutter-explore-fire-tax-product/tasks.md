# Tasks: Explorar, FIRE e Imposto de Renda como produto

## 1. Explorar com catálogo real

- [x] 1.1 Fazer Screener, FIIs e Comparador lerem o catálogo autenticado, sem a lista sintética de produção; verificar com teste de cubit/widget em que FIIs vêm de `market=fiis` e o screener mostra itens do catálogo.
- [x] 1.2 Paginar Screener e FIIs com lote 20; verificar com widget test desktop de 25 itens mostrando 20 na primeira página e total 25.
- [x] 1.3 Iniciar o comparador vazio; verificar com widget test em que `ITUB4` e `BBAS3` não aparecem pré-selecionados e o empty state pede de 1 a 4 ativos.

## 2. Número Mágico

- [x] 2.1 Incluir pagadores com histórico de proventos mesmo sem `dy12m > 2`; verificar com teste de domínio/widget em que um FII com histórico e DY nulo aparece no grid.
- [x] 2.2 Mostrar empty state quando não houver pagador elegível; verificar com widget test sem cards zerados.

## 3. Imposto de Renda

- [x] 3.1 Filtrar DARF, isenção e Bens e Direitos pelo ano selecionado; verificar com teste de cubit/use case em que 2025 não mistura vendas de 2026.
- [x] 3.2 Exibir premissas visíveis e o aviso de simulação; verificar com widget test da faixa de isenção de R$ 20 mil, alíquotas e texto de que não é parecer fiscal.
- [x] 3.3 Paginar DARF e Bens e Direitos e usar a largura útil; verificar com widget test desktop de 25 linhas mostrando 20 na primeira página.

## 4. Integração

- [x] 4.1 Rodar `flutter analyze --no-pub` e `flutter test --no-pub` com 0 issues e 100% verde.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Implementar depois de `flutter-ux-foundation-pagination-charts-live-quotes`. Reusar hidratação de ativo novo quando DY/histórico ainda não tiverem chegado.
