# Medidas e capturas

## Fonte de display (tarefas 0.1 e 0.3)

| Item | Resultado em 27/12/2026 |
|---|---|
| Arquivo embarcado | `assets/fonts/BricolageGrotesque-Variable.ttf`, inteiro, 408.496 bytes |
| Alvo depois do recorte | 120 KB. Não atingido: falta a ferramenta de recorte |
| `tnum`, eixos `wght`, `wdth` e `opsz`, acentos, U+2212 e U+2009 | Passam no motor de teste do Flutter 3.50.3 (`test/core/theme/bricolage_font_test.dart`) |
| Android real | Não conferido |
| iOS real | Não conferido |

## Capturas da direção (tarefa 0.7)

Geradas por teste, no Windows, com as fontes do pacote e dados fictícios. A largura está no nome do arquivo. As de 390 px têm altura de 1500 para mostrar a tela até a barra de classes.

| Versão | 1440 px | 390 px |
|---|---|---|
| Escuro | [ver](direcao-1440-escuro.png) | [ver](direcao-390-escuro.png) |
| Claro, chrome claro (adotado) | [ver](direcao-1440-claro.png) | [ver](direcao-390-claro.png) |
| Claro, chrome grafite | [ver](direcao-1440-claro-chrome-grafite.png) | [ver](direcao-390-claro-chrome-grafite.png) |
| Escuro, cores de classe atuais | [ver](direcao-1440-escuro-classes-atuais.png) | [ver](direcao-390-escuro-classes-atuais.png) |
| Claro, cores de classe atuais | [ver](direcao-1440-claro-classes-atuais.png) | [ver](direcao-390-claro-classes-atuais.png) |

Para repetir: `flutter test --update-goldens test/widgetbook/direcao_cume_capture.dart`.

## Fonte recortada (27/12/2026)

| Arquivo | Bytes |
|---|---|
| Original (`google/fonts`) | 408.496 |
| Recortado, três eixos reduzidos (embarcado) | 238.928 |
| Recortado, sem o eixo `wdth` (não adotado) | 162.072 |

Comando: `fonttools subset` com as faixas de latim e latim estendido e os recursos `kern,liga,tnum,lnum,pnum,ccmp,locl,mark,mkmk,calt,case`, seguido de `fonttools varLib.instancer wdth=96:100 wght=400:800`.

## Pacote Web (tarefa 1.17)

`flutter build web --release`, Flutter 3.50.3, no Windows, em 27/12/2026. A soma exclui a pasta `canvaskit` (38.037.100 bytes, igual nas duas). O gzip é a soma dos arquivos comprimidos um a um, no nível 9.

| Item | Antes (`817e738`) | Depois (PR 1C) | Diferença |
|---|---|---|---|
| Total, em bytes | 10.665.957 | 10.917.931 | +251.974 |
| Total com gzip | 3.071.923 | 3.214.335 | +142.412 |
| `main.dart.js` | 7.498.026 | 7.506.034 | +8.008 |
| `main.dart.js` com gzip | 2.236.100 | 2.239.646 | +3.546 |
| Bricolage Grotesque | — | 238.928 | +238.928 |
| Bricolage Grotesque com gzip | — | 136.723 | +136.723 |

## Rolagem em dois eixos (tarefa 10.1)

Pacote `two_dimensional_scrollables` 0.5.9, avaliado numa cópia à parte. O `pubspec.yaml` do app não mudou.

**Decisão: recusado.** Não mantém 60 quadros por segundo na rolagem vertical rápida. A bancada fica sem coluna presa e rola só na vertical.

Licença: BSD de três cláusulas, dos autores do Flutter. Só depende do Flutter.

Peso no pacote Web, `flutter build web --release`, sem a pasta `canvaskit`. A diferença inclui a própria tela da bancada de medida.

| Item | Sem | Com | Diferença |
|---|---|---|---|
| Total, em bytes | 10.960.456 | 11.017.008 | +56.552 |
| Total com gzip | 3.259.030 | 3.275.491 | +16.461 |
| `main.dart.js` | 7.538.293 | 7.594.846 | +56.553 |
| `main.dart.js` com gzip | 2.278.222 | 2.294.683 | +16.461 |

Quadros por segundo em 28/12/2026, em modo profile: Flutter 3.50.3, Chrome 159 sem janela, 1440 por 900, Windows, Core i9-10900K. São 250 linhas de 32 px e 14 colunas de 140 px, com `CntDelta` nas células, uma linha e uma coluna presas. A comparação é um `ListView.builder` com dez colunas fixas. Outros processos usavam a máquina durante a medida.

| Rolagem | Tabela, 3 execuções | Construção p95 | Lista, 1 execução | Construção p95 |
|---|---|---|---|---|
| Vertical, 4 s, perto de 2.000 px/s | 52,0 · 60,0 · 60,0 | 20,6 · 10,5 · 11,5 ms | 60 | 4,2 ms |
| Vertical rápida, 1 s, perto de 8.000 px/s | 17,4 · 33,9 · 36,4 | 137 · 60,9 · 58,3 ms | 60 | 11,2 ms |
| Horizontal | 60 · 60 · 60 | — | — | — |
| Vertical, processador 4 vezes mais lento | 1,0 a 1,9 | — | 9,1 | — |
| Vertical rápida, processador 4 vezes mais lento | 1,7 a 2,3 | — | 3,4 | — |
| Horizontal, processador 4 vezes mais lento | 16 a 20 | — | — | — |

Com o processador limitado nem a lista chega a 60. Celular e tablet reais não foram medidos: a bancada só existe a partir de 1200 px.

## Bancada com 250 posições (tarefa 10.23)

28/12/2026, `flutter build web --release`, Flutter 3.50.3, Chrome 159 sem janela, janela de 1440 por 900, Windows, Core i9-10900K. A tela é Meus ativos com a bancada ligada, sem a moldura do app, na lente Preço: sete colunas, 250 linhas de 32 px, nove visíveis, dados fictícios e logotipos em letras. Três execuções. O tempo vai do começo do quadro ao fim da pintura no Dart, sem o trabalho da GPU.

| Situação | Quadros por segundo | Tempo p95 |
|---|---|---|
| Rolagem, 4 s, perto de 2.000 px/s | 59,5 · 59,7 · 59,8 | 4,9 · 4,2 · 4,4 ms |
| Rolagem rápida, 1 s, perto de 8.000 px/s | 59,0 · 59,0 · 59,0 | 10,8 · 10,7 · 10,8 ms |
| Ponteiro sobre a tabela, 2 s | 59,5 · 59,5 · 59,5 | 3,7 · 3,9 · 3,7 ms |
| Linha ativa trocada a cada quadro, 2 s | 60,0 · 60,0 · 60,0 | 2,1 · 1,9 · 1,9 ms |
| Ordenar a cada seis quadros, 1 s | 49,0 · 51,0 · 51,0 | 40,4 · 37,4 · 36,7 ms |
| Trocar de lente a cada seis quadros, 1 s | 53,0 · 53,0 · 51,0 | 28,6 · 28,7 · 28,5 ms |

- **A rolagem mantém 60.** Ordenar ou trocar de lente custa de dois a três quadros, uma vez por ação.
- **Antes do ajuste** a rolagem rápida dava 44,3 · 49,2 · 49,2, com p95 de 20 a 22 ms. Mudaram duas coisas: só a linha sob o ponteiro monta o botão com dica, e a frase do leitor de tela só é montada quando há um. Com leitor de tela ligado, espere números perto dos de antes: não foi medido.
- **Processador 4 vezes mais lento, uma execução:** 4,7 na rolagem e 3,6 na rápida. Não serve em máquina muito lenta. Na 10.1 a lista simples também ficou longe de 60.
- **`RepaintBoundary`:** ficou o que o `ListView` já põe em cada linha. Sem ele não foi medido.
- **Não medido:** a lista comum com 250 posições, porque a medida falhou na tela agrupada; logotipos reais; Safari e Firefox; e `--profile`.

O roteiro foi temporário e não está no repositório.

## Pacote Web (tarefa 9.6)

28/12/2026, `flutter build web --release`, Flutter 3.50.3, Windows. Antes é `817e738`, a base da mudança. Depois é `c7cc3ad`, o fim da etapa 9A. A soma exclui a pasta `canvaskit` (38.037.100 bytes, igual nas duas). O gzip é a soma dos arquivos comprimidos um a um, no nível 9. Uma compilação de cada.

| Item | Antes | Depois | Diferença |
|---|---|---|---|
| Total, em bytes | 10.665.957 | 11.188.654 | +522.697 |
| Total com gzip | 3.071.923 | 3.333.454 | **+261.531** |
| `main.dart.js` | 7.498.026 | 7.759.864 | +261.838 |
| `main.dart.js` com gzip | 2.236.100 | 2.350.790 | +114.690 |
| Bricolage Grotesque com gzip | — | 136.723 | +136.723 |

**O alvo não foi atingido.** [padroes.md](../padroes.md) 11 pede até +150 KB com gzip, e o aumento foi de 255 KB. A fonte responde por 134 KB e o código, por 112 KB. Tirar o eixo de largura da fonte economizaria menos de 77 KB, o que não basta sozinho. A correção do eixo das velas, posterior à medida, acrescenta algumas centenas de bytes.

## Quadros na Web (tarefa 9.6)

28/12/2026, compilação `--release` de `tool/ux_sim` com dados fictícios, Chrome 159 sem janela, 1440 por 900, tema escuro, leitor de tela desligado, tela de 60 Hz. Windows, Core i9-10900K, RTX 4080 SUPER por ANGLE D3D11. Três execuções de cada, alternando antes (`817e738`) e depois (`c7cc3ad` mais a correção do eixo). Outros programas estavam abertos na máquina.

O roteiro anotou cada quadro que o Flutter desenhou e, ao lado, cada batida da tela. "Trabalho" é o tempo do quadro no processador, sem a GPU. Uma batida perdida é um intervalo da tela acima de 25 ms.

**Rolagem**, 2.500 px para baixo e de volta, a 2.000 px/s. O quinto item é o Raio-X, que antes tinha outra composição.

| Tela | Intervalo mediano, antes | Depois | Trabalho p95, antes | Depois | Batidas perdidas depois |
|---|---|---|---|---|---|
| Visão geral | 16,7 ms | 16,7 ms | 4,2 · 4,2 · 4,2 ms | 7,3 · 7,3 · 7,4 ms | 0 · 0 · 0 |
| Meus ativos, lista | 16,7 ms | 16,7 ms | 3,2 · 3,0 · 3,0 ms | 3,6 · 3,7 · 3,6 ms | 0 · 0 · 0 |
| Raio-X, lente Negócio | 16,7 ms | 16,7 ms | 2,2 · 2,3 · 2,4 ms | 6,6 · 6,3 · 6,0 ms | 0 · 0 · 1 |
| Raio-X, lente Preço | — | 16,7 ms | — | 4,8 · 4,8 · 4,9 ms | 0 · 0 · 0 |
| Mercado | 16,7 ms | 16,7 ms | 5,6 · 5,8 · 5,3 ms | 5,1 · 5,0 · 5,1 ms | 0 · 0 · 0 |
| Proventos | 16,7 ms | 16,7 ms | 3,7 · 3,8 · 4,1 ms | 7,3 · 7,9 · 7,3 ms | 1 · 1 · 1 |

- **A rolagem continua em 60 por segundo nas cinco telas.** O trabalho por quadro cresceu na Visão geral, no Raio-X e em Proventos, que têm mais blocos, e segue abaixo de metade dos 16,7 ms.
- **Proventos tem um quadro lento por passada**, de 40 a 46 ms, quando um bloco entra na tela pela primeira vez. Antes o maior era 4,6 ms.
- **Abrir o Raio-X** custa mais. O maior quadro foi de 61 a 65 ms antes, de 109 a 117 ms na lente Negócio e de 150 ms na lente Preço. São de três a cinco batidas perdidas na abertura, contra uma ou duas.

**Ponteiro sobre o gráfico**, 3 s, um evento por batida da tela. "Devagar" cruza o gráfico em 1,5 s e "depressa", em 0,3 s.

| Gráfico | Versão | Devagar: quadros | Intervalo médio | Depressa: quadros | Intervalo médio |
|---|---|---|---|---|---|
| Visão geral, 23 meses | Antes | 41 · 41 · 43 | 72,9 · 73,4 · 69,5 ms | 180 · 167 · 174 | 16,7 · 17,9 · 17,3 ms |
| Visão geral, 23 meses | Depois | 44 · 41 · 43 | 68,6 · 72,1 · 68,6 ms | 161 · 161 · 83 | 18,5 · 18,5 · 36,3 ms |
| Proventos, 12 meses | Antes | 22 · 22 · 22 | 130,2 · 133,4 · 133,6 ms | 110 · 110 · 62 | 27,2 · 27,2 · 48,5 ms |
| Proventos, 12 meses | Depois | 22 · 22 · 22 | 134,2 · 133,4 · 131,2 ms | 110 · 110 · 60 | 27,2 · 27,2 · 50,2 ms |

**Os 22 ms do PR 5A.** Um intervalo médio acima de 16,7 ms se reproduz, nas duas versões, e não é lentidão. O gráfico só desenha quando o ponteiro chega a outro mês. Sem mudança de mês não há quadro, e o intervalo fica maior: em duas travessias de 1,5 s sobre 23 meses há perto de 44 mudanças, e saíram de 41 a 44 quadros. Nas duas primeiras execuções da travessia rápida a tela não perdeu mais de uma batida, e o trabalho p95 ficou entre 4,1 e 7,3 ms. Isso explica o que foi medido aqui. O roteiro do PR 5A não está no repositório, então a mesma causa lá é provável, mas não foi confirmada.

**Medida perturbada.** Em parte das execuções, sobretudo na terceira do ponteiro, a tela inteira caiu para perto de 30 batidas por segundo nas duas versões, até com 6% de uso do processador. É interferência de fora do app. Os números ficaram na tabela. Uma primeira tentativa de rolagem, com a mesma queda e outro modo de gerar o gesto, foi descartada.

**Não medido:** Android, iOS, Safari, Firefox, tela acima de 60 Hz, máquina lenta e leitor de tela ligado. A parte de Android da 9.6 continua aberta. O roteiro foi temporário e não está no repositório.
