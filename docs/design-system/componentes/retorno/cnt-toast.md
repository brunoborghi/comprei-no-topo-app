# CntToast

O aviso flutuante: diz o resultado do que a pessoa acabou de fazer e vai embora. Abra com `cntSnackBar`.

![CntToast no tema claro: no computador, sucesso com ação, e no celular, erro acima da barra inferior](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-toast-claro.png#only-light)
![CntToast no tema escuro: no computador, sucesso com ação, e no celular, erro acima da barra inferior](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-toast-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcnttoast%2Festados)

## Anatomia

1. **Ícone** do tipo.
2. **Mensagem.**
3. **Ação**, opcional, como "Desfazer". Sem ela, aparece o botão de fechar.

## Variantes

| Variante | Duração |
|---|---|
| Sem ação | 5 segundos |
| Com ação, ou de erro | 8 segundos |

Os tipos são os de [CntNotice](cnt-notice.md).

**De onde vem a sombra.** De `CntElevation.raised`, a camada dos avisos e menus.

**Largura da tela**

| Janela | Lugar |
|---|---|
| Menos de 600 px | Acima da barra inferior, com margem de 16 px |
| 600 ou mais | No canto inferior esquerdo do conteúdo, com até 420 px |

## Estados

| Estado | O que muda |
|---|---|
| Entrando | Sobe um pouco e aparece |
| Cursor em cima, ou foco dentro | O tempo para. Depois, recomeça do zero |
| Chega outro aviso | O novo toma o lugar |

## Quando usar e quando não usar

Use para:

- confirmar que algo foi salvo, apagado ou copiado;
- dizer que uma ação falhou, com "Tentar de novo".

Não use para:

- uma condição que continua valendo: use [CntNotice](cnt-notice.md);
- uma decisão: use [CntActionDialog](../camadas/cnt-action-dialog.md);
- um marco da carteira: use [CntMoment](cnt-moment.md);
- informação que a pessoa precisa reler: ela some.

## Conteúdo

- Uma frase, com o que aconteceu: "Compra de WEGE3 registrada".
- A ação é uma palavra ou duas: "Desfazer".

## Acessibilidade

- **Teclado:** Tab chega à ação ou ao fechar. Com o foco dentro, o aviso não some.
- **Leitor de tela:** lê o tipo e a mensagem. Com leitor de tela ligado, um aviso com ação não expira.
- **Alvo de toque:** ao menos 44 px.
- **Movimento reduzido:** o aviso aparece no lugar.
- **Vibração:** média no sucesso e forte no erro, só no aparelho.

## Tokens

- [Elevação](../../fundamentos/_gerado/elevation.md): `CntElevation.raised`. [Raio](../../fundamentos/_gerado/radius.md): `panel`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `body`. [Espaço](../../fundamentos/_gerado/space.md): `x2`, `x3` e `x4`.
- [Movimento](../../fundamentos/_gerado/motion.md): `base` para entrar, `fast` para sair.

## Código

- Componente: [cnt_feedback.dart](../../../../lib/core/widgets/cnt_feedback.dart). O lugar na tela está em `CntTheme.toastInsets`, em [cnt_theme.dart](../../../../lib/core/theme/cnt_theme.dart).
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
ScaffoldMessenger.of(context).showSnackBar(
  cntSnackBar('Metas salvas', type: CntNoticeType.success),
);
```

## Relacionados

- [CntNotice](cnt-notice.md): o aviso que fica.
- [CntMoment](cnt-moment.md): o aviso maior, para um marco.

Conferido em 2027-01-02.
