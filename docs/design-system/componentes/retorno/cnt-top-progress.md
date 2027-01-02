# CntTopProgress

Um trilho fino no topo de uma superfície: algo está sendo atualizado, e o que está na tela continua valendo.

![CntTopProgress no tema claro: o trilho sem medida, com medida e pausado](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-top-progress-claro.png#only-light)
![CntTopProgress no tema escuro: o trilho sem medida, com medida e pausado](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-top-progress-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcnttopprogress%2Festados)

## Anatomia

1. **Trilho** de 2 px.
2. **Traço** que corre por ele, ou que o preenche até `value`.

## Variantes

| Variante | Quando escolher |
|---|---|
| Sem `value` | Não se sabe quanto falta |
| Com `value` | O avanço é conhecido |

## Estados

| Estado | O que muda |
|---|---|
| Correndo | O traço atravessa o trilho |
| `paused` | O traço fica parado no centro |

Nas telas, o trilho raramente é posto à mão. `CntLoadingHost` reserva o lugar dele na página, no painel e na folha, e `CntRefreshMark` o acende de qualquer ponto do conteúdo.

## Quando usar e quando não usar

Use para:

- a atualização de um dado que já está à vista, um trilho por superfície.

Não use para:

- a primeira carga: use [CntPending](cnt-pending.md);
- uma ação que a pessoa pediu: use [CntButton](../acoes/cnt-button.md) com `loading`;
- medir uma meta ou um peso: isso é dado, e não espera.

## Acessibilidade

- **Teclado e toque:** não recebe foco nem toque.
- **Leitor de tela:** lido como "Atualizando", ou com o texto de `label`. Com `value`, diz também a porcentagem.
- **Movimento reduzido:** o traço fica parado no centro.
- **Contraste:** em alto contraste, o trilho usa a cor do card.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `primarySoft`, e `card` em alto contraste.
- [Traço](../../fundamentos/_gerado/stroke.md): `focus`. [Raio](../../fundamentos/_gerado/radius.md): `tag`. [Movimento](../../fundamentos/_gerado/motion.md): `topProgress`.

## Código

- Componente: [cnt_loading.dart](../../../../lib/core/widgets/cnt_loading.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
const CntTopProgress(label: 'Atualizando cotações')
```

## Relacionados

- [CntQueryPanel](cnt-query-panel.md): acende este trilho.
- [CntPending](cnt-pending.md): a primeira carga.

Conferido em 2027-01-02.
