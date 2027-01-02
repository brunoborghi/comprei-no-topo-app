# CntActionGroup

Ações de uma tela ou de um bloco, lado a lado. A mais frequente vem primeiro.

![CntActionGroup no tema claro: o grupo numa linha e empilhado no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-action-group-claro.png#only-light)
![CntActionGroup no tema escuro: o grupo numa linha e empilhado no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-action-group-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntactiongroup%2Festados)

## Anatomia

1. **Ação principal** (`primary`), no começo.
2. **Outras ações** (`secondary`), na sequência.

## Variantes

Uma forma só, que se ajusta à largura:

| Largura | Arranjo |
|---|---|
| Cabem todas | Uma linha, a partir da esquerda |
| Não cabem | A principal sozinha, na largura toda. As outras dividem a linha de baixo |
| Muito estreita, ou só uma secundária | Uma por linha, na largura toda |

O grupo precisa de 205 px para a principal e de 150 para cada secundária. Com a letra ampliada, a conta cresce junto.

## Quando usar e quando não usar

Use para:

- duas a quatro ações que fazem sentido juntas, como registrar, importar e exportar.

Não use para:

- salvar e cancelar: use [CntActionBar](cnt-action-bar.md), que põe a principal à direita;
- ações raras: use [CntActionMenu](cnt-action-menu.md);
- uma ação só: use [CntButton](cnt-button.md).

## Acessibilidade

- **Teclado:** Tab segue a ordem da tela, com a principal primeiro.
- **Leitor de tela:** a mesma ordem. O grupo não tem nome próprio.
- **Alvo de toque:** o dos botões.
- **Escala:** com a letra ampliada, o grupo empilha antes, e nenhum rótulo é cortado.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x2` entre os botões, e `x1_5` na densidade compacta.

## Código

- Componente: [cnt_actions.dart](../../../../lib/core/widgets/cnt_actions.dart)
- História: [action_stories.dart](../../../../lib/widgetbook/stories/action_stories.dart)

```dart
CntActionGroup(
  primary: CntButton(label: 'Registrar movimentação', onPressed: compose),
  secondary: [
    CntButton.secondary(label: 'Importar', onPressed: import),
  ],
)
```

## Relacionados

- [CntActionBar](cnt-action-bar.md): o rodapé que confirma ou cancela.
- [CntActionMenu](cnt-action-menu.md): as ações que não cabem à vista.

Conferido em 2027-01-02.
