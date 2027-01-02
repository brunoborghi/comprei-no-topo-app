# CntPagedList

Lista longa. A partir de 768 px tem páginas numeradas; no celular, carrega mais itens conforme a pessoa rola.

![CntPagedList no tema claro: lista com páginas, no celular, sem resultado, carregando, com falha e com cabeçalho e total](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-paged-list-claro.png#only-light)
![CntPagedList no tema escuro: lista com páginas, no celular, sem resultado, carregando, com falha e com cabeçalho e total](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-paged-list-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntpagedlist%2Festados)

## Anatomia

1. **Cabeçalho**, opcional, com `header`. Só a partir de 768 px.
2. **Linhas**, montadas por `itemBuilder`.
3. **Total**, opcional, com `footer`.
4. **Paginador** (`CntPager`), a partir de 768 px.

`CntStickyEdges` segura o cabeçalho e o total à vista quando a página tem mais de 12 linhas. Serve também sozinho, em volta de qualquer conteúdo dentro de uma rolagem.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `pageSize` | Fixa o tamanho da página e tira a escolha da pessoa | Lista curta dentro de um card |
| Sem `pageSize` | A pessoa escolhe 10, 20 ou 50, e a escolha vale nas outras listas | Lista principal da tela |
| `filterKey` | Ao mudar, volta à primeira página | Lista com filtro ou busca |
| `shrinkWrap` e `physics` | A lista cresce com o conteúdo, e quem rola é a página | Lista dentro de uma página que já rola |
| `skeleton` | Troca a linha de esqueleto | Linhas de forma diferente da de [CntRecord](cnt-record.md) |

## Estados

| Estado | O que aparece |
|---|---|
| Primeira carga (`loading`, sem itens) | Até seis linhas de esqueleto |
| Atualização, com itens | Os itens continuam na tela |
| Falha (`error`, sem itens) | `CntLoadFailure`, com o botão de tentar de novo |
| Filtro sem resultado | "Nenhum resultado" e a ação de limpar os filtros, com `onClearFilters` |
| Vazia, sem filtro | O texto de `emptyMessage` |
| Valores ocultos | Nada próprio: cada linha cuida do seu valor |

## Quando usar e quando não usar

Use para:

- lista que pode passar de dez itens.

Não use para:

- lista curta e fixa: use uma coluna de [CntDataRow](cnt-data-row.md);
- a tabela densa: [CntDataGrid](cnt-data-grid.md) rola sem páginas;
- consulta por cursor, que não sabe o total: use `CntPager.cursor`.

## Conteúdo

- `error` diz o que não carregou, com artigo: "os proventos".
- `onRetry` é obrigatório junto de `error`.

## Acessibilidade

- **Teclado:** o foco passa pelas linhas e depois pelo paginador. A faixa presa cobre as linhas de baixo também para o clique.
- **Leitor de tela:** na carga, lê "Carregando a lista". Os botões dizem "Página 2", "Próxima página".
- **Alvo de toque:** cada linha tem ao menos 52 px de altura, ou 44 na densidade compacta.

## Tokens

- [Densidade](../../fundamentos/_gerado/density.md): altura mínima da linha.
- [Cor por papel](../../fundamentos/_gerado/color.md): `card`, atrás do cabeçalho e do total presos. Use a lista sobre um card.
- [Larguras de mudança](../../fundamentos/_gerado/breakpoint.md): `tablet`, onde as páginas começam.

## Código

- Componente: [cnt_pagination.dart](../../../../lib/core/widgets/cnt_pagination.dart). A faixa presa está em [cnt_sticky_edges.dart](../../../../lib/core/widgets/cnt_sticky_edges.dart).
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntPagedList<Payment>(
  items: payments,
  filterKey: '$year$kind',
  onClearFilters: clear,
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  itemBuilder: (context, payment, _) => PaymentRow(payment),
)
```

## Relacionados

- `CntPager`: o paginador sozinho.
- [CntRecord](cnt-record.md): a linha mais comum no celular.

Conferido em 2027-01-02.
