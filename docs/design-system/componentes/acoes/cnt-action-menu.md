# CntActionMenu

Botão que abre uma lista com as ações pouco usadas de um item. Guarda o que não merece um botão à vista.

![CntActionMenu no tema claro: o gatilho com ícone, desabilitado e com texto, e o menu aberto com grupo, atalho, marca, divisor e ação destrutiva](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-action-menu-claro.png#only-light)
![CntActionMenu no tema escuro: o gatilho com ícone, desabilitado e com texto, e o menu aberto com grupo, atalho, marca, divisor e ação destrutiva](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-action-menu-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntactionmenu%2Festados)

## Anatomia

1. **Gatilho:** um [CntIconButton](cnt-icon-button.md) com reticências ou, com `buttonLabel`, um [CntButton](cnt-button.md) com seta.
2. **Lista** flutuante, junto do gatilho, com 200 a 320 px de largura e até 360 de altura. Depois disso, rola.
3. **Linha:** ícone opcional, rótulo, atalho opcional e, se marcada, um tique.
4. **Nome de grupo** e **divisor**, opcionais.

A lista abre para baixo. Sem lugar embaixo, abre para cima.

## Variantes

**Gatilho:** sem texto, quando o lugar é pouco ou o item se repete. Com `buttonLabel`, quando o menu está sozinho e precisa de nome.

**Conteúdo:**

| Opção | Quando escolher |
|---|---|
| `actions` e `icons` | Lista simples: um nome e um ícone por ação |
| `entries` | Linhas completas, com `CntMenuItem`, `CntMenuGroup` e `CntMenuDivider` |

Com `entries`, cada `CntMenuItem` aceita `shortcut`, `checked`, `destructive` e `enabled`.

## Estados

| Estado | O que muda |
|---|---|
| Linha com o cursor ou o foco | Véu cinza ou anel |
| Linha marcada (`checked`) | Tique violeta à direita |
| Linha destrutiva | Ícone e texto em vermelho |
| Linha desabilitada | Esmaece, e as setas do teclado a pulam |
| Gatilho desabilitado | `onSelected` nulo ou lista vazia |

## Quando usar e quando não usar

Use para:

- duas ou mais ações secundárias de um item, como editar e excluir;
- mover um item quando arrastar não é a única forma.

Não use para:

- a ação mais frequente: deixe-a fora, num botão;
- escolher um valor num formulário: use [CntSelectField](../entrada/cnt-select-field.md);
- filtrar ou ordenar uma lista: use [CntFilterMenu](../entrada/cnt-filter-menu.md).

## Conteúdo

- `label` dá nome ao menu no balão e no leitor de tela: "Ações da posição".
- Cada linha começa com verbo: "Editar", "Excluir".
- A ação destrutiva fica por último, depois de um divisor.

## Acessibilidade

- **Teclado:** Enter ou Espaço abrem, e o foco vai para a linha marcada ou para a primeira. Setas percorrem e dão a volta, Home e End vão às pontas, e uma letra pula para a linha que começa com ela. Enter escolhe. Esc fecha, e o foco volta ao gatilho.
- **Leitor de tela:** anuncia o menu pelo nome, e cada linha como item de menu. A linha marcada é lida como marcada. O atalho não é lido.
- **Alvo de toque:** 44 px por linha no Android e no iOS, e 40 no computador.
- **Movimento reduzido:** a lista aparece sem crescer.

O atalho escrito na linha é só um lembrete: quem monta a tela liga a tecla.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `overlay`, `borderStrong`, `borderFaint`, `textPrimary`, `textSecondary`, `negative`, `primary`, `hover`, `pressed`, `focus`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `body`, e `overline` no nome do grupo.
- [Raio](../../fundamentos/_gerado/radius.md): `panel` na lista e `control` na linha.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`, `controlMd`, `iconSm`.
- [Movimento](../../fundamentos/_gerado/motion.md): `base` ao abrir e `fast` ao fechar.
- [Profundidade](../../fundamentos/_gerado/elevation.md): o grupo `raised`.

## Código

- Componente: [cnt_menu.dart](../../../../lib/core/widgets/cnt_menu.dart). `openCntMenu` abre a mesma lista a partir de outro gatilho.
- História: [action_stories.dart](../../../../lib/widgetbook/stories/action_stories.dart)

```dart
CntActionMenu<String>(
  label: 'Ações da posição',
  entries: const [
    CntMenuItem(value: 'edit', label: 'Editar', icon: LucideIcons.pencil),
    CntMenuDivider(),
    CntMenuItem(value: 'delete', label: 'Excluir', destructive: true),
  ],
  onSelected: run,
)
```

## Relacionados

- [CntFilterMenu](../entrada/cnt-filter-menu.md): escolhe um filtro ou uma ordem.
- [CntSelectField](../entrada/cnt-select-field.md): escolhe um valor num formulário.
- [CntActionGroup](cnt-action-group.md): as ações todas à vista.

Conferido em 2027-01-02.
