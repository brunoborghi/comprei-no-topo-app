# CntCombobox

Campo que sugere itens enquanto a pessoa digita. Serve para escolher um entre muitos, como um ativo do mercado.

![CntCombobox no tema claro: o campo fechado, com erro e com a lista de ativos aberta](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-combobox-claro.png#only-light)
![CntCombobox no tema escuro: o campo fechado, com erro e com a lista de ativos aberta](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-combobox-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntcombobox%2Festados)

## Anatomia

1. **Campo** com a moldura de [CntFieldWell](cnt-field-well.md).
2. **Lista** flutuante, com a largura do campo e até 360 px de altura.
3. **Sugestão:** marca do ativo quando há, título, apoio e um valor à direita.

## Variantes

Uma forma só. O conteúdo da lista muda com a busca:

| Situação (`status`) | O que a lista mostra |
|---|---|
| `ready`, com sugestões | As linhas |
| `ready`, sem sugestões | "Nada encontrado" com o texto digitado e, se houver `onEmptyAction`, um botão para buscar no mercado |
| `loading` | Três linhas de esqueleto |
| `failed` | "Não foi possível buscar agora." e "Tentar de novo" |

Espera, vazio e falha não têm exemplo no catálogo.

## Estados

| Estado | O que muda |
|---|---|
| Linha percorrida | Fundo cinza. O foco continua no campo |
| Erro | O de [CntFieldWell](cnt-field-well.md) |

## Quando usar e quando não usar

Use para:

- escolher um item de uma lista grande, que a pessoa conhece pelo nome.

Não use para:

- poucas opções conhecidas: use [CntSelectField](cnt-select-field.md);
- filtrar o que já está na tela: use [CntSearchField](cnt-search-field.md);
- texto livre: use [CntTextField](cnt-text-field.md).

## Conteúdo

- O título é o código, e o apoio diz o mercado e o tipo: "B3 · Ação".
- O exemplo do campo diz o que se digita: "Código ou nome".

## Acessibilidade

- **Teclado:** setas percorrem e dão a volta. Enter escolhe. Esc fecha e mantém o texto.
- **Leitor de tela:** anuncia quantas sugestões chegaram e a linha percorrida.
- **Alvo de toque:** ao menos 44 px por linha.
- **Movimento reduzido:** a lista aparece sem transição.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `hover` na linha percorrida.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`.
- [Raio](../../fundamentos/_gerado/radius.md): `panel` na lista e `control` na linha.
- [Profundidade](../../fundamentos/_gerado/elevation.md): o grupo `raised`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `body`.

## Código

- Componente: [cnt_combobox.dart](../../../../lib/core/widgets/cnt_combobox.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntCombobox<String>(
  label: 'Ativo',
  hint: 'Código ou nome',
  status: CntSuggestionStatus.ready,
  suggestions: [
    CntSuggestion(value: 'ALFA3', title: 'ALFA3', subtitle: 'B3 · Ação'),
  ],
  onSearch: search,
  onSelected: choose,
)
```

Ao escolher, o título vai para o campo. Na Web, `onOpenChanged` avisa a tela que tem um gráfico do TradingView embaixo da lista.

## Relacionados

- [CntSelectField](cnt-select-field.md): poucas opções, sem digitar.
- [CntSearchField](cnt-search-field.md): filtra sem escolher.

Conferido em 2027-01-02.
