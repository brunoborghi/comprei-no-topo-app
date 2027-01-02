# CntArrangingRaioX

O Raio-X, o detalhe de um ativo, com o modo Organizar aberto. É uma peça só do catálogo, e mostra o que muda com o tipo do ativo.

![CntArrangingRaioX no tema claro: o Raio-X no modo Organizar, em Fundamentos e Técnica, nas larguras padrão e em meia largura, com fundo imobiliário, renda fixa e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranging-raio-x-claro.png#only-light)
![CntArrangingRaioX no tema escuro: o Raio-X no modo Organizar, em Fundamentos e Técnica, nas larguras padrão e em meia largura, com fundo imobiliário, renda fixa e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranging-raio-x-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangingraiox%2Festados)

## Anatomia

1. **Alto do painel:** o ativo e o preço, fixos.
2. **Abas:** Técnica, Fundamentos, Proventos e Movimentações. Mudam de ordem e não se ocultam.
3. **Blocos da aba aberta.**

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Fundamentos e Técnica | A ordem padrão de cada visão |
| Em meia largura | Cada bloco que aceita meia, aos pares. Os demais continuam inteiros |
| Fundo imobiliário | O bloco próprio do fundo entra |
| Renda fixa, sem visão | O arranjo é um só, e não um por visão |
| Celular, 390 px | Uma coluna |

`kind` escolhe o tipo do ativo, `lens` a visão e `half` a meia largura.

O arranjo é por aba e vale para todos os ativos. Um bloco que o ativo não tem fica fora da tela e não conta como oculto. O gráfico de preço, a rentabilidade mensal, os resultados, o fundo imobiliário, a análise e o controle só existem na largura inteira.

## Quando usar e quando não usar

Use para:

- conferir o modo ao mudar um bloco do Raio-X, com cada tipo de ativo.

Não use para:

- montar a tela: declare o bloco em `RaioXSurfaces`;
- conferir o conteúdo do bloco: abra a história dele.

## Acessibilidade

- **Teclado, leitor de tela e alvos:** os de [CntArrangeBoard](cnt-arrange-board.md).
- **Ordem de leitura:** alto, abas e blocos na ordem da pessoa.

## Código

- Demonstração e história: [arrange_assets.dart](../../../../lib/widgetbook/stories/arrange_assets.dart)
- Blocos da tela: [assets_surfaces.dart](../../../../lib/features/assets/presentation/assets_surfaces.dart), em `RaioXSurfaces`

## Relacionados

- [CntArrangingAssets](cnt-arranging-assets.md): a lista de onde se abre o Raio-X.
- [showCntRightDrawer](../camadas/show-cnt-right-drawer.md): a camada em que ele abre, a partir de Meus ativos.

Conferido em 2027-01-02.
