# CntSortHeading

Nome de coluna que ordena a tabela. Só a coluna ativa mostra a seta, que aponta a direção.

![CntSortHeading no tema claro: coluna inativa, em ordem crescente, em ordem decrescente e com explicação do termo](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-sort-heading-claro.png#only-light)
![CntSortHeading no tema escuro: coluna inativa, em ordem crescente, em ordem decrescente e com explicação do termo](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-sort-heading-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntsortheading%2Festados)

## Anatomia

1. **Nome da coluna.**
2. **Seta**, só na coluna ativa, do lado de dentro: o nome continua alinhado aos dados.
3. **Ajuda**, opcional, com `term`. Fica junto do nome e longe da coluna vizinha.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `right` | Alinha à direita. É o padrão | Coluna de número. Passe `false` na de texto |
| `term` | Põe a ajuda ao lado do nome | Termo que precisa de explicação |
| `inset` | Recuo dentro da coluna | O mesmo das células |

## Estados

| Estado | O que muda |
|---|---|
| Inativa | Texto cinza, sem seta |
| Crescente | Texto na cor principal e seta para cima |
| Decrescente | Texto na cor principal e seta para baixo |
| Cursor em cima e foco | Véu e anel de foco por dentro da coluna |

O componente só avisa o toque. Quem usa troca a coluna e a direção.

## Quando usar e quando não usar

Use para:

- coluna que ordena, dentro de [CntTableHeader](cnt-table-header.md).

Não use para:

- coluna que não ordena: use texto com o estilo de [CntTableHeader](cnt-table-header.md);
- ordenar uma lista no celular, sem cabeçalho: use um menu, como `CntFilterMenu`.

## Acessibilidade

- **Teclado:** Tab chega ao nome; Enter e Espaço ordenam. A ajuda é outra parada.
- **Leitor de tela:** cabeçalho e botão, com "Crescente" ou "Decrescente" na coluna ativa.
- **Alvo de toque:** ao menos 44 px de largura. A altura é a do cabeçalho: 44 no celular, 36 a partir de 768 px e 32 na densidade compacta.
- **Cor:** a seta diz qual é a coluna ativa.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textPrimary` e `textTertiary`.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`.

## Código

- Componente: [cnt_table.dart](../../../../lib/core/widgets/cnt_table.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntSortHeading(
  label: 'Saldo',
  active: sortedBy == 'saldo',
  ascending: ascending,
  onPressed: () => sort('saldo'),
)
```

## Relacionados

- [CntTableHeader](cnt-table-header.md): a faixa em volta.
- [CntDataGrid](cnt-data-grid.md): já traz estes nomes no cabeçalho.

Conferido em 2027-01-02.
