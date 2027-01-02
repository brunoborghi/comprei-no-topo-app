# CntArrangingAssets

Meus ativos com o modo Organizar aberto. É uma peça só do catálogo: mostra a tela de verdade, com dados fictícios, pronta para conferir.

![CntArrangingAssets no tema claro: Meus ativos no modo Organizar, no computador e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranging-assets-claro.png#only-light)
![CntArrangingAssets no tema escuro: Meus ativos no modo Organizar, no computador e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranging-assets-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangingassets%2Festados)

## Anatomia

1. **Aviso, frase de abertura e saldo:** fixos no alto.
2. **Blocos:** Alocação por classe, Último pregão e Caminhos.
3. **Lista de ativos:** sempre por último.

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Computador, 1200 px | Último pregão ao lado do saldo, quando há largura |
| Celular, 390 px | Uma coluna, com o saldo antes |

Aqui a pessoa muda a ordem e oculta. Não há escolha de largura: a grade tem uma coluna.

## Quando usar e quando não usar

Use para:

- conferir o modo ao mudar um bloco de Meus ativos.

Não use para:

- montar a tela: declare o bloco em `assetsSurface` e entregue a peça por [CntPageScaffold](cnt-page-scaffold.md);
- conferir a Tabela: use [CntArrangingBench](cnt-arranging-bench.md).

## Acessibilidade

- **Teclado, leitor de tela e alvos:** os de [CntArrangeBoard](cnt-arrange-board.md).
- **Ordem de leitura:** saldo, blocos na ordem da pessoa, lista.

## Código

- Demonstração e história: [arrange_assets.dart](../../../../lib/widgetbook/stories/arrange_assets.dart)
- Blocos da tela: [assets_surfaces.dart](../../../../lib/features/assets/presentation/assets_surfaces.dart)

## Relacionados

- [CntArrangingBench](cnt-arranging-bench.md): a Tabela da mesma tela.
- [CntArrangingRaioX](cnt-arranging-raio-x.md): o detalhe do ativo.

Conferido em 2027-01-02.
