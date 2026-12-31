# Tarefas: Fundamentos pela BRAPI (app)

Ler `proposal.md` e `design.md` desta pasta e `brapi-fundamentos/design.md` em `comprei-no-topo-api`. As tarefas da API estão lá. Cada onda é um PR, depois da onda de mesmo número da API publicada.

Aceite comum: o bloco "Validação" de `design.md`.

## 0. Onda 0 · Dados e encaixes (sozinha)

- [x] 0.1 Contrato: `openapi.yaml`, captura e SHA-256.
- [x] 0.2 Testes e código de modelos, fonte de dados, repositório e casos de uso.
- [x] 0.3 `CntTerm` novos, com ajuda e busca.
- [x] 0.4 Encaixes no Raio-X e no Risco, sem mudar o que já aparece.
- [x] 0.5 Aceite comum.

## 1. Onda 1 · Resultados (em paralelo com 2 a 5)

- [ ] 1.1 Testes de bloco e de widget: anual, trimestral, banco, vazio, falha.
- [ ] 1.2 Seção, gráfico, `CntPayoutBar` e origem `brapi` no comparador.
- [ ] 1.3 Widgetbook e aceite comum.

## 2. Onda 2 · Raio-X de FII

- [ ] 2.1 Testes de bloco e de widget: tijolo, papel, sem histórico, falha.
- [ ] 2.2 `fii_insight_section.dart` e `fii_insight_bloc.dart`.
- [ ] 2.3 Widgetbook e aceite comum.

## 3. Onda 3 · Buscador

- [ ] 3.1 Testes: filtro vira pedido, espera de 400 ms, cancelamento, paginação, filtro sem resultado.
- [ ] 3.2 Buscador e lista de FIIs no servidor.
- [ ] 3.3 Remover `load_explore_profiles.dart`, `reference_securities.dart` e `ExploreCatalogService.filter`; `marketReferenceAsset()` pelo perfil da API.
- [ ] 3.4 Widgetbook e aceite comum.

## 4. Onda 4 · Exposição real

- [x] 4.1 Testes: direta e por fundo, fundo sem composição, carteira sem fundos, valores ocultos.
- [x] 4.2 Bloco e tela.
- [x] 4.3 Widgetbook e aceite comum.

## 5. Onda 5 · Indicadores

- [x] 5.1 Testes: indicador presente, ausente, restrito, divergente.
- [x] 5.2 Raio-X e colunas de Meus ativos.
- [x] 5.3 Atualizar `docs/design-system/pendencias.md`: riscar o que esta mudança fechou.
- [x] 5.4 Aceite comum.
