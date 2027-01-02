# CntArrangingBench

A Tabela, a lista densa de Meus ativos, com o modo Organizar aberto. É uma peça só do catálogo.

![CntArrangingBench no tema claro: a Tabela de Meus ativos no modo Organizar, com a faixa de colunas acima dela](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranging-bench-claro.png#only-light)
![CntArrangingBench no tema escuro: a Tabela de Meus ativos no modo Organizar, com a faixa de colunas acima dela](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranging-bench-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangingbench%2Festados)

## Anatomia

1. **Faixa de colunas:** cada coluna é um item com alça, acima da tabela.
2. **Coluna Ativo:** fixa. Não está na faixa.
3. **Tabela:** segue a ordem da faixa.

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| A partir de 1200 px | As colunas na ordem da faixa |

A Tabela só existe a partir de 1200 px. Abaixo disso, Meus ativos mostra a lista. Cada visão, Técnica ou Fundamentos, guarda a própria ordem de colunas.

## Quando usar e quando não usar

Use para:

- conferir o modo ao criar ou renomear uma coluna.

Não use para:

- montar a tela: declare a coluna junto das outras;
- escolher colunas fora do modo: isso é do seletor, mostrado em `CntArrangingColumns`.

## Acessibilidade

- **Teclado, leitor de tela e alvos:** os da alça, em [CntArrangeBoard](cnt-arrange-board.md).
- **Ordem de leitura:** a faixa vem antes da tabela.

## Código

- Demonstração e história: [arrange_assets.dart](../../../../lib/widgetbook/stories/arrange_assets.dart)
- Colunas: [assets_surfaces.dart](../../../../lib/features/assets/presentation/assets_surfaces.dart), em `BenchLayout`

## Relacionados

- [CntArrangingAssets](cnt-arranging-assets.md): a mesma tela, em lista.

Conferido em 2027-01-02.
