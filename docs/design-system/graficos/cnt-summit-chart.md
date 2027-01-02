# CntSummitChart

Mostra quanto a pessoa tem, onde esteve o maior valor e a distância até ele. É a linha e o alfinete da marca com o dado real.

![CntSummitChart no tema claro: abaixo do topo, no topo, com compras, um ponto, lacuna, valores ocultos, compacta, carregando e por dia](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-summit-chart-claro.png#only-light)
![CntSummitChart no tema escuro: abaixo do topo, no topo, com compras, um ponto, lacuna, valores ocultos, compacta, carregando e por dia](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-summit-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntsummitchart%2Festados)

**Pergunta que responde:** quanto tenho, como cheguei aqui e quão longe estou do topo?

## Anatomia

1. **Frase do topo**, acima do desenho. Só aparece com "Mostrar leitura dos gráficos" ligado, quando ainda não há topo a medir, ou no topo, com o selo "Novo topo".
2. **Leitura:** o valor do ponto escolhido, a data e a nota. Sem escolha, vale o último ponto.
3. **Linha do patrimônio**, em `primary`, com área.
4. **Linha do investido**, tracejada e sem área. Só existe se algum ponto traz o valor investido.
5. **Nível do topo:** tracejado, do maior valor até a borda direita, com o rótulo "TOPO".
6. **Distância:** a hachura entre o nível e a linha.
7. **Ponto de chegada:** o último valor conhecido.
8. **Alfinetes**, opcionais: as compras. Rosa quando a compra foi perto da máxima; na cor do texto, nas demais.
9. **Marcas na base**, opcionais: os meses com aporte.
10. **Controles:** ponto anterior, próximo ponto, ampliar seis pontos e ver os dados em tabela. O de ampliar aparece a partir de sete pontos.

A versão `CntSummitChart.compact` tem 120 px de altura e só o desenho: sem eixo, cursor, controles nem aportes. Serve a um card que leva ao gráfico inteiro.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal, abaixo do topo | O nível, a hachura e a distância na nota |
| No topo | O ponto de chegada é o próprio topo, sem hachura, e o selo "Novo topo" aparece |
| Um ponto | Não há topo a medir. O gráfico avisa que a linha aparece a partir do segundo mês |
| Com lacuna | A linha se interrompe onde falta saldo. Lacuna nunca vira zero |
| Com estimativa | O trecho estimado é tracejado, e a leitura diz "Estimado" |
| Valores ocultos | Somem o dinheiro dos eixos, da leitura e do leitor de tela. O percentual da distância fica: não revela quanto a pessoa tem |
| Carregando | O esqueleto do gráfico |
| Plano, ou com menos de três valores | Sem nível, hachura nem fase. O plano está sem exemplo no catálogo |
| Com valor negativo | O topo só existe se o maior valor for positivo. Sem exemplo no catálogo |
| Muitos pontos | O catálogo mostra noventa dias. Acima de `maxPoints`, a série é reduzida para desenhar |
| Vazio | A moldura mostra o aviso de gráfico indisponível. Sem exemplo no catálogo |

**Período.** Se os dados são só um trecho da história, passe o topo de toda ela em `summit`. A frase continua a ser sobre a história inteira, e o desenho não inventa outro topo. Para falar só do trecho, passe a frase em `readout`.

## Estados

| Estado | O que muda |
|---|---|
| Cursor ou dedo sobre o desenho | A leitura passa a ser a do ponto. Ao sair com o mouse, volta ao ponto fixado |
| Ponto fixado | Com clique, arraste ou teclado. Solta com Esc ou com um toque fora |
| Trecho medido | Arraste com Shift, ou dois dedos |
| Ampliado | Uma janela de seis pontos, com o período escrito embaixo |
| Em tabela | Os mesmos dados, no lugar do desenho |
| Novo topo (`celebrate`) | Uma onda no último ponto, uma vez. Quem usa garante que é uma por topo |

## Quando usar e quando não usar

Use para:

- o patrimônio ao longo do tempo;
- o valor de uma posição, com as compras em `pins`;
- a maior queda da carteira.

Não use para:

- comparar com CDI, Ibovespa ou outro índice: use `CntBenchmarkReturnChart`;
- a história da carteira com um alfinete por mês, na Travessia: use `CntJourneyChart`;
- uma tendência em linha de lista: use `CntSparkline`;
- só o número da distância, sem desenho: use `CntSummitMetric`, que está no mesmo arquivo.

## Conteúdo

- O título da seção fica fora do gráfico. `title` é para o leitor de tela.
- `seriesLabel` diz o que a linha é: "Patrimônio" ou "Posição".
- A nota do ponto diz a distância do topo e o ganho sobre o investido. Se a tela já disse a distância em outro lugar, use `gap` para não repetir o número.
- O nome da fase do ponto, como "Paciência", só aparece com o tom descontraído ligado.

## Acessibilidade

- **Teclado:** o desenho recebe foco. As setas para os lados trocam de ponto; Home e End vão às pontas; Esc solta o ponto.
- **Leitor de tela:** lê a frase do topo e um resumo da série, mesmo com a frase fora da tela. O gesto de aumentar e diminuir troca de ponto, e cada um é lido com data, valores e compras.
- **Tabela:** o botão "Ver dados do gráfico" troca o desenho por uma tabela.
- **Versão compacta:** é lida como uma imagem, com a mesma frase e o mesmo resumo.
- **Cor:** a linha do investido é tracejada e a distância é hachurada. Nenhuma depende só da cor.
- **Movimento reduzido:** a linha aparece pronta e não há onda.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `linePrimary`, `invested` (o tracejado), `hatchStep`, `heightCompact`, `heightMedium`, `heightWide`, `maxPoints`.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `textTertiary`, `topLevel`, `negative`, `pin`.
- [Medidas](../fundamentos/_gerado/size.md): `endDot`, `pin`, `pinHalo`.
- [Movimento](../fundamentos/_gerado/motion.md): `deliberate` na entrada da linha e `ripple` na onda.

Sem `height`, a altura depende da largura do gráfico.

## Código

- Componente: [cnt_summit_chart.dart](../../../lib/core/widgets/charts/cnt_summit_chart.dart), sobre a moldura comum [cnt_chart_frame.dart](../../../lib/core/widgets/cnt_chart_frame.dart). O topo é medido em [cnt_high_water.dart](../../../lib/core/utils/cnt_high_water.dart).
- História: [signature_a_stories.dart](../../../lib/widgetbook/stories/signature_a_stories.dart)

```dart
CntSummitChart(
  data: months,
  isMasked: masked,
  showContributions: true,
  loading: loading,
  summit: wholeHistory,
)
```

## Relacionados

- `CntChartFrame`: a moldura comum, com leitura, cursor, controles e tabela.
- `CntPinChart`: a ilustração da marca, sem dado da pessoa.
- `CntPurchaseLabel`: a etiqueta que aparece com o cursor num alfinete.

Conferido em 2027-01-02.
