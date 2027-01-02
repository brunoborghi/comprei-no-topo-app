# CntSlider

Trilho com um polegar que se arrasta, para um ajuste aproximado. Não mostra o valor: isso é de quem usa.

![CntSlider no tema claro: contínuo, com passos, com marca de referência e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-slider-claro.png#only-light)
![CntSlider no tema escuro: contínuo, com passos, com marca de referência e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-slider-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntslider%2Festados)

## Anatomia

1. **Trilho**, com o trecho escolhido em violeta.
2. **Polegar**, redondo.
3. **Marca de referência** (`reference`), opcional: um traço na média ou na meta.

## Variantes

| Forma | Quando escolher |
|---|---|
| Contínuo | O valor exato não importa |
| Com passos (`divisions`) | Só alguns valores servem, como meses inteiros |

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima ou arraste | O polegar cresce de 16 para 18 px |
| Arraste | Halo violeta suave |
| Foco | Anel em volta do polegar |
| Desabilitado (`onChanged` nulo) | Esmaece |

## Quando usar e quando não usar

Use para:

- ajuste dentro de um componente que já mostra o valor ao lado.

Não use para:

- um campo de formulário ou de simulação: use [CntSliderField](cnt-slider-field.md), que traz rótulo e valor;
- número exato: use [CntNumberField](cnt-number-field.md);
- escolha entre poucos valores: use [CntChoiceChips](cnt-choice-chips.md).

Faça a conta em `onChangeEnd`, e não em `onChanged`. Assim a tela não recalcula a cada pixel.

## Acessibilidade

- **Teclado:** as setas movem um passo. Page Up e Page Down movem dez. Sem `divisions`, as duas teclas percorrem metade do intervalo.
- **Leitor de tela:** lê o valor com o texto de `semanticFormatterCallback`. Passe-o sempre que o número tiver unidade. O nome vem de quem usa.
- **Contraste:** em alto contraste, o trecho livre vira só contorno.
- **Vibração:** leve a cada mudança. Só no aparelho.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `primarySoft`, `borderControl`, `elevated`, `card`, `textSecondary`, `focus`.
- [Medidas](../../fundamentos/_gerado/size.md): `iconSm`, `iconMd`.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `disabled`.

## Código

- Componente: [cnt_slider.dart](../../../../lib/core/widgets/cnt_slider.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntSlider(
  value: years,
  min: 1,
  max: 30,
  divisions: 29,
  semanticFormatterCallback: (value) => '${value.round()} anos',
  onChanged: preview,
  onChangeEnd: calculate,
)
```

## Relacionados

- [CntSliderField](cnt-slider-field.md): o mesmo trilho, com rótulo e valor.

Conferido em 2027-01-02.
