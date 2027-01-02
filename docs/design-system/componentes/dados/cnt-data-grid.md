# CntDataGrid

A tabela densa do computador: muitas linhas e colunas numéricas, com cabeçalho e total sempre à vista. É a Tabela de Meus ativos.

![CntDataGrid no tema claro: tabela com a linha aberta ao lado, com valores ocultos, com mais colunas do que cabem e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-data-grid-claro.png#only-light)
![CntDataGrid no tema escuro: tabela com a linha aberta ao lado, com valores ocultos, com mais colunas do que cabem e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-data-grid-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntdatagrid%2Festados)

## Anatomia

1. **Grupos de colunas**, acima dos nomes: "Preço", "Posição".
2. **Aviso de colunas de fora:** "Mais 3 colunas", à esquerda dos grupos.
3. **Nomes das colunas:** cada um é um [CntSortHeading](cnt-sort-heading.md).
4. **Primeira coluna**, a do ativo, à esquerda. As outras ficam à direita.
5. **Barra sob o número**, opcional, com `bar`: relativa ao maior valor da coluna.
6. **Botão da linha**, opcional, com `action`. Sem exemplo no catálogo.
7. **Total**, preso embaixo.

Duas peças montam as células:

- `CntGridMoney`: dinheiro, com símbolo e centavos em cinza. A partir de um milhão, na forma curta. Com `tone`, ganha sinal e cor.
- `CntGridMissing`: o travessão da célula sem dado.

## Variantes

Não há variantes de aparência. O que muda é a lista de `columns`:

| Opção de `CntGridColumn` | O que faz |
|---|---|
| `width` | A menor largura da coluna. O que sobra é repartido |
| `group` | Nome sobre as colunas vizinhas do mesmo grupo |
| `help` | Balão de ajuda no nome da coluna |
| `bar` | A barra sob o número |
| `total` | O que aparece no rodapé |

Não há rolagem horizontal: aparecem as colunas que cabem, na ordem dada. A última, em geral o saldo, tem lugar garantido.

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima | Véu na linha e uma régua fina na coluna |
| Linha das setas | Fundo realçado; o anel de foco só aparece com o teclado |
| Aberta ao lado (`selectedId`) | Fundo violeta suave e barra à esquerda |
| Colunas de fora | O aviso diz quantas, e o balão, quais. Com `onMore`, abre o seletor |
| Carregando | Linhas de esqueleto com a forma das colunas, sem o total |
| Sem linhas | O conteúdo de `empty`, sem o total |
| Valores ocultos | `CntGridMoney` com `masked` mostra o símbolo e cinco pontos. Percentual, cotação e barra continuam |

`CntGridMoney` não lê a preferência: quem monta a tabela lê uma vez e passa `masked` às células, ao total e ao texto falado.

## Quando usar e quando não usar

Use para:

- comparar muitas linhas por vários números, a partir de 1200 px.

Não use para:

- celular ou tablet: use [CntRecord](cnt-record.md) em [CntPagedList](cnt-paged-list.md);
- tabela curta, com ações dentro da linha: use [CntTableHeader](cnt-table-header.md) e [CntDataRow](cnt-data-row.md);
- dinheiro fora desta tabela: use [CntAmount](cnt-amount.md) no lugar de `CntGridMoney`.

## Conteúdo

- Cada célula tem uma linha de texto.
- `spoken` diz o valor por extenso. Com valores ocultos, use `CntGridMoney.spoken` com `masked`, para o leitor de tela não revelar o número.

## Acessibilidade

- **Teclado:** o corpo é uma só parada de Tab. Por dentro, as setas, J e K mudam de linha; Page Up, Page Down, Home e End andam mais; Enter abre. Os nomes das colunas são paradas à parte.
- **Botão da linha:** fica fora do Tab. Quem usa a tabela dá uma tecla a ele.
- **Leitor de tela:** a tabela tem nome. Cada linha é lida com o ativo e as colunas visíveis, em ordem, e a linha das setas é o valor da tabela.
- **Escala do texto:** linhas e colunas crescem, e cabem menos colunas.
- **Alto contraste:** divisores e régua ficam mais fortes.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `label` nas células, `overline` nos grupos, `caption` nos nomes, `bodyStrong` no total.
- [Cor por papel](../../fundamentos/_gerado/color.md): `hover`, `primarySoft`, `primary`, `focus`, `borderFaint`, `borderSubtle`, `textTertiary`.
- [Medidas](../../fundamentos/_gerado/size.md): `benchRow` na altura do cabeçalho; `logoXs`. A linha tem 36 px com o texto em 100%.

## Código

- Componente: [cnt_data_grid.dart](../../../../lib/core/widgets/cnt_data_grid.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntGridColumn(
  id: 'saldo',
  label: 'Saldo',
  group: 'Posição',
  width: 132,
  cell: (_, row) => CntGridMoney(row.balance, masked: masked),
  spoken: (row) => CntGridMoney.spoken(row.balance, masked: masked),
)
```

## Relacionados

- [CntDataRow](cnt-data-row.md): a linha das tabelas comuns.
- [CntPagedList](cnt-paged-list.md): a lista em páginas.

Conferido em 2027-01-02.
