# Movimento

Para quem anima uma transição. Ao fim, você sabe que duração e que curva usar e como respeitar quem prefere menos movimento.

Os valores estão na [tabela de movimento](_gerado/motion.md). [Ver no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=fundamentos%2Fmovimento%2Fexemplo), com um botão para repetir cada um.

## Para que serve

O movimento mostra de onde algo veio e o que mudou. Não enfeita e não faz ninguém esperar: a resposta ao toque é imediata, e a animação vem depois.

## Duração

Quanto maior a área que se move, mais tempo ela leva.

| Papel | Onde usar |
|---|---|
| `instant` | Cursor em cima e troca de cor |
| `fast` | Pressão, chip, interruptor e a saída de menu e diálogo |
| `base` | Entrada de menu, balão e diálogo, marca da aba, sanfona e algarismo que rola |
| `slow` | Painel lateral, folha inferior e largura da barra lateral |
| `deliberate` | Entrada de um gráfico |
| `ripple` | A onda do ponto de chegada, uma vez |
| `story` | A ilustração da marca, do começo ao fim |
| `skeleton` | Um ciclo do esqueleto de carga |

O que sai é mais rápido que o que entra: o painel abre em `slow` e fecha em `base`.

## Curva

| Curva | Onde usar |
|---|---|
| `standard` | Algo que já está na tela e muda de lugar ou de tamanho |
| `enter` | Algo que aparece |
| `exit` | Algo que some |
| `expressive` | Momento de destaque e número que rola |

## Esperas e ciclos

Não são transição e valem também com o movimento reduzido.

| Papel | O que espera |
|---|---|
| `debounce` | A pessoa parar de digitar, antes de buscar |
| `tooltipWait` | O cursor parado, antes do balão |
| `hold` | O toque longo que entra no modo Organizar |
| `skeletonDelay` | A carga demorar, antes de mostrar o esqueleto |
| `skeletonHold` | O tempo mínimo do esqueleto na tela, para não piscar |

`digitStep`, `topProgress`, `brandMark` e `spinner` são o ritmo de um componente cada. Não use em outro lugar.

## Movimento reduzido

A pessoa pode pedir no sistema ou em Minha conta. Os dois pedidos têm o mesmo efeito: a mudança acontece na hora.

- Leia a duração por `CntMotion.of(context)`, que devolve zero nesse caso.
- `CntMotion.regular` ignora a preferência. Use só onde não há contexto, e trate a preferência à mão.
- Animação em repetição para. A marca e o arco de espera ficam desenhados e imóveis.

## Regras

- Um gráfico entra uma vez. Não repita a entrada quando o dado, o filtro ou o tema mudam.
- Duração escrita à mão reprova em [literals_check.cjs](../../../tool/design/literals_check.cjs).
- Nada de confete, tremor ou pulo para comemorar dinheiro.

## Código

`CntMotion` está em [cnt_tokens.dart](../../../lib/core/theme/cnt_tokens.dart).

```dart
AnimatedContainer(
  duration: CntMotion.of(context).instant,
  curve: CntMotion.standard,
  color: hovered ? c.hover : null,
)
```

Conferido em 2027-01-02.
