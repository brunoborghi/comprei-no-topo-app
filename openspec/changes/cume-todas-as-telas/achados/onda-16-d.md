# Achados, Onda 16, frente D (altura da linha)

Trata os dois estouros anotados em `onda-16-c.md`. Os dois tinham a mesma causa.

## Causa

`CntEqualHeightRow` mede cada filho e estica os mais baixos até a altura do maior. O esticado recebia largura e altura exatas. No Flutter, um filho com medida exata vira limite de relayout: quando o conteúdo dele muda, o pedido de nova medida para ali e a linha não fica sabendo. O filho continua na altura antiga e estoura. O maior da linha nunca teve o problema, porque não é esticado.

| Onde | O que cresce depois | Estouro |
| :--- | :--- | :--- |
| Risco e metas, área larga | `CntPending` segura o esqueleto do card por 400 ms (`CntMotion.skeletonHold`). "Desvio da meta" já tinha saído da espera quando "Correlação entre classes" trocou o esqueleto pela grade, num quadro em que só ela mudou | 121 px |
| `raio-x-tecnica` em 390 | A coluna de `CntMetric` (`cnt_card.dart`) num indicador de 142 px de largura | 0,2 px |

Com um avanço único de 1 s, os dois cards saem da espera no mesmo quadro. Por isso `cume_risco_test.dart` passava.

O defeito pode aparecer com qualquer número de classes: depende da ordem em que os cards saem da espera e de qual é o mais alto.

## Correção

O teto de altura do filho esticado ganhou uma folga de 1e-10 (`precisionErrorTolerance`). A medida deixa de ser exata, e a mudança do filho volta a chegar à linha. A API não mudou.

Tentei antes só a altura mínima, sem teto. O estouro sumia, mas as linhas de "Maiores altas e quedas" subiam 5 px na Visão geral: `Stack` descarta a mínima, e `Align` só centraliza na altura da linha se houver teto. Há um teste para isso.

Custo: quando o conteúdo de um filho esticado muda de medida, a linha mede os filhos de novo. Antes só o maior causava isso. Quadros não foram medidos.

## Conferência

- Gerador de capturas inteiro, antes e depois: 604 de 619 casos passavam, agora passam os 619. 597 imagens são idênticas pixel a pixel.
- As 22 que mudam: 10 de Risco e metas em 2560, na aba Risco, e 12 de Mercado, só pela hora do preço e pela contagem da vela, que usam o relógio da máquina.
- As 308 imagens do catálogo, geradas nesta máquina com o componente antigo e com o novo, fora de `test/golden`, são idênticas. Nenhuma referência precisa mudar.

Não conferi no navegador.
