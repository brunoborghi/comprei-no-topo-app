# Achados, Onda 16, frente E (quadros da Visão geral em 2560)

30/12/2026. Origem: a medida 16.5 em `onda-16-c.md`, com a Visão geral no dobro do trabalho por quadro.

## Causa

**O ponteiro do roteiro parou sobre o conteúdo.** O roteiro rola com o ponteiro em x = 2200. Em `3e9b7441`, a tela parava em 1536 e ali não havia nada. Desde a onda 2, a largura toda tem conteúdo. As linhas passam sob o ponteiro e cada uma acende e apaga o realce.

**O defeito é mais antigo que a onda 2.** Os blocos depois do primeiro dividiam uma só camada de pintura. Um realce numa linha pintava todos de novo, até os fora da tela. Com o ponteiro sobre o conteúdo, a versão antiga também fica lenta.

**Um segundo desperdício existe nas duas versões.** Indicadores, "Evolução do patrimônio", prioridades e mercado eram pintados de novo a cada quadro da rolagem.

### Prova

Só a posição do ponteiro muda. p95 do trabalho por quadro, em ms, três execuções:

| Ponteiro | `3e9b7441` | Antes da correção |
|---|---|---|
| Na margem direita, x = 2540 | 7,0 · 6,9 · 6,8 | 6,3 · 7,1 · 7,6 |
| Sobre o conteúdo, x = 1000 | 90,9 · 12,7 · 13,3 | 14,4 · 14,5 · 13,9 |

O 90,9 é da primeira execução da série, com metade dos quadros. Não apurei o motivo.

Objetos pintados por quadro, contados numa compilação `--debug`, no roteiro com x = 2200:

| Versão | Média | Quadro comum | Quadro com realce |
|---|---|---|---|
| `3e9b7441` | 931 | 850 | não ocorre |
| Antes da correção | 1.266 | 854 | cerca de 2.500 |
| Corrigida | 219 | 59 | 276 a 430 |

No perfil de CPU do Chrome, a pintura (`flushPaint`) passou de 220 para 579 ms no roteiro, uma execução de cada versão.

## Correção

Cada bloco da Visão geral ganhou um `RepaintBoundary`: em `overview_lens_blocks.dart` e em `portfolio_overview_page.dart`. Nada muda no desenho, na regra ou no cálculo.

O teste novo em `overview_lens_test.dart` conta os textos pintados em 2560. Rolar não pinta bloco nenhum, e o realce de uma linha pinta só o bloco dela. Falha sem a correção, em cada uma das duas partes.

Comparei duas capturas do app compilado, antes e depois. No topo da página, a maior diferença é de 1 nível de cor em 255. Depois da rolagem, muda um trecho de 7 por 2 px na linha do gráfico de rentabilidade. Nenhuma imagem de `test/golden` mostra a Visão geral.

## Antes e depois

Compilação `--release`, 2560 por 900, tema escuro, Chrome sem janela, versões intercaladas, um Chrome novo por execução, seis execuções de cada.

Ponteiro em x = 2200, como na 1.14:

| Versão | p95, em ms | Mediana do quadro, em ms | Maior quadro, em ms |
|---|---|---|---|
| `3e9b7441` | 6,4 · 6,3 · 6,8 · 6,2 · 6,2 · 6,2 | 5,2 a 5,4 | 7,6 · 9,2 · 9,1 · 9,5 · 10,9 · 10,1 |
| Antes da correção | 11,4 · 11,7 · 11,6 · 11,7 · 12,9 · 12,1 | 5,7 a 6,6 | 13,4 · 16,3 · 12,7 · 14,7 · 14,0 · 13,2 |
| Corrigida | 7,3 · 7,9 · 8,0 · 8,3 · 8,2 · 7,3 | 4,9 a 5,0 | 10,3 · 9,2 · 10,5 · 9,5 · 10,9 · 8,4 |

Ponteiro na margem, x = 2540:

| Versão | p95, em ms | Mediana do quadro, em ms |
|---|---|---|
| Antes da correção | 6,4 · 6,9 · 6,6 · 7,6 · 7,6 · 7,7 | 5,3 a 5,7 |
| Corrigida | 4,7 · 4,7 · 4,9 · 5,0 · 5,5 · 5,7 | 3,7 a 4,1 |

No roteiro da 1.14, a versão corrigida fica de 1 a 2 ms acima da antiga, porque a antiga não tinha nada sob o ponteiro.

A máquina não estava livre: outras sessões rodavam `flutter test`, com até 21 `flutter_tester` abertos e a CPU em 100% nas duas amostras. Por isso as versões foram intercaladas. Compare as linhas entre si, e não com outro dia.

## Fora desta frente, não corrigido

| Item | Prova | O que falta |
|---|---|---|
| `CntDataRow` (`lib/core/widgets/cnt_table.dart`) refaz o layout da página no realce | A seta entra e sai do `Stack` com o ponteiro. A pilha de `markNeedsPaint` mostra o layout subindo da linha até o `RenderViewport` | Manter a seta sempre montada e mudar só a opacidade |
| `CntPageScaffold` com coluna lateral pinta todas as seções a cada quadro da rolagem | Com `aside`, as seções vão num só `SliverToBoxAdapter`, sem camada por seção | Um `RepaintBoundary` por seção no próprio componente. Medir as outras telas antes |

## Não medido

Outras telas, larguras e navegadores, Android, iOS e o ganho de cada item da tabela acima.
