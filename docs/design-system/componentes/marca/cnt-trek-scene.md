# CntTrekScene

A cena da entrada: um caminhante percorre a linha do patrimônio sob um céu que muda com ela. Quem a move é a rolagem da página.

![CntTrekScene no tema claro: dez pontos da travessia, da Partida à Chegada, e duas paradas no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-trek-scene-claro.png#only-light)
![CntTrekScene no tema escuro: dez pontos da travessia, da Partida à Chegada, e duas paradas no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-trek-scene-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fmarca%2Fcnttrekscene%2Festados)

## Anatomia

1. **Céu**, estrelas, sol e três cadeias de montanhas.
2. **Linha andada**, com a área suave, e o que falta andar, pontilhado.
3. **Alfinete** fincado no topo, com "Você comprou aqui", e o nível do topo.
4. **Vale** hachurado, acampamento e proventos no caminho.
5. **Caminhante** e ponto de chegada.
6. **Véus** escuros, para o texto por cima continuar legível.

É igual nos dois temas. Não tem eixo, código nem número.

## Variantes

| Largura da janela | O que muda |
|---|---|
| 768 px ou mais | Caminhante de 58 px |
| Menos de 768 | Caminhante menor, e a linha mais baixa na tela |

## Estados

`progress` vai de 0 a 6, uma unidade por parada:

| Valor | Parada |
|---|---|
| 0 | Partida |
| 1 | Euforia |
| 2 | Topo |
| 3 | Arrependimento |
| 4 | Paciência |
| 5 | Novo topo |
| 6 | Chegada |

`pointer` desloca o fundo de leve com o mouse. Com os dois parados, nada é redesenhado.

## Quando usar e quando não usar

Use para:

- a entrada, na janela inteira.

Não use para:

- uma tela dentro do app: use [CntPinArt](cnt-pin-art.md) ou [CntStage](../superficie/cnt-stage.md);
- as boas-vindas: use [CntPinChart](cnt-pin-chart.md);
- uma animação que corre sozinha.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** a cena não se descreve. Quem usa dá uma descrição única, como faz `LandingScene`.
- **Movimento reduzido:** o mouse deixa de mover o fundo, e o caminhante não dá passos. A rolagem continua a mover a cena.
- **Contraste:** o texto da entrada é medido sobre a cena, nas sete paradas, por [landing_scene_test.dart](../../../../test/features/auth/presentation/widgets/landing/landing_scene_test.dart).

## Tokens

- [Aurora](../../fundamentos/_gerado/aurora.md): o céu, o sol e o clarão.
- [Cor por papel](../../fundamentos/_gerado/color.md): as da versão grafite: `chrome`, `chromeText`, `chromeElevated`, `primary`, `pin`, `positive`, `warning` e `topLevel`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `caption` e `overline`. [Opacidade](../../fundamentos/_gerado/opacity.md): `areaTop`, `hatch` e `dimmed`. [Larguras de tela](../../fundamentos/_gerado/breakpoint.md): `tablet`.

## Código

- Componente: [cnt_trek_scene.dart](../../../../lib/core/widgets/cnt_trek_scene.dart). A conta da rolagem e da câmera está em [cnt_trek.dart](../../../../lib/core/widgets/cnt_trek.dart).
- História: [trek_stories.dart](../../../../lib/widgetbook/stories/trek_stories.dart)

```dart
CntTrekScene(progress: progress, pointer: pointer)
```

## Relacionados

- [CntHiker](cnt-hiker.md): o caminhante e as poses dele.
- [CntPinChart](cnt-pin-chart.md): a mesma história, sem rolagem.

Conferido em 2027-01-02.
