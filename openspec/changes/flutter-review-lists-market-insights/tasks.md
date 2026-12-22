# Tasks: Revisão de listas, mercado, Focus, calendário e carregamento

## 1. Contratos e API

- [ ] 1.1 Expor `y2028` e `y2029` em `GET /api/market/macro` e atualizar `openspec/contracts/openapi.yaml`; verificar com teste de que um snapshot Focus com esses anos chega no payload.
- [ ] 1.2 Fazer `GET /api/market/calendar` devolver Copom, Fed, balanços e datas-com, e aceitar os tickers da carteira; verificar com teste de calendário contendo as quatro origens.
- [ ] 1.3 Garantir que `GET /api/market/news` devolve `total` do feed deduplicado; verificar com teste de segunda página em `limit=10` e `total=45`.

## 2. Listas, pager e shell

- [ ] 2.1 Mudar o lote padrão para 10, persistir a quantidade por página e desenhar o pager com fonte menor e janela de páginas; verificar com widget test de 47 itens, troca para 20 e botões numerados.
- [ ] 2.2 Tirar a paginação e as faixas `Outros Ativos` e `Importar / Exportar` de `Meus Ativos`, e subir a tipografia da lista ao piso da identidade; verificar com widget test de 39 posições sem pager.
- [ ] 2.3 Remover as linhas do header e da faixa da marca; verificar com widget test do shell claro em 1200px de que essas bordas não aparecem.
- [ ] 2.4 Ajustar a grade de KPI de `Risco e Metas` para a largura útil; verificar com widget test em viewport médio de que dois cards cabem lado a lado.

## 3. Mercado, notícias, Focus, calendário e fluxo

- [ ] 3.1 Mostrar no filtro da carteira só ticker e variação, sem paginação, usando a variação do dia com mercado aberto e a do último fechamento com mercado fechado; verificar com widget test dos dois estados.
- [ ] 3.2 Fazer a faixa de referência aplicar a seleção com o gráfico aberto e buscar as cotações escolhidas; verificar com widget test que confirma Nasdaq e vê o item na faixa.
- [ ] 3.3 Paginar notícias pelo total real do feed; verificar com widget test em que o badge e o pager usam o total filtrado, não 100 fixo.
- [ ] 3.4 Renderizar Focus 2026–2029 com cards legíveis; verificar com widget test de um indicador com os quatro anos.
- [ ] 3.5 Enviar os tickers da carteira ao calendário e filtrar Copom, Fed, balanços e datas-com; verificar com widget test das quatro categorias.
- [ ] 3.6 Acrescentar ao Fluxo B3 saldo por perfil, sequência recente e comparação com o intervalo anterior; verificar com teste de domínio sobre uma série de dois períodos.

## 4. Carregamento

- [ ] 4.1 Criar o skeleton e o componente de carregamento do design system e usá-los na primeira carga das superfícies revisadas; verificar com widget test de que a espera inicial mostra skeleton e a atualização preserva o dado já visível.

## 5. Integração

- [ ] 5.1 Rodar `flutter analyze --no-pub` e `flutter test --no-pub` com 0 issues e 100% verde.
- [ ] 5.2 Validar `openspec validate flutter-review-lists-market-insights` sem erro.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
