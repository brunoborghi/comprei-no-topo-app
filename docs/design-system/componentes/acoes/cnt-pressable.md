# CntPressable

Base de toda superfície clicável própria. Dá o realce do cursor, a pressão, o foco e a vibração ao que estiver dentro dela.

![CntPressable no tema claro: uma superfície normal, uma selecionada e uma desabilitada](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-pressable-claro.png#only-light)
![CntPressable no tema escuro: uma superfície normal, uma selecionada e uma desabilitada](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-pressable-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntpressable%2Festados)

## Anatomia

1. **Conteúdo** (`child`), desenhado por quem usa.
2. **Véu**, por cima do conteúdo: aparece com o cursor ou a pressão.
3. **Anel de foco**, em volta ou por dentro.

## Variantes

Não há variantes visuais. Estes parâmetros mudam o comportamento:

| Parâmetro | Quando usar |
|---|---|
| `borderRadius` | Sempre igual ao raio do conteúdo, para o véu e o anel acompanharem o canto |
| `pressedScale` | Só em card e linha de lista, com `CntPressable.pressScale`. O resto não encolhe |
| `bleed` | Conteúdo sem recuo próprio: o realce passa da caixa e ganha respiro, sem mudar o layout. Para na borda do card |
| `focusInset` | O alvo encosta num recorte, e um anel por fora seria cortado |
| `focusColor` | Sobre a moldura do app, com `focusOnChrome` |
| `haptic` | `selection` é o padrão. Use `light` no que se comporta como botão |
| `selected` | O item está escolhido. É só para o leitor de tela: a cor é de quem usa |

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima | Véu cinza, que entra e sai em 90 ms |
| Pressionado | Véu mais forte, na hora. Com `pressedScale`, encolhe |
| Foco pelo teclado | Anel de 2 px |
| Sem ação (`onTap` nulo) | Não responde e mantém a aparência: é só conteúdo |
| Desabilitado (`enabled` falso) | Esmaece e sai da ordem do Tab |

## Quando usar e quando não usar

Use para:

- uma superfície clicável que nenhum componente pronto cobre.

Não use para:

- um botão: use [CntButton](cnt-button.md) ou [CntIconButton](cnt-icon-button.md);
- um card ou uma linha que abre um detalhe: use `CntLinkCard` ou `CntDataRow`;
- um controle menor que 44 px: use `CntTapTarget`, que aumenta a área de toque.

## Acessibilidade

- **Teclado:** Tab chega à superfície; Enter e Espaço acionam.
- **Leitor de tela:** informa se está ativa e se está escolhida. Não diz que é um botão: envolva em `Semantics(button: true)` ou `link: true`.
- **Alvo de toque:** é o tamanho do conteúdo. Garanta 44 px em quem usa.
- **Contraste:** em alto contraste, o cursor também desenha um contorno.
- **Movimento reduzido:** não encolhe, e o véu troca sem transição.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `hover`, `pressed`, `focus`, `focusOnChrome`.
- [Raio](../../fundamentos/_gerado/radius.md): `panel` é o padrão.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `disabled`.
- [Movimento](../../fundamentos/_gerado/motion.md): `instant` no cursor e `fast` na escala.

## Código

- Componente: [cnt_primitives.dart](../../../../lib/core/widgets/cnt_primitives.dart). O anel está em [cnt_focus_ring.dart](../../../../lib/core/theme/cnt_focus_ring.dart).
- História: [action_stories.dart](../../../../lib/widgetbook/stories/action_stories.dart)

```dart
Semantics(
  button: true,
  child: CntPressable(
    onTap: open,
    borderRadius: CntRadius.controls,
    child: child,
  ),
)
```

## Relacionados

- `CntTapTarget`: área de 44 px para um desenho menor.
- `CntFocusRing`: só o anel de foco.

Conferido em 2027-01-02.
