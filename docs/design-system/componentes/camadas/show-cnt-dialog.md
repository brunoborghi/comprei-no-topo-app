# showCntDialog

O diálogo: uma janela pequena no centro, para decidir ou confirmar. O conteúdo é um [CntActionDialog](cnt-action-dialog.md) ou um `CntDialog`.

![showCntDialog no tema claro: um diálogo que pede uma palavra digitada antes de apagar a carteira](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-dialog-claro.png#only-light)
![showCntDialog no tema escuro: um diálogo que pede uma palavra digitada antes de apagar a carteira](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-dialog-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fshowcntdialog%2Festados)

## Anatomia

1. **Véu** sobre a página.
2. **Superfície** (`CntDialog`), com conteúdo livre e rolagem quando não cabe.

**De onde vem a sombra.** De `CntElevation.floating`, aplicada pelo tema.

## Variantes

| Largura (`CntDialogSize`) | Quando escolher |
|---|---|
| `standard`, até 440 px | Pergunta e formulário curto. É o padrão |
| `wide`, até 580 px | Conteúdo com opções lado a lado |
| `width` | O conteúdo tem medida própria, como [showCntCalendar](show-cnt-calendar.md) |

| Parâmetro | Quando usar |
|---|---|
| `barrierDismissible` falso | Um toque fora não pode fechar, como numa gravação em curso |
| `safeArea` falso | A camada vai até a borda da tela, como [CntCommandBar](cnt-command-bar.md) |

**Largura da tela.** O diálogo fica sempre no centro, com margem de ao menos 24 px. Numa janela com menos de 768 px, a margem interna diminui.

## Quando usar e quando não usar

Use para:

- uma decisão que interrompe a tarefa;
- um formulário de até três campos.

Não use para:

- mais de três campos, ou um detalhe: use [showCntRightDrawer](show-cnt-right-drawer.md);
- uma explicação junto de um termo: use [CntPopover](cnt-popover.md);
- dizer que algo deu certo: use [CntToast](../retorno/cnt-toast.md).

## Acessibilidade

- **Teclado:** o foco entra no diálogo e não sai dele. Esc fecha, salvo quando o conteúdo impede. Ao fechar, o foco volta a quem abriu.
- **Leitor de tela:** o conteúdo precisa de um título marcado como nome da rota. [CntActionDialog](cnt-action-dialog.md) já traz.
- **Texto ampliado:** o conteúdo rola por dentro.
- **Movimento reduzido:** abre e fecha na hora.

## Tokens

- [Elevação](../../fundamentos/_gerado/elevation.md): `CntElevation.floating`. [Raio](../../fundamentos/_gerado/radius.md): `overlay`. [Cor por papel](../../fundamentos/_gerado/color.md): `scrim`.
- [Medidas](../../fundamentos/_gerado/size.md): `dialog` e `dialogWide`. [Espaço](../../fundamentos/_gerado/space.md): `x5` e `x6`.
- [Movimento](../../fundamentos/_gerado/motion.md): `base` para entrar e `fast` para sair.

## Código

- Componente: [cnt_layers.dart](../../../../lib/core/widgets/cnt_layers.dart)
- História: [layer_stories.dart](../../../../lib/widgetbook/stories/layer_stories.dart)

```dart
final ok = await showCntDialog<bool>(
  context: context,
  builder: (_) => const CntActionDialog(
    title: 'Excluir movimentação?',
    destructive: true,
    content: Text('O preço médio será recalculado.'),
    action: 'Excluir',
  ),
);
```

## Relacionados

- [CntActionDialog](cnt-action-dialog.md): a pergunta pronta.
- [showCntRightDrawer](show-cnt-right-drawer.md): detalhe e formulário longo.

Conferido em 2027-01-02.
