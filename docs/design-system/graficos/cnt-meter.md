# CntMeter

Situa um valor numa escala conhecida, com faixas que têm nome.

![CntMeter no tema claro: arco, linear, linear estreito e sem dado, arco sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-meter-claro.png#only-light)
![CntMeter no tema escuro: arco, linear, linear estreito e sem dado, arco sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-meter-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntmeter%2Festados)

**Pergunta que responde:** em que ponto desta escala eu estou?

## Anatomia

1. **Trilho**, dividido em faixas. Os tons são neutros, mais escuros a cada faixa.
2. **Marcador** na posição do valor.
3. **Valor** e **nome da faixa**: no centro do arco, ou acima da barra.
4. **Nomes das faixas**, sob a barra quando cabem, ou numa legenda.

**Variantes**

- **`CntMeter`:** arco aberto embaixo. Para um card com espaço.
- **`CntMeter.linear`:** barra horizontal. Para lugares baixos.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Arco | O valor no centro, com o nome da faixa |
| Linear | A barra com os nomes embaixo |
| Linear, estreito e sem dado | Os nomes viram legenda. Sem valor, "Sem dado" |
| Arco sem dado | "—" no centro e nenhum marcador |
| Carregando | O esqueleto em anel |
| Valores ocultos | Com `private`, somem o valor e o marcador: a posição o revelaria. Sem exemplo no catálogo |

## Estados

| Estado | O que muda |
|---|---|
| Faixa em foco | A leitura mostra onde a faixa começa e termina |

## Quando usar e quando não usar

Use para:

- a diversificação em Risco;
- a nota do checklist fundamentalista do Raio-X.

Não use para:

- um progresso sem faixas com significado: use `CntProgress`. O componente exige pelo menos duas faixas;
- um preço entre mínimo e máximo: use [CntRangeBar](cnt-range-bar.md).

## Conteúdo

- Cada faixa tem um nome, e a ordem é a da escala: em Risco, "Diversificada", "Moderada" e "Concentrada".
- O medidor não julga por cor: não há verde, âmbar nem rosa.

## Acessibilidade

- **Teclado:** as setas percorrem as faixas.
- **Leitor de tela:** lê o rótulo, o valor e a faixa.
- **Tabela:** faixa, de, até e o valor.
- **Cor:** as faixas se separam pelo vão e pelo nome, não só pelo tom.
- **Movimento:** não tem entrada.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `elevated`, `textPrimary`, `textSecondary`, `textTertiary`.
- [Medidas](../fundamentos/_gerado/size.md): `progress`.
- [Gráfico](../fundamentos/_gerado/chart.md): `surface`, no contorno do marcador.

## Código

- Componente: [cnt_meter.dart](../../../lib/core/widgets/cnt_meter.dart)
- História: [chart_new_a_stories.dart](../../../lib/widgetbook/stories/chart_new_a_stories.dart)

```dart
CntMeter.linear(
  score,
  label: 'Nota do checklist',
  bands: const [
    (label: 'Atenção', end: 62),
    (label: 'Equilibrado', end: 82),
    (label: 'Sólido', end: 100),
  ],
)
```

## Relacionados

- `CntProgress`: quanto falta para um alvo.

Conferido em 2027-01-02.
