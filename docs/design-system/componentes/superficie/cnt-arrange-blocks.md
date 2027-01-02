# CntArrangeBlocks

Os blocos de uma tela no arranjo da pessoa. Quem nunca organizou vê a ordem padrão.

![CntArrangeBlocks no tema claro: uma tela com um bloco oculto aberto por um caminho, com o aviso acima dele, e outro bloco ainda oculto](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arrange-blocks-claro.png#only-light)
![CntArrangeBlocks no tema escuro: uma tela com um bloco oculto aberto por um caminho, com o aviso acima dele, e outro bloco ainda oculto](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arrange-blocks-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangeblocks%2Festados)

## Anatomia

1. **Blocos**, na ordem e na largura escolhidas.
2. **Aviso** sobre um bloco oculto que foi aberto por um caminho: "Oculto na sua organização", com "Mostrar sempre".
3. **Linha de ocultos** ([CntArrangeHiddenLine](cnt-arrange-hidden-line.md)), no fim, quando há algum.

## Variantes

| Variante | O que muda |
|---|---|
| Um arranjo por forma | O celular, abaixo de 768 px, e a tela larga guardam cada um o seu |
| Um arranjo por visão | Nas telas que mudam com Técnica ou Fundamentos, cada visão guarda o seu |

## Estados

| Estado | O que aparece |
|---|---|
| Normal | Os blocos visíveis |
| Bloco oculto aberto por um caminho | O bloco aparece só nessa visita, e a tela rola até ele |
| Todos ocultos | [CntEmptyState](../retorno/cnt-empty-state.md) "Todos os blocos estão ocultos", com "Organizar" e "Restaurar padrão" |
| Primeira vez no celular de toque | A dica "Segure o título para organizar" |
| Modo aberto | O quadro de [CntArrangeBoard](cnt-arrange-board.md) |
| Saída com mudança não salva | A pergunta "Descartar organização?" |

A prancha mostra o bloco oculto aberto por um caminho e a linha de ocultos. Os outros estados não têm exemplo nela.

## Quando usar e quando não usar

Use para:

- uma área organizável fora do corpo da página, como dentro de um painel.

Não use para:

- o corpo de uma página: [CntPageScaffold](cnt-page-scaffold.md) já monta esta peça e o `CntArrangeHost` de que ela precisa;
- uma lista de dados.

Um bloco declarado que não chega em `blocks` não aparece na tela nem em "Ocultos". É assim que some o que o ativo ou a carteira não tem.

## Acessibilidade

- **Teclado:** fora do modo, a ordem do Tab é a do arranjo.
- **Leitor de tela:** os blocos são lidos na ordem da pessoa. O aviso é lido antes do bloco que ele explica.
- **Modo Organizar:** ver [CntArrangeBoard](cnt-arrange-board.md).

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x2`. As demais medidas são as da grade declarada pela tela.

## Código

- Componente: [cnt_arrange_host.dart](../../../../lib/core/widgets/cnt_arrange_host.dart)
- História: [arrange_stories.dart](../../../../lib/widgetbook/stories/arrange_stories.dart)

```dart
CntArrangeBlocks(
  surface: surface,
  blocks: {'alocacao': allocationCard, 'caminhos': paths},
)
```

## Relacionados

- [CntArrangeBoard](cnt-arrange-board.md): o modo Organizar.
- [CntPageScaffold](cnt-page-scaffold.md): a página que já traz os blocos.

Conferido em 2027-01-02.
