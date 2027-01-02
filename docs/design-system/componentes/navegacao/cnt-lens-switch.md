# CntLensSwitch

Troca a visão do app entre Técnica e Fundamentos. A troca muda a ordem dos blocos, das abas e das colunas, e nenhum dado some.

![CntLensSwitch no tema claro: a chave no cabeçalho e, na largura toda, em Conta](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-lens-switch-claro.png#only-light)
![CntLensSwitch no tema escuro: a chave no cabeçalho e, na largura toda, em Conta](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-lens-switch-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntlensswitch%2Festados)

## Anatomia

1. **Duas opções**, num [CntSegmentedTabs](cnt-segmented-tabs.md).

`CntLensFade` é a outra metade: envolve o que muda de ordem e faz a troca aparecer aos poucos.

## Variantes

| Opção | Quando escolher |
|---|---|
| Do tamanho do texto | No cabeçalho de uma tela que muda de ordem. É o padrão |
| `expand` | Em Conta, na largura toda |

## Estados

| Estado | O que muda |
|---|---|
| Fundamentos | É o padrão de quem nunca escolheu |
| Técnica | A outra visão |
| Sem `LensCubit` acima na árvore | A chave não aparece |

## Quando usar e quando não usar

Use para:

- o cabeçalho de uma tela com ordem diferente em cada visão.

Não use para:

- outra escolha de visão ou período: use [CntSegmentedTabs](cnt-segmented-tabs.md);
- esconder dado. Quem esconde é a pessoa, no modo Organizar.

A escolha vale para todas as telas e fica guardada no aparelho.

`CntLensFade` troca a ordem de uma vez e anima só a opacidade. Assim os blocos não perdem o estado. Não tem exemplo próprio no catálogo.

## Acessibilidade

- **Teclado:** o de [CntSegmentedTabs](cnt-segmented-tabs.md).
- **Leitor de tela:** o grupo se chama "Visão", e cada opção diz se está escolhida.
- **Alvo de toque:** ao menos 44 px.
- **Movimento reduzido:** o conteúdo troca sem esmaecer.

## Tokens

- [Movimento](../../fundamentos/_gerado/motion.md): `base`, em `CntLensFade`.

O resto vem de [CntSegmentedTabs](cnt-segmented-tabs.md).

## Código

- Componente: [cnt_lens_switch.dart](../../../../lib/core/widgets/cnt_lens_switch.dart)
- História: [lens_a_stories.dart](../../../../lib/widgetbook/stories/lens_a_stories.dart)

```dart
CntLensFade(
  lens: lens,
  child: Column(children: blocksFor(lens)),
)
```

## Relacionados

- [CntSegmentedTabs](cnt-segmented-tabs.md): o controle por baixo.

Conferido em 2027-01-02.
