# CntActionDialog

Uma pergunta com duas respostas. O título pergunta e o botão repete o verbo.

![CntActionDialog no tema claro: uma confirmação comum e uma exclusão no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-action-dialog-claro.png#only-light)
![CntActionDialog no tema escuro: uma confirmação comum e uma exclusão no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-action-dialog-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fcntactiondialog%2Festados)

## Anatomia

1. **Ícone** num quadrado de 40 px.
2. **Título:** a pergunta.
3. **Conteúdo:** a consequência, ou um formulário curto.
4. **Campo de confirmação** (`confirmWord`), só para o que não tem volta.
5. **Cancelar** e a **ação**.

Abre com [showCntDialog](show-cnt-dialog.md), que dá o véu e a sombra (`CntElevation.floating`).

## Variantes

| Variante | O que muda | Quando escolher |
|---|---|---|
| Padrão | Ícone e botão violeta | Confirmar algo reversível |
| `destructive` | Ícone e botão vermelhos | Apagar ou descartar |
| `confirmWord` | O botão só libera com a palavra digitada | Apagar a carteira, e nada menor que isso |

Há dois jeitos de dar o botão. Com `action`, o texto basta: o diálogo fecha e devolve verdadeiro. Com `primary`, quem abre monta o botão e fecha, como quando há uma gravação a esperar. Cancelar devolve falso.

**Largura da tela.** Tem até 440 px, ou 580 com `size: CntDialogSize.wide`, e fica no centro também no celular.

## Estados

| Estado | O que muda |
|---|---|
| Palavra incompleta | O botão fica desabilitado. Maiúscula e minúscula não fazem diferença |

## Quando usar e quando não usar

Use para:

- confirmar uma exclusão ou um descarte;
- um formulário de até três campos.

Não use para:

- algo que dá para desfazer: faça, e ofereça "Desfazer" em [CntToast](../retorno/cnt-toast.md);
- mais de três campos: use [showCntRightDrawer](show-cnt-right-drawer.md);
- um aviso sem escolha: use [CntNotice](../retorno/cnt-notice.md).

## Conteúdo

- Título com verbo e objeto: "Excluir movimentação?".
- O texto diz a consequência: "O preço médio de WEGE3 será recalculado."
- O botão repete o verbo: "Excluir". Nunca "Sim" ou "OK".

## Acessibilidade

- **Teclado:** o foco fica dentro. Esc cancela. Com `confirmWord`, o cursor já está no campo, e Enter confirma quando a palavra está certa.
- **Leitor de tela:** o título é lido ao abrir. O ícone não é lido.
- **Cor:** o perigo está no verbo do botão, e não só no vermelho.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `pageTitle` e `body`. [Medidas](../../fundamentos/_gerado/size.md): `controlMd`, `iconLg` e `dialog`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `primarySoft`, `negative` e `negativeSoft`.
- [Raio](../../fundamentos/_gerado/radius.md): `control`. [Espaço](../../fundamentos/_gerado/space.md): `x3`, `x4` e `x5`.

## Código

- Componente: [cnt_actions.dart](../../../../lib/core/widgets/cnt_actions.dart)
- História: [layer_stories.dart](../../../../lib/widgetbook/stories/layer_stories.dart)

```dart
const CntActionDialog(
  title: 'Excluir movimentação?',
  icon: CntIcons.delete,
  destructive: true,
  content: Text('O preço médio de WEGE3 será recalculado.'),
  action: 'Excluir',
)
```

## Relacionados

- [showCntDialog](show-cnt-dialog.md): abre este diálogo.
- [CntToast](../retorno/cnt-toast.md): desfazer no lugar de perguntar.

Conferido em 2027-01-02.
