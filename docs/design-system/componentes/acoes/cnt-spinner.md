# CntSpinner

Arco que gira enquanto uma ação curta termina. Aparece dentro do controle que a pessoa acabou de usar.

![CntSpinner no tema claro: o arco em 14, 16 e 20 px](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-spinner-claro.png#only-light)
![CntSpinner no tema escuro: o arco em 14, 16 e 20 px](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-spinner-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntspinner%2Festados)

## Anatomia

1. **Arco** de três quartos de volta, com traço de 2 px e ponta redonda. Não há trilho atrás dele.

## Variantes

Uma forma só. O que muda é o tamanho:

| Tamanho | Onde |
|---|---|
| 14 (`iconXs`) | Dentro de um botão. É o padrão |
| 16 (`iconSm`) | No lugar da lupa do campo de busca |
| 20 (`iconLg`) | Sem uso nos componentes prontos |

A cor é a dos ícones em volta. `color` troca por outra, como faz o campo de busca.

## Quando usar e quando não usar

Quase nunca é preciso chamá-lo: [CntButton](cnt-button.md) o mostra com `loading`, e [CntSearchField](../entrada/cnt-search-field.md) também.

Use para:

- espera dentro de um botão ou de um campo de busca.

Não use para:

- conteúdo que ainda vai chegar: use o esqueleto da área, feito com `CntBone`;
- a página inteira carregando: a moldura já mostra `CntTopProgress`;
- espera com porcentagem conhecida: use `CntProgress`.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** não é lido. Quem avisa da espera é o texto do controle em volta, como o "Salvando…" do botão.
- **Movimento reduzido:** o arco fica parado.

## Tokens

- [Medidas](../../fundamentos/_gerado/size.md): `iconXs`, `iconSm`, `iconLg`.
- [Traço](../../fundamentos/_gerado/stroke.md): `focus`.
- [Movimento](../../fundamentos/_gerado/motion.md): `spinner`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, só quando não há cor de ícone em volta.

## Código

- Componente: [cnt_button.dart](../../../../lib/core/widgets/cnt_button.dart)
- História: [action_stories.dart](../../../../lib/widgetbook/stories/action_stories.dart)

```dart
CntSpinner(size: CntSize.iconSm, color: context.cnt.textTertiary)
```

## Relacionados

- [CntButton](cnt-button.md): o uso mais comum.
- [CntSearchField](../entrada/cnt-search-field.md): troca a lupa pelo arco.

Conferido em 2027-01-02.
