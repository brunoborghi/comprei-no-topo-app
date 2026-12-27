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
