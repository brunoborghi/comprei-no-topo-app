# Achados, Onda 3 (gráficos)

30/12/2026. Tarefas 3.1 a 3.7.

## Conferir

- **O mapa de posições continua sem entrada.** Ele não tem base de onde crescer. A pergunta é a Q-3.1 de [decisoes.md](../decisoes.md). Por isso 3.3 fica aberta.
- **Montagem da Independência, sem conclusão.** O quadro que monta a tela leva de 163 a 249 ms. Com a entrada, foi mais lento em cinco das seis rodadas finais, e a mediana subiu 4,5 ms. Entre rodadas da mesma versão a diferença chega a 86 ms, então não dá para separar o efeito do ruído. Os quadros da entrada em si e os da rolagem não pioraram mais de 0,5 ms. A entrada ficou. Quem ler o limite de 2 ms como valendo também para o quadro de montagem deve rever `CntWaterfall`.
- **Nenhum dos três gráficos está no Raio-X.** A tela foi medida como controle. `CntWaterfall` está na Independência e no Imposto de Renda, e essas duas entraram na medição. No Imposto de Renda, a cascata não apareceu no primeiro quadro da tela: a entrada dela não foi medida ali.
- **A rosca refaz a entrada numa lista preguiçosa.** `CntAllocationDonutChart` usa `TweenAnimationBuilder`, sem guardar o estado. Visto na leitura do código, fora dos arquivos desta onda. Não foi corrigido.

## 3.1, reentrada

- A projeção da Independência tinha `ValueKey(years)`: trocar o prazo recriava o gráfico. A chave saiu.
- O histórico do Focus tinha o ano na identidade. Agora só o indicador, que é outro gráfico e pode recriar.

## 3.3, forma da entrada

- `CntWaterfall`: as barras e as ligações crescem do zero, em sequência, em pé e em lista.
- `CntDriftChart`: as barras crescem da meta para os lados, uma linha depois da outra.
- O atraso, o teto e a curva são os do gráfico de barras, numa função só (`chartMarkGrowth`). Nenhum valor novo.
- Nomes e valores estão no lugar desde o primeiro quadro.
- Na cascata, os textos são gravados uma vez e repetidos durante a entrada, em vez de medidos a cada quadro.

As regras escritas nas duas histórias ganharam uma linha. As imagens `cnt_waterfall` e `cnt_drift_chart`, no escuro e no claro, mudam por isso e precisam ser regravadas no CI Linux.

## 3.5, volta à tela

`CntChartFrame` refazia a entrada ao sair de uma lista preguiçosa e voltar. Agora guarda o estado, como `CntEntrance`. O ponto escolhido também fica. Em troca, o gráfico já visto continua na memória enquanto a lista existir.

## 3.2 e 3.4, quadros na Web em 2560

Compilação `--release`, 2560 por 900, tema escuro, dados de exemplo, Chrome sem janela, um Chrome por execução, seis de cada, versões intercaladas. Tempo de trabalho por quadro, em ms. **Outros processos de `flutter` rodavam ao mesmo tempo** (CPU de 56% a 100%, de 12 a 15 `flutter_tester` nas amostras). Só se comparam colunas da mesma série. "Antes" é `3ae4e3c9`.

**Rolagem, p95 de cada rodada**

| Tela | Série | Antes | Depois | Mediana |
|---|---|---|---|---|
| Visão geral | final | 7,7 · 5,7 · 6,4 · 8,8 · 6,5 · 7,0 | 7,2 · 5,7 · 5,9 · 8,2 · 8,9 · 6,9 | 6,8 para 7,1 |
| Risco e metas | final | 3,2 · 2,8 · 2,5 · 3,5 · 3,1 · 3,3 | 3,6 · 2,4 · 2,4 · 3,5 · 3,2 · 2,9 | 3,2 para 3,0 |
| Independência | final | 8,1 · 7,2 · 6,6 · 8,9 · 7,6 · 7,0 | 7,4 · 5,9 · 6,4 · 8,3 · 8,0 · 7,2 | 7,4 para 7,3 |
| Imposto de Renda | final | 7,4 · 8,3 · 7,9 · 9,0 · 8,5 · 8,4 | 6,4 · 6,8 · 8,7 · 9,0 · 7,9 · 8,8 | 8,3 para 8,3 |
| Raio-X | primeira | 11,6 · 10,5 · 10,9 · 12,2 · 10,3 · 9,2 | 13,1 · 10,8 · 10,4 · 12,2 · 9,6 · 10,9 | 10,7 para 10,9 |

**Ao abrir a tela, série final, mediana de seis rodadas**

| Tela | p95 da abertura inteira | p95 depois do quadro de montagem (até 700 ms) |
|---|---|---|
| Visão geral | 30,8 para 29,0 | 27,1 para 27,5 |
| Risco e metas | 69,3 para 67,7 | 8,5 para 8,8 |
| Independência | 223,6 para 228,1 | 16,1 para 16,6 |
| Imposto de Renda | 137,3 para 117,3 | 6,2 para 5,4 (dois quadros) |

A abertura tem poucos quadros, e o p95 dela é quase sempre o próprio quadro de montagem. Nas outras medidas nenhuma tela passou de 2 ms.

- A primeira série mediu a versão que ainda refazia os textos da cascata a cada quadro. O Raio-X não foi medido de novo com a versão final: ele não usa os três gráficos, e o que muda nele é a guarda de estado, que já estava na primeira série.
- Uma tentativa do Raio-X "antes" falhou ao abrir o Chrome e foi refeita.
- Uma série intermediária foi interrompida e descartada: o servidor de exemplo abriu na pasta errada, e o Imposto de Renda mostrava erro.

**Mapa de posições, para a Q-3.1.** Uma cópia fora do repositório revelou o mapa da esquerda para a direita. Os quadros depois da montagem ficaram em 3,3 a 4,8 ms em quatro das seis rodadas, e em 33,2 e 133,7 nas outras duas. Sem a entrada, duas rodadas também tiveram picos (147,8 e 116,3).

## 3.7, camada por seção com coluna lateral

Só a Visão geral e Pendências usam `aside`. A Visão geral já tem um `RepaintBoundary` por bloco. A falta é real: num teste temporário, rolar uma página com `aside` pintou de novo todas as seções. O ganho medido, porém, é pequeno:

| Tela | Sem a camada, p95 | Com a camada, p95 | Mediana |
|---|---|---|---|
| Pendências (altura 400, para ter o que rolar) | 2,9 · 2,5 · 3,3 · 2,5 · 2,4 · 2,9 | 2,2 · 2,3 · 2,4 · 2,3 · 2,7 · 2,0 | 2,7 para 2,3 |
| Visão geral | 7,4 · 8,3 · 7,7 · 8,1 · 7,4 · 6,9 | 7,5 · 7,2 · 7,3 · 7,6 · 6,6 · 6,0 | 7,6 para 7,3 |

Vai no mesmo sentido em cinco de seis rodadas nas duas telas, mas é menor que a diferença entre rodadas da mesma versão. O ganho não se confirmou, e `CntPageScaffold` não mudou.

## Escolhas sem decisão escrita

- O desvio escrito e os nomes não acompanham a barra: já aparecem no lugar final.
- A entrada do desvio fica por fora da tabela de dados: abrir a tabela e voltar não a refaz.
- Pendências foi medida com 400 px de altura. Com 900 ela não rola.

## Não conferido

O movimento não foi visto em vídeo nem a olho, só por testes e por capturas paradas. Celular, tablet, Android, iOS e outros navegadores não foram medidos.
