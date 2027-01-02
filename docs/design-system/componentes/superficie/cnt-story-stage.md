# CntStoryStage

O palco da retrospectiva: um número grande por vez, com a frase dele. Quem avança é a pessoa.

![CntStoryStage no tema claro: um número com pontos, um valor em dinheiro com barras, só o número e a versão do celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-story-stage-claro.png#only-light)
![CntStoryStage no tema escuro: um número com pontos, um valor em dinheiro com barras, só o número e a versão do celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-story-stage-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntstorystage%2Festados)

## Anatomia

1. **Barras de progresso**, uma por tela.
2. **Rótulo** do número.
3. **Número**, no maior tamanho do app.
4. **Frase** que explica o número.
5. **Desenho** (`graphic`), opcional, como `CntMonthDots` ou `CntMiniBars`.
6. **Anterior**, **Próximo** e a posição: "2 de 3".
7. **Ano** (`watermark`), muito suave, atrás do conteúdo, sobre uma malha de pontos.

Cada tela é um `CntStorySlide`.

## Variantes

| Variante | Quando escolher |
|---|---|
| `CntStorySlide` | O número é contagem, data ou percentual |
| `CntStorySlide.money` | O número é dinheiro. Some com os valores ocultos |
| Com `graphic` | A forma do ano ajuda a entender o número |

**Largura da tela.** Abaixo de 768 px, a margem diminui e o ano ocupa menos altura.

## Estados

| Estado | O que muda |
|---|---|
| Troca de tela | O conteúdo novo sobe e aparece |
| Última tela | "Próximo" volta à primeira. "Anterior", na primeira, vai à última |
| Número longo | Encolhe até caber na largura |
| Valores ocultos | O dinheiro é coberto. `spoken` precisa vir sem reais |

A altura é sempre a da maior tela, para o que vem abaixo não se mover.

## Quando usar e quando não usar

Use para:

- a retrospectiva do ano, na Travessia.

Não use para:

- indicadores que se comparam: mostre todos de uma vez;
- um número que abre a página: use [CntAmount](../dados/cnt-amount.md);
- conteúdo que precisa avançar sozinho: este palco não avança.

## Conteúdo

- Um número e uma frase por tela.
- A frase conta o que aconteceu. Não elogia resultado nem incentiva a operar mais.

## Acessibilidade

- **Teclado:** Tab chega a "Anterior" e "Próximo". Enter e Espaço acionam.
- **Leitor de tela:** cada tela é lida como a frase inteira de `spoken`, e a troca é anunciada. O desenho descreve a si mesmo. As barras e o ano não são lidos.
- **Alvo de toque:** os botões têm 48 px.
- **Texto ampliado:** o rótulo cresce normalmente. O número e a frase têm um limite próprio de ampliação.
- **Movimento reduzido:** a troca é imediata.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `posterXl`, `lead` e `label`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textPrimary`, `borderStrong`, `borderFaint`, e `elevated` em alto contraste. São as do palco.
- [Espaço](../../fundamentos/_gerado/space.md): `x1`, `x1_5`, `x2`, `x3`, `x5`, `x6`, `x8` e `x10`. [Raio](../../fundamentos/_gerado/radius.md): `pill`.
- [Medidas](../../fundamentos/_gerado/size.md): `readingMax`, `dialogWide` e `controlLg`. [Movimento](../../fundamentos/_gerado/motion.md): `slow`.

## Código

- Componente: [cnt_story_stage.dart](../../../../lib/core/widgets/cnt_story_stage.dart)
- História: [journey_stories.dart](../../../../lib/widgetbook/stories/journey_stories.dart)

```dart
CntStoryStage(
  slides: slides,
  index: index,
  onChanged: (next) => setState(() => index = next),
  watermark: '2026',
)
```

## Relacionados

- [CntStage](cnt-stage.md): a superfície por baixo.
- [CntArrangedJourney](cnt-arranged-journey.md): a aba da retrospectiva no modo Organizar.

Conferido em 2027-01-02.
