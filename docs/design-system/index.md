# Design System

Para quem desenha, escreve ou programa uma tela do Comprei no Topo. Ao fim, você sabe onde está cada regra e como achar um componente.

## O que é

O conjunto de cores, letras, medidas, componentes e padrões das telas do produto, na Web, no Android e no iOS. O nome da identidade é Cume. O desenho vem da marca: a linha do patrimônio, o alfinete da compra e o nível do topo tracejado.

A página descreve o que existe no código. Se as duas coisas divergirem, vale o código, e a página precisa ser corrigida.

## Onde está cada coisa

| Procuro | Está em |
|---|---|
| O valor de uma cor, letra ou medida | Tabelas geradas do contrato: [cor por papel](fundamentos/_gerado/color.md), [tipografia](fundamentos/_gerado/typography.md), [espaço](fundamentos/_gerado/space.md), [raio](fundamentos/_gerado/radius.md), [traço](fundamentos/_gerado/stroke.md), [medidas](fundamentos/_gerado/size.md), [elevação](fundamentos/_gerado/elevation.md), [movimento](fundamentos/_gerado/motion.md), [opacidade](fundamentos/_gerado/opacity.md), [densidade](fundamentos/_gerado/density.md) |
| As cores de um gráfico | [Cor de dado](fundamentos/_gerado/data.md) e [gráfico](fundamentos/_gerado/chart.md) |
| Um componente | Uma página por componente, na pasta da família. Prontas: [CntButton](componentes/acoes/cnt-button.md) e [CntAmount](componentes/dados/cnt-amount.md) |
| Um gráfico | Uma página por gráfico. Pronta: [CntSummitChart](graficos/cnt-summit-chart.md) |
| O logotipo | [Marca](marca/README.md) |
| Um componente funcionando | [O catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/), com tema, largura, densidade e valores ocultos à escolha. Abre sem conta e usa dados de exemplo |

As demais páginas estão em escrita. Até lá, a regra de cada uma está no [texto anterior](../historico/design-system/componentes.md), escrito como plano de obra: confira no código antes de usar.

## Escrever a página de um componente

1. Copie o [modelo](_modelo-componente.md) para a pasta da família, com o nome do componente em minúsculas e hífens: `CntKpiCard` vira `componentes/dados/cnt-kpi-card.md`. Gráfico vai direto em `graficos/`.
2. Escreva com o arquivo do componente e a história abertos.
3. Rode `node tool/docs/ds_check.cjs` e `node tool/docs/links_check.cjs`.

Conferido em 2027-01-02.
