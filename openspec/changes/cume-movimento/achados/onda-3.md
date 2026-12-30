# Achados, Onda 3 (gráficos)

30/12/2026. Tarefas 3.1 a 3.7, em duas passadas. A segunda aplica as respostas P-20 a P-23.

## Conferir

- **Montagem da Independência, sem conclusão.** O quadro que monta a tela leva de 163 a 249 ms. Com a entrada, foi mais lento em cinco das seis rodadas finais, e a mediana subiu 4,5 ms. Entre rodadas da mesma versão a diferença chega a 86 ms, então não dá para separar o efeito do ruído. Os quadros da entrada em si e os da rolagem não pioraram mais de 0,5 ms. A entrada ficou. O limite de 2 ms não vale para esse quadro (P-21).
- **Nenhum dos três gráficos está no Raio-X.** A tela foi medida como controle. `CntWaterfall` está na Independência e no Imposto de Renda, e essas duas entraram na medição. No Imposto de Renda, a cascata não apareceu no primeiro quadro da tela: a entrada dela não foi medida ali.

## 3.1, reentrada

- A projeção da Independência tinha `ValueKey(years)`: trocar o prazo recriava o gráfico. A chave saiu.
- O histórico do Focus tinha o ano na identidade. Agora só o indicador, que é outro gráfico e pode recriar.

## 3.3, forma da entrada

- `CntWaterfall`: as barras e as ligações crescem do zero, em sequência, em pé e em lista.
- `CntDriftChart`: as barras crescem da meta para os lados, uma linha depois da outra.
- `CntTreemap`: revela da esquerda para a direita (P-20). O recorte anda por fora do desenho, que é pintado uma vez. A leitura, os controles e a legenda já estão no lugar. Alternar entre Listas e Mapa monta o mapa de novo, e ele entra de novo.
- Na cascata e no desvio, o atraso, o teto e a curva são os do gráfico de barras, numa função só (`chartMarkGrowth`). Nenhum valor novo.
- Na cascata e no desvio, nomes e valores estão no lugar desde o primeiro quadro. No mapa, os textos aparecem com os retângulos.
- Na cascata, os textos são gravados uma vez e repetidos durante a entrada, em vez de medidos a cada quadro.

As regras escritas nas três histórias ganharam uma linha. As imagens `cnt_waterfall`, `cnt_drift_chart` e `cnt_treemap`, no escuro e no claro, mudam por isso e precisam ser regravadas no CI Linux.

## 3.5, volta à tela

`CntChartFrame` refazia a entrada ao sair de uma lista preguiçosa e voltar. Agora guarda o estado, como `CntEntrance`. O ponto escolhido também fica. Em troca, o gráfico já visto continua na memória enquanto a lista existir.

**Rosca (P-22).** O teste confirmou o defeito: `CntAllocationDonutChart` refazia a entrada ao voltar. Agora usa `CntEntrance`. A forma e a duração não mudaram.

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

### Segunda passada: mapa de posições e camada por seção

"Antes" é `c3b9055f`, já com as ondas 2 e 4. "Depois" tem o mapa com entrada, a rosca protegida e a camada por seção. Mesmo método, com um perfil novo do Chrome em cada execução. CPU de 62% a 100%, de 13 a 17 `flutter_tester` nas amostras.

| Medida, p95 | Antes | Depois | Mediana |
|---|---|---|---|
| Abrir o mapa, com o quadro que o monta | 32,2 · 32,1 · 33,5 · 30,0 · 36,7 · 30,2 | 8,6 · 4,3 · 7,8 · 5,4 · 6,0 · 7,3 | não se compara: antes são dois ou três quadros, depois são cerca de 28 |
| Abrir o mapa, o maior quadro | 32 · 32 · 34 · 30 · 37 · 30 | 35 · 31 · 32 · 33 · 31 · 34 | 32 para 32 |
| Abrir o mapa, depois da montagem | 8,4 · 2,9 · 2,9 · 3,1 · 2,6 · 2,9 (um quadro só) | 4,2 · 3,8 · 3,4 · 4,2 · 3,3 · 2,9 (27 quadros) | 2,9 para 3,6 |
| Visão geral, rolagem, 6 rodadas | 8,1 · 6,8 · 7,1 · 7,1 · 7,3 · 7,3 | 9,2 · 8,8 · 5,9 · 6,1 · 8,3 · 7,0 | 7,2 para 7,6 |
| Visão geral, rolagem, mais 12 rodadas | 6,0 · 6,1 · 6,1 · 7,8 · 6,7 · 7,4 · 8,2 · 7,9 · 7,3 · 7,9 · 7,3 · 7,4 | 6,8 · 6,8 · 6,4 · 6,1 · 6,9 · 9,0 · 6,7 · 7,6 · 7,4 · 7,1 · 7,6 · 7,2 | 7,3 para 7,0 |
| Pendências (altura 400), rolagem | 3,5 · 2,8 · 2,8 · 3,1 · 3,2 · 3,0 | 2,8 · 3,2 · 2,8 · 2,6 · 3,8 · 3,1 | 3,0 para 3,0 |

Nos quadros depois da montagem da Visão geral, uma série de seis deu 32,5 para 39,1 ms, acima do limite. Outra, também de seis, deu 29,2 para 30,1. O mapa não está montado nesse momento. Repetida com 12 rodadas, foi de 27,4 para 26,8: a piora não se confirmou.

**Correção da primeira passada.** Os números do mapa medidos para a Q-3.1 foram retirados daqui. O perfil do Chrome era reaproveitado, e o aviso de primeira visita, quando aparecia, descia a página uns 110 px. Parte dos cliques caiu numa linha da lista e abriu o Raio-X. As tabelas acima, da primeira passada, também misturam execuções com e sem esse aviso, nas duas versões.

## 3.7, camada por seção com coluna lateral

Só a Visão geral e Pendências usam `aside`. A Visão geral já tem um `RepaintBoundary` por bloco. A falta é real: num teste temporário, rolar uma página com `aside` pintou de novo todas as seções. O ganho medido, porém, é pequeno:

| Tela | Sem a camada, p95 | Com a camada, p95 | Mediana |
|---|---|---|---|
| Pendências (altura 400, para ter o que rolar) | 2,9 · 2,5 · 3,3 · 2,5 · 2,4 · 2,9 | 2,2 · 2,3 · 2,4 · 2,3 · 2,7 · 2,0 | 2,7 para 2,3 |
| Visão geral | 7,4 · 8,3 · 7,7 · 8,1 · 7,4 · 6,9 | 7,5 · 7,2 · 7,3 · 7,6 · 6,6 · 6,0 | 7,6 para 7,3 |

Vai no mesmo sentido em cinco de seis rodadas nas duas telas, mas é menor que a diferença entre rodadas da mesma versão. O ganho não se confirmou, e a primeira passada não mudou `CntPageScaffold`.

O responsável escolheu aplicar mesmo assim (P-23). Cada seção de `lead`, `body`, `aside` e `after` tem a própria camada. A seção que já é um `RepaintBoundary` não ganha outra. O teste confere que rolar não repinta nenhuma seção e que uma seção repintada não leva as outras. A chave da camada segue o tipo e a chave da seção, para ela não perder o estado quando outra entra ou sai. Na segunda passada, a rolagem também não mostrou ganho nem piora fora do ruído.

## Escolhas sem decisão escrita

- O desvio escrito e os nomes não acompanham a barra: já aparecem no lugar final.
- A entrada do desvio fica por fora da tabela de dados: abrir a tabela e voltar não a refaz.
- Pendências foi medida com 400 px de altura. Com 900 ela não rola.

## Não conferido

O movimento não foi visto em vídeo nem a olho. O mapa foi visto em duas capturas no meio da entrada, no Chrome. Os outros, só por testes e por capturas paradas. Celular, tablet, Android, iOS e outros navegadores não foram medidos.
