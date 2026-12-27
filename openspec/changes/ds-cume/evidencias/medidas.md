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
