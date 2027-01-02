# CntSliderField

Deslizante com rótulo e valor, para simular e filtrar. O valor acompanha o dedo, e o cálculo roda quando ele sai.

![CntSliderField no tema claro: com ajuda e referência, com número exato, desabilitado e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-slider-field-claro.png#only-light)
![CntSliderField no tema escuro: com ajuda e referência, com número exato, desabilitado e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-slider-field-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntsliderfield%2Festados)

## Anatomia

1. **Rótulo**, com um botão de ajuda opcional (`help`).
2. **Valor**, à direita do rótulo.
3. **Trilho** de [CntSlider](cnt-slider.md), com marca de referência opcional.
4. **Pontas** (`minLabel` e `maxLabel`), opcionais.

## Variantes

| Opção | O que muda | Quando escolher |
|---|---|---|
| Só leitura do valor | O valor é texto | O ajuste aproximado basta. É o padrão |
| `editable` | O valor vira um [CntNumberField](cnt-number-field.md) | A pessoa pode querer um número exato |

## Estados

| Estado | O que muda |
|---|---|
| Arraste | O valor fica violeta |
| Número fora do intervalo | É trazido para a ponta mais próxima ao sair do campo |
| Desabilitado (`onChangeEnd` nulo) | Rótulo, valor e trilho esmaecem |

## Quando usar e quando não usar

Use para:

- premissa de um simulador: rendimento, prazo, aporte;
- filtro por faixa, quando o valor aproximado basta.

Não use para:

- dado que precisa ser exato, como o preço de uma compra: use [CntNumberField](cnt-number-field.md);
- poucos valores: use [CntChoiceChips](cnt-choice-chips.md).

## Conteúdo

- `format` escreve o valor com unidade: "9,50%".
- As pontas dizem o começo e o fim do trilho, com a mesma unidade.

## Acessibilidade

- **Teclado:** as teclas de [CntSlider](cnt-slider.md). Com `editable`, Tab passa antes pelo número.
- **Leitor de tela:** lê o rótulo e o valor escrito por `format`. As pontas não são lidas.
- **Ajuda:** use `CntTermHelpButton`, que tem nome e foco próprios.
- **Escala:** com a letra ampliada, o valor desce para a linha de baixo.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `label`, `bodyStrong` no valor e `caption` nas pontas.
- [Cor por papel](../../fundamentos/_gerado/color.md): `primary` no valor durante o arraste.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `disabled`.

O trilho usa os tokens de [CntSlider](cnt-slider.md).

## Código

- Componente: [cnt_slider_field.dart](../../../../lib/core/widgets/cnt_slider_field.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntSliderField(
  label: 'Rendimento por ano',
  value: rate,
  min: 0,
  max: 20,
  divisions: 40,
  format: CntFormat.percent,
  onChangeEnd: simulate,
)
```

## Relacionados

- [CntSlider](cnt-slider.md): só o trilho.
- [CntNumberField](cnt-number-field.md): só o número.

Conferido em 2027-01-02.
