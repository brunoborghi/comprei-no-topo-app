# Achados, Onda 16, frente J (Volatilidade em Risco)

Aplica a R-21 em Risco e metas. "Proventos por classe" é de outra frente.

## O que mudou

Em `RiskKpiStrip`, o card de Volatilidade empilha os dois blocos sempre que fica ao lado do medidor. Antes, só empilhava com o medidor em pé, como em 1440. Nenhuma medida nova: saiu a conta que decidia entre as duas formas. Quando o card desce para baixo do medidor (área menor que 1040), os dois blocos seguem lado a lado, como em 1200.

## Medidas

Vazio entre o Sharpe e a borda de baixo do card, na tela pronta:

| Janela | Antes | Depois | No card Concentração |
| :--- | :--- | :--- | :--- |
| 2560 | 198 px | 42 px | 21 px |
| 1920 | 220 px | 64 px | 21 px |
| 1440 | 145 px | 145 px | 21 px |

A sobra não some: em 2560 ainda passa em 21 px a do vizinho. A altura da linha não mudou com a tela pronta.

Durante a espera, o card empilhado é mais alto que o esqueleto do medidor. A linha cresce 44 px em 2560 e em 1920, e o salto quando os dados chegam cai de 65 para 21 px em 2560.

## Conferência

- 112 capturas de Risco e metas, antes e depois, em 390, 768, 1200, 1440, 1920 e 2560. Abaixo de 1920, todas idênticas pixel a pixel. Em 1920 e 2560 muda só o card de Volatilidade; na espera, também a posição do que vem embaixo.
- Valores ocultos: os mesmos percentuais e índices de antes. Nada novo aparece.

## Observações

- A forma depende da área, e não da janela. Com a barra lateral recolhida, a mudança começa em cerca de 1724 px de janela, e não em 1920.
- À direita do Sharpe a segunda linha fica vazia, como em 1440. É a forma aprovada.
- "Maiores exposições" continua com cinco posições e com a sobra embaixo.

Não conferi no navegador.
