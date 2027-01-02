# Marca

Para quem usa o símbolo ou o nome do Comprei no Topo, dentro ou fora do app. Ao fim, você sabe que versão usar, em que tamanho e onde ela não entra.

![O símbolo em cinco tamanhos, no tema claro](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-brand-mark-claro.png#only-light)
![O símbolo em cinco tamanhos, no tema escuro](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-brand-mark-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fmarca%2Fcntbrandmark%2Festados)

## O símbolo

O desenho conta a história do nome: o preço sobe, a compra é marcada no topo, o preço cai e depois passa do topo antigo.

1. **Linha:** sobe, cai e sobe de novo. Termina acima do topo antigo o mesmo tanto que o vale tem de fundo.
2. **Alfinete:** o círculo no primeiro vértice, onde a compra aconteceu.
3. **Topo antigo:** o tracejado na altura do alfinete, com um vão onde a linha o cruza.
4. **Vale:** a hachura entre o topo antigo e a queda.

O símbolo é desenhado numa grade de 64 por 64. A geometria está em `CntBrandMark` e nos arquivos da [pasta da marca](../marca/README.md).

### A mesma gramática nos gráficos

A linha, o alfinete, o topo tracejado e a hachura são também as marcas dos gráficos do app. `CntPinChart` conta a mesma história em tamanho grande, com uma linha mais irregular, e é a ilustração da marca.

As duas coisas não se trocam:

| | No logotipo | No gráfico e na ilustração |
|---|---|---|
| Alfinete | Círculo cheio, sem halo | `CntPin`: círculo com halo |
| Fim da linha | Ponta redonda | Ponto de chegada, `CntEndDot` |
| Topo | Sem rótulo | Com o rótulo "TOPO" |

## Os quatro pesos

O desenho é um só. Quando ele diminui, o traço engrossa, o alfinete cresce e as partes finas saem.

| Peso | Tamanho | Topo antigo | Vale | Amostra |
|---|---|---|---|---|
| Vitrine | 96 px ou mais | Sim | Sim | ![Vitrine, para fundo claro](../marca/simbolo-vitrine-claro.svg#only-light) ![Vitrine, para fundo escuro](../marca/simbolo-vitrine-escuro.svg#only-dark) |
| Padrão | De 28 a 95 px | Sim | Não | ![Padrão, para fundo claro](../marca/simbolo-padrao-claro.svg#only-light) ![Padrão, para fundo escuro](../marca/simbolo-padrao-escuro.svg#only-dark) |
| Pequeno | De 22 a 27 px | Não | Não | ![Pequeno, para fundo claro](../marca/simbolo-pequeno-claro.svg#only-light) ![Pequeno, para fundo escuro](../marca/simbolo-pequeno-escuro.svg#only-dark) |
| Micro | Abaixo de 22 px | Não | Não | ![Micro, para fundo claro](../marca/simbolo-micro-claro.svg#only-light) ![Micro, para fundo escuro](../marca/simbolo-micro-escuro.svg#only-dark) |

As amostras têm todas o mesmo tamanho, para comparar o traço. No app, `CntBrandMark` escolhe o peso pelo `size`. Fora dele, escolha o arquivo pelo tamanho em que a marca vai aparecer.

## Cor

**No app**, o símbolo não tem cor própria. Ele usa `primary` na linha, `pin` no alfinete e no vale e `textTertiary` no topo antigo. Ver [Cor](cor.md#marca-e-ação). Por isso ele acompanha o tema, o alto contraste e as cores da Travessia. Sobre um painel grafite, passe `colors: context.cnt.graphite`.

**Fora do app**, as cores são fixas:

| Versão | Fundo | Quando usar |
|---|---|---|
| Noite | `#0E0E12` | A principal, e a dos ícones publicados |
| Claro | Superfície clara | Documento e papel |
| Violeta | `#5D25B8` | Ícone alternativo e campanha |
| Uma cor, branca ou preta | Foto, vídeo ou impressão de uma tinta | Quando só há uma cor |

O rosa do alfinete muda fora do app. Nos arquivos, ele é `#FC7182` no escuro e `#E8455E` no claro. As cores de cada parte estão na [pasta da marca](../marca/README.md#3-cor).

O símbolo não tem gradiente.

## Assinaturas

O nome é "Comprei no Topo", sempre na fonte de display e em peso 650.

| Assinatura | Como é | Onde está |
|---|---|---|
| Horizontal | Símbolo à esquerda, nome em `sectionTitle` | Barra lateral, topo da entrada e cartão de compartilhar |
| Vertical | Símbolo em cima, nome em `pageTitle` | Abertura do app |
| Só o símbolo | Sem o nome | Barra lateral recolhida, bloqueio do Modo rua e ícones |

Nos materiais de fora do app:

- **Respiro:** a altura do vale, livre em toda a volta.
- **Tamanho mínimo:** 120 px de largura na horizontal. Abaixo disso, use só o símbolo.
- **Encaixe:** o topo antigo corre na altura da letra "x" do nome, e o vale pousa na linha de base. No app, símbolo e nome são só centralizados na linha.

## Movimento

O símbolo se desenha na ordem da história, em `brandMark`: sobe, marca a compra, cai, espera e passa do topo antigo. O alfinete é a única parte que passa do ponto antes de assentar.

- Na abertura e na barra lateral, ele se repete enquanto algo carrega e para quando termina.
- Com movimento reduzido, aparece pronto e imóvel.
- A página que carrega antes do app na Web usa a mesma linha do tempo.

## Ícones

| Noite | Violeta | Redondo |
|---|---|---|
| ![Ícone noite](../marca/icone-noite.svg) | ![Ícone violeta](../marca/icone-violeta.svg) | ![Ícone redondo](../marca/icone-redondo.svg) |

O ícone noite é o do app publicado. O violeta é alternativo e ainda não está em nenhuma plataforma. O redondo serve a avatar. Os arquivos de cada plataforma, com a escala do símbolo, estão na [pasta da marca](../marca/README.md#5-ícones).

## Onde não usar

- Dentro do app, não ponha quadrado, moldura, sombra nem gradiente atrás do símbolo.
- Sobre foto ou fundo colorido, use só as versões de uma cor.
- Não gire, não estique, não mude a ordem dos trechos e não tire o alfinete.
- Não use o símbolo para marcar uma compra. Para isso existe `CntPin`.
- Card, menu, título e navegação não levam alfinete.
- A ilustração não fica atrás de número nem de tabela.

## Código

- Símbolo: `CntBrandMark`, em [cnt_primitives.dart](../../../lib/core/widgets/cnt_primitives.dart).
- Ilustração: [cnt_pin_chart.dart](../../../lib/core/widgets/cnt_pin_chart.dart). Marcas de gráfico: [cnt_pin_marks.dart](../../../lib/core/widgets/cnt_pin_marks.dart).
- Abertura na Web: [index.html](../../../web/index.html).

```dart
Row(
  spacing: CntSpace.x3,
  children: [
    const CntBrandMark(size: 28),
    Text('Comprei no Topo', style: context.cntText.sectionTitle),
  ],
)
```

Conferido em 2027-01-02.
