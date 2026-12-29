# Logotipo Travessia

O logotipo conta a história do nome em quatro traços: a linha sobe, o alfinete marca a compra, o preço cai e a linha termina acima do topo antigo. Substitui a marca anterior, que era um quadrado com gradiente violeta. A decisão e os estudos estão em [proposal.md](../../../openspec/changes/logo-travessia/proposal.md) e [design.md](../../../openspec/changes/logo-travessia/design.md).

No app, quem desenha é `CntBrandMark`, em `lib/core/widgets/cnt_primitives.dart`. Os arquivos desta pasta são a fonte para o que fica fora do Flutter: ícones, favicon, documentos e redes.

## 1. Símbolo

Grade de 64 por 64.

| Parte | Desenho | Cor |
|---|---|---|
| Linha | `M8.17 51 L22.5 29.5 L33.5 46 L55.5 13`, pontas e junções redondas | `primary` |
| Alfinete | Círculo em `22.5, 29.5`, no vértice da compra | `pin` no escuro, `brandPinOnLight` no claro |
| Topo antigo | Tracejado horizontal em `y = 29.5`, com a abertura por onde a linha passa | `textPrimary` a 42% no escuro e a 38% no claro |
| Vale | Hachura a 45°, passo 2,15, no triângulo `23.5,31 · 33.5,46 · 43.5,31` | A cor do alfinete, a 62% no escuro e a 60% no claro |

Construção: os três trechos têm inclinação 3:2. A linha termina acima do topo antigo o mesmo tanto que o vale tem de fundo (16,5 na grade).

## 2. Quatro pesos ópticos

O desenho é um só. O traço engrossa quando o tamanho diminui, e as partes finas saem.

| Peso | Tamanho da caixa | Traço | Raio do alfinete | Topo antigo | Vale |
|---|---|---|---|---|---|
| Vitrine | 120 px ou mais | 3,0 | 4,7 | Cinco traços de 2,3, espessura 1,15 | Sim |
| Padrão | 30 a 119 px | 4,0 | 5,2 | Quatro traços de 3,2, espessura 1,6 | Não |
| Pequeno | 22 a 29 px | 4,5 | 5,6 | Não | Não |
| Micro | Abaixo de 22 px | 5,2 | 6,4 | Não | Não |

`CntBrandMark` escolhe o peso pelo `size`. Fora do Flutter, use o arquivo do peso certo: `simbolo-<peso>-escuro.svg` e `simbolo-<peso>-claro.svg`.

## 3. Cor

| Versão | Fundo | Linha | Alfinete | Topo antigo | Uso |
|---|---|---|---|---|---|
| Noite | `#0E0E12` | `#AF97FF` | `#FF7686` | `#F1F1F4` a 42% | Principal. É a cor do gráfico no app |
| Claro | Superfície clara | `#5D25B8` | `#E8455E` | `#1A1A21` a 38% | Tema claro, papel e documentos |
| Violeta | `#5D25B8` | `#FFFFFF` | `#FF8D9B` | `#FFFFFF` a 55% | Ícone alternativo e campanhas |
| Uma cor, branco | Foto, vídeo, fundo escuro | `#FFFFFF` | `#FFFFFF` | `#FFFFFF` a 50% | Quando só há uma tinta |
| Uma cor, preto | Fundo claro | `#1A1A21` | `#1A1A21` | `#1A1A21` a 45% | Carimbo, gravação |

No app a marca fica direto sobre a superfície, sem quadrado. Linha, alfinete do escuro e topo antigo vêm do tema. Só o rosa do claro é próprio (`CntColors.brandPinOnLight`): o `pin` do tema claro, `#B6143F`, é escuro demais para a marca. Sobre o painel grafite da entrada, que é escuro nos dois temas, passe `colors: context.cnt.graphite`.

O logotipo não tem gradiente. O gradiente `#8B5CF6` a `#5B21B6` deixou de existir no produto.

## 4. Assinaturas

O nome é "Comprei no Topo" na fonte de display, peso 650.

- **Horizontal.** Símbolo à esquerda. O topo antigo corre na altura-x do nome, o vale pousa na linha de base e o início da linha desce até a descendente do "p".
- **Vertical.** Símbolo em cima, nome embaixo, em uma ou duas linhas. Usada na abertura e em avatar.
- **Respiro.** A profundidade do vale em toda a volta.
- **Tamanho mínimo.** A horizontal tem 120 px de largura no mínimo. Abaixo disso entra só o símbolo, no peso pequeno.

No app, a assinatura horizontal é uma linha com `CntBrandMark` e o nome em `sectionTitle`: barra lateral, entrada e cartão de compartilhar. A vertical é a da abertura, com o nome em `pageTitle`.

## 5. Ícones

| Arquivo | O que é |
|---|---|
| `icone-noite.svg` | Ícone principal: símbolo no peso padrão sobre `#0E0E12`, canto de 22,4% |
| `icone-violeta.svg` | Ícone alternativo |
| `icone-redondo.svg` | Redondo, com o símbolo a 84%. Avatar e lançador circular |

Onde cada um já está aplicado:

| Plataforma | Arquivos | Regra |
|---|---|---|
| Android 8 em diante | `drawable/ic_launcher_foreground.xml`, `ic_launcher_background.xml`, `ic_launcher_monochrome.xml` | Fundo `#0E0E12`. Símbolo a 0,945 dp por unidade, dentro da zona segura de 66 dp. O monocromático usa o peso pequeno |
| Android, abertura | `drawable/ic_splash_brand.xml` | Símbolo padrão, sem fundo próprio, sobre `#0E0E12` |
| Android antigo | `mipmap-*/ic_launcher.png` | Ícone noite. Peso pequeno em 48 px, padrão nos demais |
| iOS | `AppIcon.appiconset/*.png` | Quadrado cheio `#0E0E12`, sem canal alfa. Micro em 20 pt, pequeno em 29 pt, padrão de 40 pt em diante |
| Web | `web/icons/Icon-192.png`, `Icon-512.png` | Ícone noite |
| Web, mascarável | `web/icons/Icon-maskable-*.png` | Quadrado cheio, símbolo a 76% |
| Aba do navegador | `web/favicon.svg`, igual a `assets/branding/favicon.svg` | Micro, sem fundo. Troca as cores com o esquema do navegador |
| Aba, navegador sem SVG | `web/favicon.png` | Ícone noite no peso micro, 32 px |

Os PNG são gerados dos SVG desta pasta. Ao mudar o desenho, gere todos de novo.

## 6. Movimento

A marca se desenha na ordem em que a história acontece. São 36 quadros a 30 fps (`CntMotion.brandMark`, 1,2 s), com a curva `Cubic(.32, 0, .35, 1)` em cada trecho. `CntBrandMark` e o SVG de `web/index.html` usam a mesma linha do tempo.

| Quadros | Tempo | O que acontece |
|---|---|---|
| 0 a 8 | 0,00 a 0,27 s | A linha sobe até a compra |
| 7 a 14 | 0,23 a 0,47 s | O alfinete cresce a 118% e assenta. É o único elemento que passa do ponto |
| 10 a 16 | 0,33 a 0,53 s | O topo antigo aparece |
| 8 a 12 | 0,27 a 0,40 s | Pausa no topo |
| 12 a 18 | 0,40 a 0,60 s | A queda até o vale |
| 18 a 20 | 0,60 a 0,67 s | Pausa no vale |
| 18 a 26 | 0,60 a 0,87 s | A hachura do vale entra, só no peso vitrine |
| 20 a 31 | 0,67 a 1,03 s | A linha cruza o topo antigo e passa dele |
| 31 a 36 | 1,03 a 1,20 s | Em repetição, o desenho esmaece para recomeçar |

A abertura toca uma vez. A moldura repete só enquanto espera uma resposta. Com movimento reduzido, o símbolo aparece pronto.

## 7. Onde não usar

- Sobre foto ou fundo colorido, só as versões de uma cor.
- Sem quadrado, moldura, sombra ou gradiente atrás do símbolo dentro do app.
- Sem girar, esticar, trocar a ordem dos trechos ou tirar o alfinete.
- O alfinete do logotipo não é um `CntPin`: não o use para marcar compra em gráfico.
