# CntPageScaffold

O esqueleto de toda página: aviso, abas, abertura, seções e rodapé. Ele define as margens, o ritmo e o que acontece quando não há dados.

![CntPageScaffold no tema claro: a página no computador, no celular, com rodapé preso, carregando, de margem a margem em 1280 e 2560 px, com seção inteira depois da lateral e sem conexão](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-page-scaffold-claro.png#only-light)
![CntPageScaffold no tema escuro: a página no computador, no celular, com rodapé preso, carregando, de margem a margem em 1280 e 2560 px, com seção inteira depois da lateral e sem conexão](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-page-scaffold-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntpagescaffold%2Festados)

## Anatomia

1. **Abas** (`tabs`) e **controles** (`controls`), presos ao topo. Ao rolar, aparece um divisor abaixo deles.
2. **Aviso** (`notice`), acima de todo o resto, como o de falta de conexão.
3. **Abertura** (`lead`): a frase e o valor principal.
4. **Seções**, com o mesmo espaço entre elas.
5. **Coluna lateral**, só numa página organizável e numa janela larga.
6. **Rodapé** (`footer`), opcional, preso ao pé da página.

`CntReadingWidth` limita a largura de um texto longo, como a carta da Bússola e a tese. É só para leitura longa: o resto da página usa a largura toda.

## Variantes

| Variante | Quando escolher |
|---|---|
| `body` | As seções da página, na ordem dada |
| `slivers` | Uma lista longa depois das seções, montada ao rolar |
| `arrange` e `blocks` | Página que a pessoa organiza. `tail` é a lista ou tabela que vem por último. Ver [CntArrangeBlocks](cnt-arrange-blocks.md) |

Uma página usa `body` e `slivers`, ou usa `arrange`. Os dois jeitos não se misturam.

**Largura da tela**

| Janela | O que muda |
|---|---|
| Menos de 680 px | Margem `x4` |
| De 680 a 1439 | Margem `x6` |
| 1440 ou mais | Margem `x8` |
| Menos de 768 | Abas e controles empilhados. Acima disso, lado a lado |
| 1200 ou mais | Numa página com `arrange`, os blocos da lateral ganham coluna própria, com 29% da área, de 320 a 392 px. Com o texto acima de 130%, eles entram na ordem dos outros |

## Estados

| `status` | O que aparece |
|---|---|
| `ready` | As seções |
| `loading` | O esqueleto da página |
| `empty` | O vazio, como [CntEmptyState](../retorno/cnt-empty-state.md) |
| `error` | A falha, como [CntLoadFailure](../retorno/cnt-load-failure.md) |
| `masked` | O que dizer quando a página não faz sentido com os valores ocultos |

O estado troca tudo abaixo das abas e ocupa ao menos a altura à vista. O rodapé some. Sem um desenho para o estado, a página mostra as seções.

## Quando usar e quando não usar

Use para:

- toda página do app, com ou sem abas.

Não use para:

- o conteúdo de um painel: use [showCntRightDrawer](../camadas/show-cnt-right-drawer.md);
- uma seção dentro da página: use [CntSectionCard](cnt-section-card.md);
- limitar a largura da página toda: gráficos e tabelas usam o espaço que há.

## Acessibilidade

- **Teclado:** a ordem do Tab é a da tela: abas, controles, seções e rodapé.
- **Leitor de tela:** as abas continuam no lugar quando o estado muda. A espera e a falha são anunciadas pelos componentes delas.
- **Texto ampliado:** a coluna lateral desce e as colunas diminuem. O rodapé ocupa no máximo 40% da altura e rola por dentro.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x4`, `x6` e `x8` nas margens, `x2` e `x3` entre abas e controles.
- [Densidade](../../fundamentos/_gerado/density.md): `sectionGap`. [Larguras de tela](../../fundamentos/_gerado/breakpoint.md): `tablet` e `desktop`.
- [Medidas](../../fundamentos/_gerado/size.md): `readingMax`, em `CntReadingWidth`. [Cor por papel](../../fundamentos/_gerado/color.md): `canvas`.

## Código

- Componente: [cnt_page_scaffold.dart](../../../../lib/core/widgets/cnt_page_scaffold.dart)
- História: [surface_stories.dart](../../../../lib/widgetbook/stories/surface_stories.dart)

```dart
CntPageScaffold(
  tabs: tabs,
  lead: lead,
  body: [allocationCard, resultCard],
)
```

## Relacionados

- [CntArrangeBlocks](cnt-arrange-blocks.md): as seções na ordem da pessoa.
- [CntOfflineNotice](../retorno/cnt-offline-notice.md): o aviso no alto.
- [CntPending](../retorno/cnt-pending.md): a espera de um trecho da página.

Conferido em 2027-01-02.
