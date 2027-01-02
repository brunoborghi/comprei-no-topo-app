# CntSkeleton

O bloco cinza que marca o lugar de um texto ou de uma imagem durante a espera. É a peça de que os esqueletos são feitos.

![CntSkeleton no tema claro: o bloco na largura toda, com medida própria e com metade da linha](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-skeleton-claro.png#only-light)
![CntSkeleton no tema escuro: o bloco na largura toda, com medida própria e com metade da linha](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-skeleton-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntskeleton%2Festados)

## Anatomia

1. **Bloco**, com altura, largura e canto.
2. **Pulso** lento, igual em todos os blocos da tela.

As peças em volta:

- `CntBone`: o bloco com a largura em fração da linha.
- `CntSkeletonDelay`: espera 300 ms antes de mostrar, para uma resposta rápida não piscar.
- `CntGround`: diz em que superfície o bloco está, para ele ficar um degrau acima dela. Cards, palcos e camadas já dizem.

## Variantes

| Variante | Quando escolher |
|---|---|
| Largura toda (padrão) | Uma linha de texto |
| Com `width`, `height` e `radius` | Uma imagem, um logo ou um botão |
| `CntBone` | Várias linhas de comprimentos diferentes |

## Estados

| Estado | O que muda |
|---|---|
| Esperando | A opacidade vai e volta |
| Alto contraste | O bloco usa a cor do texto, mais suave |

## Quando usar e quando não usar

Use para:

- montar um esqueleto novo, com a forma exata do conteúdo.

Não use para:

- uma lista, tabela ou gráfico: use [CntShapedSkeleton](cnt-shaped-skeleton.md);
- a lista inteira de uma área: use [CntAreaSkeleton](cnt-area-skeleton.md);
- marcar um dado que não existe: isso é um vazio.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** o bloco não anuncia nada. Quem anuncia é [CntPending](cnt-pending.md) ou [CntAreaSkeleton](cnt-area-skeleton.md).
- **Movimento reduzido:** o bloco fica parado.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `elevated`, `overlay` ou `borderSubtle`, conforme a superfície, e `textSecondary` em alto contraste.
- [Raio](../../fundamentos/_gerado/radius.md): `tag`. [Movimento](../../fundamentos/_gerado/motion.md): `skeleton` e `skeletonDelay`. [Opacidade](../../fundamentos/_gerado/opacity.md): `boneContrast`.

## Código

- Componente: [cnt_loading.dart](../../../../lib/core/widgets/cnt_loading.dart). `CntBone` está em [cnt_area_skeleton.dart](../../../../lib/core/widgets/cnt_area_skeleton.dart).
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
const CntSkeleton(width: 120, height: CntSpace.x4)
```

## Relacionados

- [CntShapedSkeleton](cnt-shaped-skeleton.md): as formas prontas.
- [CntPending](cnt-pending.md): a troca pelo conteúdo.

Conferido em 2027-01-02.
