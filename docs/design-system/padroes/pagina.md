# Página e primeira dobra

Para quem desenha ou programa uma tela inteira. Ao fim, você sabe o que vem primeiro, como o conteúdo ocupa a largura e o que fica preso na tela.

![Visão geral no computador: frase de abertura, patrimônio, indicadores e gráfico](https://brunoborghi.github.io/comprei-no-topo-app/img/telas/visao-geral-1440.png)

Toda tela do menu é montada sobre [CntPageScaffold](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntpagescaffold%2Festados). Ele cuida das margens, das abas, do aviso e dos estados. A tela entrega só o conteúdo.

## A ordem da primeira dobra

1. As abas da página, quando há, e o aviso que pede ação.
2. A [frase de abertura](../conteudo/frases-e-caminhos.md), quando há o que dizer.
3. O valor principal, sem card.
4. Os indicadores de apoio, em `CntStatStrip`.
5. Os [caminhos](../conteudo/frases-e-caminhos.md#caminhos), quando há.
6. Busca e filtros. Se eles mudam os indicadores, como no Extrato, vêm antes deles.
7. O gráfico ou a lista que explica o valor.

Só o valor principal usa a fonte de destaque num número. No máximo um elemento da dobra tem fundo violeta cheio: a ação principal.

O valor principal cresce com o texto ampliado só até 130%. Acima disso ele empurraria o resto da dobra, e quem amplia já o lê bem.

## Largura

O conteúdo ocupa a área entre as margens em qualquer janela. Não há largura máxima de página. Com mais espaço entram mais colunas, e não mais folga.

| Largura | Margem | Moldura |
|---|---|---|
| Abaixo de 680 | 16 | Barra inferior e cabeçalho |
| 680 a 767 | 24 | A mesma |
| 768 a 1199 | 24 | Barra lateral recolhida |
| 1200 a 1439 | 24 | Barra lateral aberta ou recolhida |
| A partir de 1440 | 32 | A mesma |

As larguras de mudança estão na [tabela gerada](../fundamentos/_gerado/breakpoint.md), e os espaços, em [espaço](../fundamentos/_gerado/space.md).

- **Blocos lado a lado** entram em [CntFlowGrid](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntflowgrid%2Festados), com a menor largura em que cada um ainda se lê. A conta usa a área disponível, e não a janela: acerta também com a barra lateral recolhida ou um painel aberto.
- **Indicadores** têm de 160 a 392 px cada e ficam à esquerda. Não se esticam até o fim da linha.
- **Coluna lateral** aparece a partir de 1200 px, com 29% da área, entre 320 e 392 px. Abaixo disso o conteúdo dela desce.
- **Leitura longa**, de vários parágrafos, para em 680 px, com `CntReadingWidth`: carta, tese, análise da IA. Aviso, ajuda e frase de abertura usam a largura toda.
- **Mudar de coluna não perde nada.** O que foi escrito, aberto ou rolado continua.

Cada tela é conferida em 390, 768, 1200, 1440, 1920 e 2560 px: ver [Testar](../../guias/testar.md).

![Visão geral no celular: os mesmos blocos numa coluna](https://brunoborghi.github.io/comprei-no-topo-app/img/telas/visao-geral-390.png)

## O que fica preso

- **Título da tela:** no cabeçalho da moldura.
- **Abas da página:** presas no topo ao rolar. O divisor embaixo delas aparece quando há conteúdo por baixo. A aba fica no endereço, com `?tab=`.
- **Controles da página** (período, ano): à direita das abas a partir de 768 px, e abaixo delas no celular.
- **Rodapé:** só para o que se confere e confirma durante uma edição longa, como a soma das metas. Ocupa até 40% da altura e rola por dentro.

## Blocos que a pessoa organiza

As telas do investidor declaram os blocos em `<funcionalidade>_surfaces.dart`, e a pessoa muda a ordem, a largura e a presença deles no modo Organizar. Quem nunca organizou vê a ordem padrão. Por isso:

- cada bloco se entende sozinho, sem depender do vizinho;
- o bloco se lê na menor largura que aceita;
- o `id` do bloco vai para a conta: não muda nem é reaproveitado.

As medidas do modo estão na [tabela gerada](../fundamentos/_gerado/arrange.md).

## Relacionados

- [Estados](estados.md): o que a página mostra sem dado.
- [Exceções aprovadas](excecoes.md): onde uma tela foge destas regras.
- [Criar uma tela](../../guias/nova-tela.md): o passo a passo no código.

Conferido em 2027-01-02.
