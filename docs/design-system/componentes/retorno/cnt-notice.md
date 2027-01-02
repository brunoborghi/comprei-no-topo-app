# CntNotice

Um aviso sobre uma condição que continua valendo na tela: o que houve e o que fazer.

![CntNotice no tema claro: informação, sucesso com fechar, atenção com título, erro com ação, pequeno dentro de um card e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-notice-claro.png#only-light)
![CntNotice no tema escuro: informação, sucesso com fechar, atenção com título, erro com ação, pequeno dentro de um card e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-notice-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntnotice%2Festados)

## Anatomia

1. **Faixa** de 3 px à esquerda, na cor do tipo.
2. **Ícone** do tipo.
3. **Título**, opcional.
4. **Mensagem.**
5. **Ação**, opcional: um [CntButton](../acoes/cnt-button.md) `ghost` pequeno.
6. **Fechar** (`onClose`), opcional.

## Variantes

| Tipo (`type`) | Quando escolher |
|---|---|
| `info` | Algo que ajuda a entender a tela |
| `success` | Algo que deu certo e continua valendo |
| `warning` | O dado está incompleto ou antigo |
| `error` | Algo falhou |

| Tamanho (`size`) | Quando escolher |
|---|---|
| `md` | Na página. É o padrão |
| `sm` | Dentro de um card. Não aceita título |

**Largura.** A ação fica à direita. Quando o aviso tem menos de 500 px, ela desce. O limite cresce com o tamanho do texto.

## Quando usar e quando não usar

Use para:

- falta de conexão, dado parcial, conta incompleta.

Não use para:

- o resultado do que a pessoa acabou de fazer: use [CntToast](cnt-toast.md);
- uma pendência que se resolve em outra tela: use [CntBanner](cnt-banner.md);
- um conteúdo que não carregou: use [CntLoadFailure](cnt-load-failure.md);
- erro em um campo: a mensagem fica no campo.

## Conteúdo

- Diga o que houve e o que continua valendo: "As cotações não atualizaram. Os valores são de 14:02."
- O nome do tipo não se repete no texto: o ícone já diz.

## Acessibilidade

- **Teclado:** só a ação e o fechar recebem foco.
- **Leitor de tela:** o aviso é anunciado ao aparecer, e o ícone é lido como "Informação", "Sucesso", "Atenção" ou "Erro". Na Web, atenção e erro interrompem a leitura. No Android e no iPhone, esperam a vez.
- **Alvo de toque:** o fechar e a ação têm ao menos 44 px.
- **Contraste:** em alto contraste, o aviso ganha contorno. A mensagem usa a cor do texto, e não a do tipo.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `infoSoft`, `positiveSoft`, `warningSoft`, `negativeSoft`, `info`, `positive`, `warning`, `negative`, e `borderStrong` em alto contraste.
- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong` e `body`. [Raio](../../fundamentos/_gerado/radius.md): `panel`.
- [Espaço](../../fundamentos/_gerado/space.md): `x0_5`, `x1`, `x2`, `x3` e `x4`.

## Código

- Componente: [cnt_feedback.dart](../../../../lib/core/widgets/cnt_feedback.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
CntNotice(
  type: CntNoticeType.warning,
  message: 'Falta o preço de 2 ativos. O total está incompleto.',
  action: CntButton.ghost(
    label: 'Ver ativos',
    size: CntControlSize.sm,
    onPressed: openGaps,
  ),
)
```

## Relacionados

- [CntBanner](cnt-banner.md): a faixa que leva a resolver.
- [CntOfflineNotice](cnt-offline-notice.md): este aviso, pronto para a falta de conexão.

Conferido em 2027-01-02.
