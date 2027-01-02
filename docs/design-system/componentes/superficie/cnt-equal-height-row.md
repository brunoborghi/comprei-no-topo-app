# CntEqualHeightRow

Uma linha em que todos os blocos têm a altura do maior. Assim as bordas de baixo ficam alinhadas.

![CntEqualHeightRow no tema claro: dois blocos iguais e dois blocos na proporção de dois para um](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-equal-height-row-claro.png#only-light)
![CntEqualHeightRow no tema escuro: dois blocos iguais e dois blocos na proporção de dois para um](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-equal-height-row-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntequalheightrow%2Festados)

## Anatomia

1. **Blocos** (`children`), lado a lado.
2. **Vão** (`gap`) entre eles.

## Variantes

| Variante | Quando escolher |
|---|---|
| Larguras iguais | Blocos de mesma importância |
| `flexes` | Um bloco precisa de mais largura: um gráfico ao lado de um resumo |

## Quando usar e quando não usar

Use para:

- dois ou três cards que se leem juntos, numa área com largura garantida.

Não use para:

- área que pode ficar estreita: a linha não quebra nem empilha. Use [CntFlowGrid](cnt-flow-grid.md);
- blocos de alturas muito diferentes: sobra um vazio no menor.

A altura é medida em duas passadas. Por isso funciona também com gráficos e com conteúdo que depende da largura.

## Acessibilidade

- **Teclado:** não recebe foco. A ordem do Tab é a dos blocos.
- **Leitor de tela:** os blocos são lidos da esquerda para a direita.
- **Texto ampliado:** os blocos crescem em altura, todos juntos.

## Código

- Componente: [cnt_primitives.dart](../../../../lib/core/widgets/cnt_primitives.dart)
- História: [surface_stories.dart](../../../../lib/widgetbook/stories/surface_stories.dart)

```dart
CntEqualHeightRow(
  flexes: const [2, 1],
  children: [chartCard, summaryCard],
)
```

## Relacionados

- [CntFlowGrid](cnt-flow-grid.md): muda o número de colunas com a largura.

Conferido em 2027-01-02.
