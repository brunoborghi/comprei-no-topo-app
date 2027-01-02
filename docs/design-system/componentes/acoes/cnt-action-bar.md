# CntActionBar

Rodapé com as ações de um formulário, painel ou diálogo. Põe cada botão no lugar certo na tela larga e no celular.

![CntActionBar no tema claro: a barra larga, empilhada no celular, em espera e presa ao rodapé com a gravação desabilitada](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-action-bar-claro.png#only-light)
![CntActionBar no tema escuro: a barra larga, empilhada no celular, em espera e presa ao rodapé com a gravação desabilitada](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-action-bar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntactionbar%2Festados)

## Anatomia

1. **Ação principal** (`primary`), à direita.
2. **Cancelamento** (`secondary`), à esquerda dela.
3. **Ação de apoio** (`leading`), opcional, na ponta esquerda: "Redefinir".
4. **Frase de espera** (`busyMessage`), opcional, acima dos botões.
5. **Divisor**, só com `footer`.

## Variantes

| Forma | O que muda | Quando escolher |
|---|---|---|
| Solta | Só os botões | No fim de um formulário dentro da página |
| `footer` | Divisor em cima e respiro | Presa no fim de um painel ou diálogo |

Sem largura, a barra empilha: a ação principal vai para o topo, na largura toda, e o cancelamento fica no fim. Com `leading`, os dois últimos dividem a linha de baixo. Isso acontece abaixo de 310 px, ou de 400 com `leading`, e antes disso com a letra ampliada.

## Estados

| Estado | O que muda |
|---|---|
| Em espera | Quem usa liga `loading` no botão principal |
| Espera longa | Depois de 4 segundos com `busyMessage`, a frase aparece. Trocar a frase no meio não recomeça a contagem |
| Gravação impedida | O botão principal fica desabilitado, e o cancelamento continua ativo |

## Quando usar e quando não usar

Use para:

- confirmar ou cancelar o que está acima dela.

Não use para:

- as ações de uma tela, que não confirmam nada: use [CntActionGroup](cnt-action-group.md);
- uma pergunta de sim ou não: use `CntActionDialog`, que já traz esta barra.

## Conteúdo

- A principal é um `CntButton`, e o cancelamento, um `CntButton.quiet`.
- `busyMessage` diz o que está acontecendo, com reticências: "Consultando cotações…".

## Acessibilidade

- **Teclado:** a ordem do Tab é a mesma nas duas formas: principal, apoio e cancelamento. O foco não se perde quando a frase de espera entra.
- **Leitor de tela:** segue essa ordem. A frase de espera é anunciada quando aparece.
- **Alvo de toque:** o dos botões, de ao menos 44 px.
- **Escala:** com a letra ampliada, a barra empilha antes.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `borderFaint` no divisor e `textSecondary` na frase.
- [Tipografia](../../fundamentos/_gerado/typography.md): `caption`.
- [Espaço](../../fundamentos/_gerado/space.md): `x2` entre os botões, `x1_5` na densidade compacta, e `x3` acima e abaixo no rodapé.

## Código

- Componente: [cnt_actions.dart](../../../../lib/core/widgets/cnt_actions.dart)
- História: [action_stories.dart](../../../../lib/widgetbook/stories/action_stories.dart)

```dart
CntActionBar(
  footer: true,
  busyMessage: saving ? 'Consultando cotações…' : null,
  secondary: CntButton.quiet(label: 'Cancelar', onPressed: close),
  primary: CntButton(label: 'Salvar', loading: saving, onPressed: save),
)
```

## Relacionados

- [CntActionGroup](cnt-action-group.md): as ações de uma tela.
- [CntButton](cnt-button.md): o botão que vai em cada lugar.

Conferido em 2027-01-02.
