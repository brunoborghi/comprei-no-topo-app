# CntBanner

Uma faixa na largura da região que pede uma ação, como conferir uma pendência. Uma por tela.

![CntBanner no tema claro: atenção, com outros motivos contados, informação e a linha do celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-banner-claro.png#only-light)
![CntBanner no tema escuro: atenção, com outros motivos contados, informação e a linha do celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-banner-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntbanner%2Festados)

## Anatomia

1. **Ícone** do tipo.
2. **Mensagem.** Com `others`, termina em ", e mais 2 pendências".
3. **Ação**, com o rótulo "Conferir" por padrão.

Não tem faixa lateral nem fechar: sai quando a pendência acaba.

## Variantes

| Variante | Quando escolher |
|---|---|
| `warning` | Há algo a conferir. É o padrão |
| `info` | Há algo útil a fazer, sem urgência |

**Largura.** Com menos de 480 px, a faixa vira uma linha mais baixa, que se toca inteira, com uma seta no lugar do botão. Assim ela não disputa com o valor principal. O limite cresce com o tamanho do texto.

## Quando usar e quando não usar

Use para:

- levar à tela de pendências, ou a um ajuste que melhora os números.

Não use para:

- um aviso sem ação: use [CntNotice](cnt-notice.md);
- dois motivos ao mesmo tempo em duas faixas: mostre o principal e conte os outros em `others`;
- divulgar uma função do app.

## Conteúdo

- Comece pelo que precisa ser visto: "3 ativos sem preço".
- O rótulo da ação é um verbo: "Conferir", "Revisar".

## Acessibilidade

- **Teclado:** Tab chega ao botão ou, no celular, à linha. Enter e Espaço acionam.
- **Leitor de tela:** anunciado ao aparecer, como [CntNotice](cnt-notice.md). Na linha do celular, lê tipo, mensagem e o nome da ação, que não está à vista.
- **Alvo de toque:** a linha do celular tem ao menos 44 px de altura.
- **Contraste:** em alto contraste, ganha contorno.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): o fundo suave e a cor do tipo, como em [CntNotice](cnt-notice.md).
- [Tipografia](../../fundamentos/_gerado/typography.md): `body`, e `label` na linha do celular. [Raio](../../fundamentos/_gerado/radius.md): `panel`.
- [Espaço](../../fundamentos/_gerado/space.md): `x2`, `x3` e `x4`. [Medidas](../../fundamentos/_gerado/size.md): `touch`.

## Código

- Componente: [cnt_feedback.dart](../../../../lib/core/widgets/cnt_feedback.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
CntBanner(
  message: '3 ativos sem preço',
  others: 1,
  onAction: openIssues,
)
```

## Relacionados

- [CntNotice](cnt-notice.md): condição que não pede ação.
- [CntToast](cnt-toast.md): resultado de uma ação.

Conferido em 2027-01-02.
