# Achados da onda 15b, frente D (avisos)

## 15b.9 na Visão geral, em Pendências e em Risco e metas

- Sem conexão e com leitura falha, as três telas mostram um aviso só, `PortfolioReadNotice`, com a hora da carteira (`lastReadAt`) e uma nova tentativa.
- A falha sem dado também é um aviso só, com a causa "Você está sem conexão.". Em Risco e metas é `PortfolioReadFailure`. Na Visão geral e em Pendências continua `CntLoadFailure` no tamanho da página (VG-15), que `PortfolioReadFailure` não aceita.
- A hora das cotações continua na faixa de indicadores da Visão geral, que fala das cotações.

## Aberto

- **Independência (15b.9).** O aviso de conexão tem frase própria, "A simulação continua, com a última carteira carregada.". Falta decidir se fica a frase ou a hora. Por isso a tarefa continua aberta.
- **`_MaskedProjection` fica.** O componente não desenha o mesmo: `CntFireProjectionChart` usa `zeroBaseline: true`, e o gráfico da tela, não. Com valores ocultos, a escala vertical muda e as curvas mudam de lugar. Na comparação dos dois desenhos com 900 de largura e os dados do catálogo, 36.402 de 384.300 pixels mudaram sem cenários, e 51.867 de 385.200 com cenários. Com a base no zero nos dois, nenhum pixel mudou: é a única diferença. Falta decidir se a projeção com valores ocultos passa a partir do zero, como a dos valores à vista. Se sim, a troca pode ser feita, com o ajuste em `cume_independencia_test.dart`.

## Escolhas sem decisão escrita

- **Lugar do aviso em Risco e metas e na Visão geral:** o de leitura falha sai do começo do conteúdo e vai para `notice`, como nas quatro telas já feitas.
- **Catálogo:** estados novos "Dado antigo sem conexão" e "Falha sem conexão" nas três telas. As telas não têm imagem de referência.
