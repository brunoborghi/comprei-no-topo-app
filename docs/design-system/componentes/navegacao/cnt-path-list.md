# CntPathList

Até três caminhos que saem de uma tela, escritos com os dados dela. Cada um leva aonde a pessoa pode agir.

![CntPathList no tema claro: três caminhos, um só com outro título e dois com texto longo no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-path-list-claro.png#only-light)
![CntPathList no tema escuro: três caminhos, um só com outro título e dois com texto longo no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-path-list-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntpathlist%2Festados)

## Anatomia

1. **Título** da lista, "Caminhos" se ninguém disser outro.
2. **Linha:** o texto do caminho e uma seta.
3. **Divisor** acima de cada linha.

## Variantes

Uma forma só. O destino de um caminho pode ser outra tela, um ativo ou um lugar da própria tela.

`CntPathList.optional` devolve nulo quando não há caminho. Use-o numa lista de seções, para não sobrar um intervalo vazio.

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima e pressionada | Véu cinza, um pouco mais largo que o texto. A linha encolhe ao toque |
| Sem como abrir | O caminho não aparece |
| Sem nenhum caminho | A lista não aparece |

## Quando usar e quando não usar

Use para:

- o fim de uma tela que mostrou algo sobre o qual se pode agir.

Não use para:

- um link fixo, igual para todo mundo: use [CntActionLink](../acoes/cnt-action-link.md);
- ações que gravam: use [CntActionGroup](../acoes/cnt-action-group.md).

Passe os caminhos do mais ao menos importante. Só os três primeiros aparecem.

## Conteúdo

- O texto vem das funções de [cnt_paths.dart](../../../../lib/core/utils/cnt_paths.dart). Não o escreva na tela.
- O caminho nunca cita dinheiro nem quantidade. Por isso funciona com os valores ocultos.

## Acessibilidade

- **Teclado:** cada linha é uma parada do Tab; Enter e Espaço abrem.
- **Leitor de tela:** o título é um cabeçalho, e cada linha é lida como botão.
- **Alvo de toque:** a linha inteira, com ao menos 44 px.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary` na seta.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label` no título e `bodyStrong` na linha.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`, `iconMd`.
- [Espaço](../../fundamentos/_gerado/space.md): `x2`, `x3`.

## Código

- Componente: [cnt_path_list.dart](../../../../lib/core/widgets/cnt_path_list.dart). Os destinos estão em [cnt_path.dart](../../../../lib/core/navigation/cnt_path.dart).
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

```dart
children: [
  content,
  ?CntPathList.optional(context, [
    ?goalDriftPath(drifts),
    ?topPositionPath(positions),
  ]),
]
```

## Relacionados

- [CntActionLink](../acoes/cnt-action-link.md): um link só.
- `CntLeadLine`: a frase que abre a página.

Conferido em 2027-01-02.
