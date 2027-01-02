# CntRangeBar

Mostra onde um preço está entre o mínimo e o máximo de uma faixa.

![CntRangeBar no tema claro: 52 semanas com preço médio, duas referências com uma fora da faixa, dentro de uma linha, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-range-bar-claro.png#only-light)
![CntRangeBar no tema escuro: 52 semanas com preço médio, duas referências com uma fora da faixa, dentro de uma linha, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-range-bar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntrangebar%2Festados)

**Pergunta que responde:** o preço de hoje está perto do mínimo ou do máximo?

## Anatomia

1. **Trilho**, com o mínimo e o máximo nas pontas.
2. **Marcador** no valor atual.
3. **Marcas de referência**, opcionais: preço médio, preço-teto, valor justo. Cada uma é um traço vertical com rótulo.
4. **Botão da tabela.**

A forma `inline` tem só o trilho e as marcas, para dentro de uma linha.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| 52 semanas, com preço médio | O preço atual e a marca do preço médio, que é `private` |
| Duas referências, uma fora da faixa | A de fora encosta na ponta e diz "acima do máximo" ou "abaixo do mínimo" |
| Dentro de uma linha | A forma `inline`, com um valor da pessoa |
| Sem dado | "Sem dado" |
| Carregando | O esqueleto do trilho |
| Valores ocultos | A marca `private` sai do trilho: o lugar dela revelaria o preço. O preço de mercado fica. Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- a faixa de 52 semanas;
- o preço atual contra um preço de referência;
- o disparo de um alerta de preço.

Não use para:

- faixas com nome: use [CntMeter](cnt-meter.md);
- a distância do topo no tempo: use [CntSummitChart](cnt-summit-chart.md).

## Conteúdo

- `minName` e `maxName` completam a frase: "R$ 34,20, a 12% do máximo de 52 semanas".
- Marque com `private` o que é da pessoa, como o preço médio. Ele só some quando os valores estão ocultos. Com `private` no componente todo, fica só a proporção.

## Acessibilidade

- **Teclado:** as setas percorrem os pontos. A forma `inline` não recebe foco.
- **Leitor de tela:** ouve a frase com o valor e a distância do extremo.
- **Tabela:** ponto, valor e diferença do atual. Não existe na forma `inline`.
- **Cor:** o valor atual é um círculo; as referências são traços com nome.
- **Movimento:** não tem entrada.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `textPrimary`, `textSecondary`, `textTertiary`, `borderStrong`.
- [Gráfico](../fundamentos/_gerado/chart.md): `surface`, no contorno do marcador.

## Código

- Componente: [cnt_range_bar.dart](../../../lib/core/widgets/cnt_range_bar.dart)
- História: [chart_new_a_stories.dart](../../../lib/widgetbook/stories/chart_new_a_stories.dart)

```dart
CntRangeBar(
  value: price,
  min: low,
  max: high,
  maxName: 'máximo de 52 semanas',
  marks: [CntRangeMark('Preço médio', average, private: true)],
)
```

## Relacionados

- [CntMeter](cnt-meter.md): uma escala com faixas nomeadas.

Conferido em 2027-01-02.
