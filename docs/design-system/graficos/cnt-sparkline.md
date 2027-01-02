# CntSparkline

Desenha a forma recente de um preço num espaço mínimo. O número ao lado é a leitura.

![CntSparkline no tema claro: normal, um ponto, com lacuna, plano, com negativo, 250 pontos, vazio e os três tamanhos com referência](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-sparkline-claro.png#only-light)
![CntSparkline no tema escuro: normal, um ponto, com lacuna, plano, com negativo, 250 pontos, vazio e os três tamanhos com referência](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-sparkline-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntsparkline%2Festados)

**Pergunta que responde:** isto vem subindo ou caindo?

## Anatomia

1. **Linha**, na cor da direção: `positive` se subiu, `negative` se caiu, `textSecondary` se não mudou ou com `neutral`.
2. **Área** clara sob a linha.
3. **Ponto** no último valor.
4. **Referência**, opcional: um tracejado no valor inicial.

Não há eixo, cursor nem tooltip. Os três tamanhos de `CntSparklineSize` são `table` (linha de tabela), `card` (cartão) e `header` (cabeçalho do Raio-X).

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | A linha com a área |
| Um ponto | Um traço reto: menos de três pontos conta como sem dado |
| Com lacuna | O mesmo traço. Um valor inválido anula a série inteira |
| Plano | Linha reta em `textSecondary` |
| Com negativo | A forma não muda. Só a direção dá a cor |
| 250 pontos | A linha comprimida na mesma largura |
| Vazio | O traço reto |
| Três tamanhos, com referência e neutra | Cada tamanho, e uma versão sem cor de ganho |
| Valores ocultos | Não se aplica: não há número nem escala |
| Carregando | O componente não tem esse estado. Use o esqueleto da linha ou do cartão |

## Quando usar e quando não usar

Use para:

- uma tendência em linha de tabela, cartão ou cabeçalho, com o número ao lado.

Não use para:

- ler um valor: use um gráfico com eixo;
- uma série em que subir não é bom nem ruim, sem passar `neutral`.

## Conteúdo

- Sempre com o número da variação por perto.
- `period` completa a frase falada: "em 30 dias".

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** uma imagem com a frase "Alta de 4,2% em 30 dias", "Queda de…", "Estável" ou "Histórico insuficiente".
- **Cor:** a direção também está na forma da linha e no sinal do número ao lado.
- **Movimento:** não tem entrada.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `sparkStroke`.
- [Cor por papel](../fundamentos/_gerado/color.md): `positive`, `negative`, `textSecondary`, `borderSubtle`, `borderStrong`.

## Código

- Componente: [cnt_sparkline.dart](../../../lib/core/widgets/charts/cnt_sparkline.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntSparkline(
  values: closes,
  size: CntSparklineSize.card,
  showReference: true,
  period: 'em 30 dias',
)
```

## Relacionados

- [CntSummitChart](cnt-summit-chart.md): o mesmo preço com leitura, topo e compras.
- `CntDelta`: o número que vai ao lado.

Conferido em 2027-01-02.
