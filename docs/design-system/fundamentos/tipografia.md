# Tipografia

Para quem escolhe o estilo de um texto ou de um número. Ao fim, você sabe qual papel usar e por que não mexer no corpo à mão.

Os valores estão na [tabela de tipografia](_gerado/typography.md), e as famílias, em [identidade](_gerado/identity.md). [Ver no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=fundamentos%2Ftipografia%2Fexemplo).

## Duas vozes

- **Bricolage Grotesque**, a fonte de display: títulos e o valor principal da tela, a partir de 16 px.
- **IBM Plex Sans**: todo o resto, inclusive tabela, botão, campo, eixo e os demais números.

A **IBM Plex Mono** aparece só no atalho de teclado e no eixo interno do gráfico do TradingView.

As fontes vão dentro do app. Nada é baixado em execução.

## Títulos

| Papel | Quando usar |
|---|---|
| `pageTitle` | Título da página e do painel |
| `sectionTitle` | Título de seção e de card. Também o nome do produto ao lado do símbolo |
| `display` | Título da entrada e de uma tela vazia |
| `heading` | Título de item numa narrativa, como um marco |
| `lead` | Frase de abertura |

## Números

| Papel | Quando usar |
|---|---|
| `hero` | O valor principal da tela. No máximo um por tela |
| `kpi` | Indicador em destaque num bloco |
| `kpiSm` | Indicador ao lado de outros |
| `bodyStrong` | Valor em lista e tabela |
| `figure` | Número de um card pequeno, nas páginas de cartaz |

Para dinheiro, use `CntAmount`. Ele já traz o estilo, a máscara dos valores ocultos e os centavos menores.

## Cartazes

`poster`, `posterSm` e `posterXl` são para páginas narrativas, como a Travessia e a entrada. Tela de consulta não usa.

| Papel | Quando usar |
|---|---|
| `posterXl` | Um número por vez, sozinho num palco |
| `poster` | Título de página narrativa e ano |
| `posterSm` | O valor principal de um bloco |

## Texto

| Papel | Quando usar |
|---|---|
| `body` | Texto corrido, item de lista e de menu |
| `bodyStrong` | Nome do item e rótulo do botão |
| `label` | Rótulo e apoio. Já vem em `textSecondary` |
| `labelStrong` | Rótulo que precisa pesar, como o do campo e o do botão pequeno |
| `caption` | Data, unidade e legenda. Já vem em `textTertiary` |
| `overline` | Rótulo de grupo, com letras mais espaçadas |
| `command` | Só o campo da barra de comandos |
| `axis` | Só o eixo de gráfico |
| `kbd` | Só o atalho de teclado |

Sobre `elevated`, `caption`, `overline` e `axis` trocam a cor para `textSecondary`. O motivo está em [Cor](cor.md#texto).

## O que muda sozinho

- **Largura.** Abaixo de 768 px vale o corpo de celular: títulos e números diminuem, e o texto de leitura cresce.
- **Densidade compacta.** `body`, `bodyStrong` e `label` perdem 1 px.
- **Tamanho de texto do sistema.** O texto acompanha o ajuste da pessoa. `hero`, `display` e os textos de cartaz param em 130%, com `displayScaler`, para não quebrar em três linhas.

## Regras

- **Algarismos tabulares em tudo.** Todos os estilos já vêm com eles: o número não dança quando a cotação muda.
- **Não escreva `fontSize`.** Se um estilo de display precisar de outro corpo, use `atSize`, que ajusta junto o desenho da letra e a entreletra.
- **Não mude o peso de um estilo de display com `fontWeight`.** O peso dele vem do eixo da fonte, e a troca não tem efeito. Escolha outro papel.
- **Não use display em tabela, eixo, botão, campo ou selo.**

## Código

- Estilos: `CntTextStyles`, em [cnt_theme.dart](../../../lib/core/theme/cnt_theme.dart). Leia por `context.cntText`, que os guarda em cache.
- Fontes: declaradas em [pubspec.yaml](../../../pubspec.yaml).

```dart
Text(
  'Comece pelo primeiro ativo',
  style: context.cntText.display,
  textScaler: CntTextStyles.displayScaler(context),
)
```

Conferido em 2027-01-02.
