# CntPager

Troca de página de uma lista. Diz a página atual e quantos itens há.

![CntPager no tema claro: primeira página, no meio de muitas, última, por cursor e compacto](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-pager-claro.png#only-light)
![CntPager no tema escuro: primeira página, no meio de muitas, última, por cursor e compacto](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-pager-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntpager%2Festados)

## Anatomia

1. **Itens por página**, opcional: um [CntFilterMenu](../entrada/cnt-filter-menu.md).
2. **Contagem:** o total de itens e "Página n de m".
3. **Anterior** e **próxima**.
4. **Números** das páginas, com reticências quando são mais de sete.

## Variantes

| Forma | O que mostra | Quando escolher |
|---|---|---|
| `CntPager` | Contagem, números e itens por página, numa faixa com fundo | Lista na página, a partir de 768 px |
| `CntPager.compact` | "2 de 5", entre as setas | Painel, card e lugar estreito |
| `CntPager.cursor` | "Página 2", sem total | A API devolve só a próxima página |

Com menos de 640 px, a primeira forma troca os números por "Página n de m".

## Estados

| Estado | O que muda |
|---|---|
| Página atual | Fundo violeta suave |
| Primeira ou última página | A seta daquele lado desabilita |
| Uma página só, sem ajuste de itens por página | O controle não aparece |
| Uma página só, com ajuste | Ficam o ajuste e o total |
| Lista vazia | O controle não aparece |

## Quando usar e quando não usar

Use para:

- lista longa no computador, com total conhecido.

Não use para:

- a lista de uma tela: use `CntPagedList`, que já traz este controle e, no celular, carrega em lotes;
- poucos itens: mostre todos.

## Acessibilidade

- **Teclado:** Tab percorre as setas e os números; Enter e Espaço trocam a página.
- **Leitor de tela:** cada botão diz a página que abre, e a atual é lida como escolhida.
- **Alvo de toque:** 44 px em cada botão. O desenho tem 32.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `primarySoft`, `textPrimary`, `textSecondary`, `fieldWell`, `borderSubtle`, `borderStrong`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label`, `labelStrong`.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`, `controlSm`.
- [Raio](../../fundamentos/_gerado/radius.md): `panel` na faixa e `control` na página.

## Código

- Componente: [cnt_pagination.dart](../../../../lib/core/widgets/cnt_pagination.dart)
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

```dart
CntPager(
  page: page,
  totalPages: 5,
  totalItems: 47,
  pageSize: 10,
  onPageChanged: openPage,
  onPageSizeChanged: changePageSize,
)
```

## Relacionados

- `CntPagedList`: a lista com a paginação.
- [CntFilterMenu](../entrada/cnt-filter-menu.md): o controle de itens por página.

Conferido em 2027-01-02.
