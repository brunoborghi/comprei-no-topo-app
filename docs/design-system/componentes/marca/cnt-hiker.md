# CntHiker

O caminhante da entrada, desenhado a traço, com o alfinete como cajado. Sozinho, é uma peça do catálogo: na entrada, quem o desenha é [CntTrekScene](cnt-trek-scene.md).

![CntHiker no tema claro: seis poses do caminhante em três alturas: parado e andando com o cajado, sem o cajado, sentado, cabisbaixo e feliz](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-hiker-claro.png#only-light)
![CntHiker no tema escuro: seis poses do caminhante em três alturas: parado e andando com o cajado, sem o cajado, sentado, cabisbaixo e feliz](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-hiker-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fmarca%2Fcnthiker%2Festados)

## Anatomia

1. **Corpo** a traço.
2. **Mochila** violeta.
3. **Cajado:** o alfinete, até o topo. Depois ele fica fincado lá.
4. **Sorriso**, só na chegada.

Fica sobre grafite nos dois temas.

## Variantes

| Altura | Onde |
|---|---|
| `CntHiker.tall`, 58 px | Entrada no computador. É o padrão |
| `CntHiker.small`, 44 px | Entrada no celular |

As outras medidas são partes da altura.

## Estados

A pose (`CntHikerPose`) junta cinco valores:

| Valor | O que muda |
|---|---|
| `phase` | O passo |
| `sit` | De pé a sentado |
| `droop` | Ombro e cabeça para a frente |
| `joy` | Braços para cima e sorriso |
| `staff` | Com o cajado na mão |

`CntHikerPose.at` dá a pose de um ponto da linha. Ela vem do lugar em que ele está, e nunca do relógio: com a rolagem parada, ele para.

## Quando usar e quando não usar

Use para:

- conferir uma pose no catálogo.

Não use para:

- qualquer tela dentro do app, inclusive a Travessia: ele só existe na entrada;
- um vazio ou uma conquista: use [CntPinArt](cnt-pin-art.md) ou [CntMoment](../retorno/cnt-moment.md);
- dar nome, roupa ou fala a ele.

## Acessibilidade

- **Teclado e leitor de tela:** fora da ordem do Tab e da leitura. Quem usa a cena descreve a ilustração.
- **Movimento reduzido:** na cena, ele aparece de pé, sem o passo.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `chromeText`, `chrome`, `primaryButtonBg` e `pin`, na versão grafite.

## Código

- Componente: [cnt_hiker.dart](../../../../lib/core/widgets/cnt_hiker.dart)
- História: [trek_stories.dart](../../../../lib/widgetbook/stories/trek_stories.dart)

```dart
const CntHiker(pose: CntHikerPose(sit: 1))
```

## Relacionados

- [CntTrekScene](cnt-trek-scene.md): a cena em que ele anda.

Conferido em 2027-01-02.
