# Desenho

A definição de uso está em [docs/design-system/marca/README.md](../../../docs/design-system/marca/README.md). Este arquivo registra as decisões de implementação.

## 1. O símbolo no Flutter

`CntBrandMark` mantém a assinatura (`size`, `animate`, `loop`) e ganha `colors`, opcional. Sem `colors`, lê `context.cnt`.

- O pintor desenha na grade de 64 e escala para o `size`. A caixa continua quadrada, do mesmo tamanho de antes: nenhuma tela muda de medida.
- O peso sai de `size`: vitrine a partir de 120, padrão a partir de 30, pequeno a partir de 22, micro abaixo. Os limites 30 e 22 vêm dos tamanhos do estudo: a barra lateral desenha o padrão numa caixa de 30 px, e o ícone de ajustes do iOS, de 29 px, usa o pequeno.
- Cores: `primary` na linha. `pin` no alfinete quando a superfície é escura (`isDarkPalette`) e `CntColors.brandPinOnLight` (`#E8455E`) quando é clara. `textPrimary` a 42% ou 38% no topo antigo. A hachura é a cor do alfinete a 62%.
- O painel da entrada é grafite nos dois temas: `AuthLoginGate` passa `colors: c`, que ali é `context.cnt.graphite`.
- O topo antigo e a hachura são `drawLine`. A linha é o único `drawPath`. Os testes contam essas chamadas.

## 2. Linha do tempo

36 quadros a 30 fps, curva `Cubic(.32, 0, .35, 1)` em cada trecho, como antes.

| Parte | Quadros |
|---|---|
| Linha até a compra | 0 a 8 |
| Alfinete: de 0 a 118% | 7 a 11 |
| Alfinete: assenta em 100% | 11 a 14 |
| Topo antigo aparece | 10 a 16 |
| Linha até o vale | 12 a 18 |
| Hachura do vale (só vitrine) | 18 a 26 |
| Linha até o fim | 20 a 31 |
| Esmaece, em repetição | 31 a 36 |

Os três trechos da linha medem 25,84, 19,83 e 39,66 na grade. No SVG de `web/index.html`, com `pathLength="1"`, as paradas ficam em 0,6972 e 0,4648 de `stroke-dashoffset`.

## 3. Rosa do alfinete

O estudo do logotipo usou `#FC7182`, o rosa da direção visual. No código o alfinete é `pin`, `#FF7686`. A marca usa o token: o estudo pede "a cor do gráfico no app", e o gráfico usa `pin`. Os arquivos estáticos (ícones, favicon, abertura da Web, vetores do Android) levam `#FF7686`.

## 4. Ícones

- **Android adaptativo.** Fundo `#0E0E12` liso. O primeiro plano escala a grade de 64 por 0,945, o que deixa o ponto mais distante do símbolo a 30,5 dp do centro, dentro da zona segura de 33 dp. O monocromático usa o peso pequeno, sem o topo antigo.
- **Abertura do Android.** O símbolo ocupa 144 dp dos 288 do vetor, dentro do círculo de 192 dp que o Android 12 garante.
- **iOS.** Quadrado cheio, sem canal alfa. O peso segue o tamanho em pontos, e não em pixels: 20 pt é micro em 1x, 2x e 3x.
- **Web.** `Icon-192` e `Icon-512` são o ícone noite com os cantos transparentes. Os mascaráveis são quadrado cheio com o símbolo a 76%, para caber no círculo de 80%.
- **Favicon.** O SVG não tem fundo e troca as cores com `prefers-color-scheme`. O PNG, para navegador sem SVG, é o ícone noite: sem fundo, a linha clara some numa aba clara.

Os PNG foram gerados dos SVG de `docs/design-system/marca/`, no Chrome, em tamanho exato.

## 5. Imagens de referência

A marca aparece em `marca/cnt_brand_mark` e em pranchas com a moldura e a entrada. Este ambiente não roda Flutter. As imagens novas saem do artefato `golden-diff` do job "Reference Images" do CI, como em `termos-de-mercado`.

## 6. Fora desta mudança

- Ícone alternativo violeta no iOS (`CFBundleAlternateIcons`).
- Marca na `LaunchImage` do iOS.
- Componente próprio para a assinatura com o encaixe tipográfico. As telas seguem com a linha de marca e nome que já têm.
- Cartão de compartilhar em vídeo, com o movimento da marca no fim.
