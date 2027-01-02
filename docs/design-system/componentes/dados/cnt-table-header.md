# CntTableHeader

Os nomes das colunas, sobre um divisor e sem fundo. Usa o mesmo recuo das linhas, para tudo ficar alinhado.

![CntTableHeader no tema claro: cabeçalho com três colunas, a primeira à esquerda e as outras à direita](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-table-header-claro.png#only-light)
![CntTableHeader no tema escuro: cabeçalho com três colunas, a primeira à esquerda e as outras à direita](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-table-header-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcnttableheader%2Festados)

## Anatomia

1. **Nomes das colunas**, montados por quem usa, com as mesmas larguras das linhas.
2. **Divisor** embaixo.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `inset` | Recuo dos dois lados | O mesmo valor do `inset` de [CntDataRow](cnt-data-row.md) |
| `arrow` | Reserva à direita o lugar da seta do cursor | As linhas têm `onTap` e não abrem detalhe |
| `expandable` | Reserva à esquerda o lugar da seta que gira | As linhas têm `detail` |

## Estados

| Situação | Altura mínima |
|---|---|
| Celular | 44 px, a do alvo de toque |
| A partir de 768 px | 36 px |
| Densidade compacta, a partir de 768 px | 32 px |

Em alto contraste, o divisor fica mais forte.

## Quando usar e quando não usar

Use para:

- tabela feita de [CntDataRow](cnt-data-row.md);
- o `header` de [CntPagedList](cnt-paged-list.md), que o mantém à vista em página longa.

Não use para:

- a tabela densa: [CntDataGrid](cnt-data-grid.md) tem cabeçalho próprio;
- lista no celular: a tabela vira [CntRecord](cnt-record.md), sem nomes de coluna.

## Conteúdo

- Texto à esquerda, número à direita.
- Nomes curtos, sem maiúsculas forçadas. Para coluna que ordena, use [CntSortHeading](cnt-sort-heading.md).
- Fora do `child`, pegue o estilo em `CntTableHeader.style(context)`.

## Acessibilidade

- **Leitor de tela:** os nomes são lidos como texto comum. A linha precisa fazer sentido sozinha.
- **Teclado:** só [CntSortHeading](cnt-sort-heading.md) e a ajuda recebem foco.
- **Escala do texto:** a altura é a mínima e cresce com o texto.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textTertiary`, `borderSubtle` e, em alto contraste, `borderStrong`.
- [Medidas](../../fundamentos/_gerado/size.md): `touch` e `controlSm`.

## Código

- Componente: [cnt_table.dart](../../../../lib/core/widgets/cnt_table.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntTableHeader(
  arrow: true,
  child: Row(children: [
    const Expanded(flex: 2, child: Text('Ativo')),
    const Expanded(child: Text('Saldo', textAlign: TextAlign.end)),
  ]),
)
```

## Relacionados

- [CntDataRow](cnt-data-row.md): a linha.
- [CntSortHeading](cnt-sort-heading.md): o nome que ordena.

Conferido em 2027-01-02.
