# CntFieldPair

Dois campos relacionados na mesma linha. Empilha quando não há largura para os dois.

![CntFieldPair no tema claro: os dois campos lado a lado e empilhados no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-field-pair-claro.png#only-light)
![CntFieldPair no tema escuro: os dois campos lado a lado e empilhados no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-field-pair-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntfieldpair%2Festados)

## Anatomia

1. **Primeiro campo** (`first`).
2. **Segundo campo** (`second`), com a mesma largura.

## Variantes

Uma forma só. Os campos ficam lado a lado a partir de 420 px: 204 para cada um e 12 entre eles. A letra ampliada pede mais largura. `minFieldWidth` muda a medida de cada campo.

## Quando usar e quando não usar

Use para:

- valores que se leem juntos: quantidade e preço, de e até.

Não use para:

- campos sem relação: empilhe-os no formulário;
- período de datas com atalhos: use [CntDateRange](cnt-date-range.md).

Cada campo guarda o próprio rótulo e o próprio erro. O erro de um não desloca o outro.

## Acessibilidade

- **Teclado:** Tab vai do primeiro para o segundo.
- **Leitor de tela:** lê os dois campos em sequência. O par não tem nome próprio.
- **Escala:** com a letra ampliada, o par empilha antes de cortar um rótulo.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x3` entre os campos na mesma linha.

## Código

- Componente: [cnt_fields.dart](../../../../lib/core/widgets/cnt_fields.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntFieldPair(
  first: quantityField,
  second: priceField,
)
```

## Relacionados

- [CntFieldWell](cnt-field-well.md): a moldura de cada campo.
- [CntDateRange](cnt-date-range.md): as duas datas de um período.

Conferido em 2027-01-02.
