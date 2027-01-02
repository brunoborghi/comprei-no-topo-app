# CntFilterBar

Busca e filtros de uma lista, na mesma linha. A busca vale na hora, e os filtros só depois de "Aplicar filtros".

![CntFilterBar no tema claro: sem filtros, com dois aplicados, com o painel aberto e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-filter-bar-claro.png#only-light)
![CntFilterBar no tema escuro: sem filtros, com dois aplicados, com o painel aberto e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-filter-bar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntfilterbar%2Festados)

## Anatomia

1. **Busca:** um [CntSearchField](cnt-search-field.md).
2. **Botão "Filtros"**, com a contagem do que está aplicado.
3. **Filtros aplicados:** um [CntFilterChip](cnt-filter-chip.md) para cada, e "Limpar filtros".
4. **Painel**, que abre embaixo: os controles e uma [CntActionBar](../acoes/cnt-action-bar.md).

## Variantes

Uma forma só. Abaixo de 320 px, o botão vai para baixo da busca (`inlineMinWidth` muda a medida). `compactSearch` limita a busca a 460 px, para ela não atravessar a tela larga.

## Estados

| Estado | O que muda |
|---|---|
| Sem filtro | Só a busca e o botão |
| Com filtros | O botão fica violeta suave, com a contagem, e os chips aparecem |
| Painel aberto | Os chips somem. O que se muda é um rascunho |
| Rascunho inválido | `canApply` desabilita "Aplicar filtros". Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- lista com três ou mais filtros, além da busca.

Não use para:

- um filtro só: use [CntFilterMenu](cnt-filter-menu.md);
- poucas opções à vista: use [CntFilterChip](cnt-filter-chip.md);
- só a busca: use [CntSearchField](cnt-search-field.md).

No painel, "Redefinir" limpa o rascunho, "Cancelar" o descarta, e "Aplicar filtros" muda a lista. Remover um chip muda a lista na hora.

## Conteúdo

- Cada chip diz a regra inteira: "DY acima de 6%".
- O exemplo da busca diz o que se procura: "Buscar ativo".

## Acessibilidade

- **Teclado:** Tab vai da busca ao botão e daí aos chips ou ao painel. Enter na busca vale na hora.
- **Leitor de tela:** o botão informa se o painel está aberto e quantos filtros há. Cada chip diz "Remover" e o nome do filtro.
- **Espera:** a busca roda 300 ms depois da última tecla. Limpar vale na hora.
- **Alvo de toque:** ao menos 44 px no botão e nos chips.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `card`, `borderSubtle`, `borderStrong`.
- [Raio](../../fundamentos/_gerado/radius.md): `card` no painel.
- [Espaço](../../fundamentos/_gerado/space.md): `x2` entre as peças, e `x5` dentro do painel (`x4` no estreito).
- [Movimento](../../fundamentos/_gerado/motion.md): `debounce`.

## Código

- Componente: [cnt_filter_bar.dart](../../../../lib/core/widgets/cnt_filter_bar.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntFilterBar<Filters>(
  controller: search,
  placeholder: 'Buscar ativo',
  applied: filters,
  empty: const Filters(),
  tags: {'FIIs': filters.withoutFiis()},
  onSearch: find,
  onApply: (next, query) => apply(next, query),
  builder: (context, draft, edit, wide) => FilterForm(draft, edit),
)
```

`tags` leva cada filtro aplicado ao conjunto que sobra quando ele sai.

## Relacionados

- [CntFilterMenu](cnt-filter-menu.md): um filtro só.
- `CntDisclosureBody`: a abertura do painel.

Conferido em 2027-01-02.
