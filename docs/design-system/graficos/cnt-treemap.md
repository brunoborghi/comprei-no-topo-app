# CntTreemap

Mostra o peso de cada posição pela área e a variação dela pela cor.

![CntTreemap no tema claro: variação do dia, por classe, celular, uma posição, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-treemap-claro.png#only-light)
![CntTreemap no tema escuro: variação do dia, por classe, celular, uma posição, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-treemap-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcnttreemap%2Festados)

**Pergunta que responde:** o que pesa na minha carteira, e como cada coisa foi hoje?

## Anatomia

1. **Retângulo:** uma posição. A área é o peso na carteira.
2. **Grupo:** as posições da mesma classe ficam juntas, com o nome dela no canto.
3. **Código e número**, quando cabem. Retângulo pequeno fica sem texto, e a queda sem número ganha hachura.
4. **"Outros":** as posições pequenas demais de uma classe.
5. **Controle "Variação" e "Classe":** troca o que a cor diz.
6. **Leitura:** em repouso, a maior posição.
7. **Legenda** da escala.

Na cor por variação, a escala satura em `changeRange`, 3% por padrão. Posição sem variação fica neutra.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Variação do dia | Escala de ganho e perda |
| Por classe | A cor de cada classe |
| Celular | Altura menor. O toque abre uma folha com o detalhe |
| Uma posição | Um retângulo só |
| Valores ocultos | Some o saldo. Áreas e percentuais ficam |
| Vazio | O aviso de gráfico sem dados |
| Carregando | O esqueleto do mapa |

## Estados

| Estado | O que muda |
|---|---|
| Posição em foco | Contorno, e a leitura passa a ser a dela |
| Toque no computador | Abre a posição, por `onOpen` |
| Toque no celular | Abre a folha com saldo, peso e variação. Dela se vai ao Raio-X |
| Toque em "Outros" | Abre a lista das posições somadas |

## Quando usar e quando não usar

Use para:

- a carteira inteira num relance, na Visão geral.

Não use para:

- comparar pesos parecidos: áreas enganam. Use uma tabela;
- a divisão só por classe: use [CntAllocationBar](cnt-allocation-bar.md).

## Conteúdo

- `period` diz de quando é a variação: "hoje".
- "Outros" não tem variação própria.

## Acessibilidade

- **Teclado:** as quatro setas vão à posição vizinha; Home e End, às pontas; Enter abre; Esc solta.
- **Leitor de tela:** ouve código, classe, peso e variação.
- **Tabela:** posição, classe, saldo, peso e variação.
- **Cor:** o número tem sinal. Sem número, a queda é hachurada. Por classe, em alto contraste, há um padrão para cada uma.
- **Movimento reduzido:** o mapa aparece pronto. Sem isso, é revelado da esquerda para a direita. As áreas não crescem: mudariam o dado.

## Tokens

- [Cor de dado](../fundamentos/_gerado/data.md): `gainLoss`, `assetClass`.
- [Cor por papel](../fundamentos/_gerado/color.md): `elevated`, `negative`, `textSecondary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `stackGap` e o grupo `pattern`.

## Código

- Componente: [cnt_treemap.dart](../../../lib/core/widgets/cnt_treemap.dart)
- História: [chart_new_b_stories.dart](../../../lib/widgetbook/stories/chart_new_b_stories.dart)

```dart
CntTreemap(
  items: const [
    CntTreemapItem(
      label: 'ALFA3', assetClass: 'Ações BR', value: 60, change: 1.2,
    ),
  ],
  masked: masked,
  onOpen: (item) => open(item.label),
)
```

## Relacionados

- [CntAllocationDonutChart](cnt-allocation-donut-chart.md): a divisão por classe, com o total.

Conferido em 2027-01-02.
