# CntRadioGroup

Escolha única com todas as opções à vista, uma por linha. Cada linha é um `CntRadio`.

![CntRadioGroup no tema claro: três classes de ativo com uma escolhida, e o grupo desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-radio-group-claro.png#only-light)
![CntRadioGroup no tema escuro: três classes de ativo com uma escolhida, e o grupo desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-radio-group-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntradiogroup%2Festados)

## Anatomia

1. **Rótulo** do grupo, acima.
2. **Opções:** um círculo e o texto de cada uma.

## Variantes

Uma forma só. Com `labelVisible` falso, o rótulo some da tela e continua no leitor.

`CntRadio` sozinho não tem navegação por setas. Use sempre o grupo.

## Estados

| Estado | O que muda |
|---|---|
| Escolhida | Círculo violeta, com um ponto |
| Sem escolha (`value` nulo) | Nenhum ponto. Sem exemplo no catálogo |
| Cursor em cima | Contorno mais forte |
| Desabilitado (`onChanged` nulo) | As opções esmaecem |

## Quando usar e quando não usar

Use para:

- duas a cinco opções que a pessoa compara antes de escolher;
- opções com texto mais longo.

Não use para:

- muitas opções: use [CntSelectField](cnt-select-field.md);
- valores curtos, como percentuais: use [CntChoiceChips](cnt-choice-chips.md);
- mais de uma escolha: use [CntCheckbox](cnt-checkbox.md).

## Conteúdo

- O rótulo diz o que se escolhe: "Classe".
- As opções têm a mesma forma: todas substantivos ou todas frases.

## Acessibilidade

- **Teclado:** o grupo é uma parada só do Tab. As setas mudam a escolha; Home e End vão às pontas.
- **Leitor de tela:** lê o nome do grupo, a opção e se está marcada.
- **Alvo de toque:** a linha da opção, com ao menos 44 px de altura.

A seta já escolhe. Por isso, não ligue a troca a algo que demora ou não se desfaz.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `borderControl`, `textSecondary`, `focus`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label` no rótulo e `body` nas opções.
- [Medidas](../../fundamentos/_gerado/size.md): `iconMd` no círculo e `touch` no alvo.
- [Movimento](../../fundamentos/_gerado/motion.md): `fast`.

## Código

- Componente: [cnt_choice.dart](../../../../lib/core/widgets/cnt_choice.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntRadioGroup<String>(
  label: 'Classe',
  options: const {'acoes': 'Ações BR', 'fiis': 'FIIs'},
  value: assetClass,
  onChanged: choose,
)
```

## Relacionados

- [CntChoiceChips](cnt-choice-chips.md): a mesma escolha, em linha.
- [CntSelectField](cnt-select-field.md): a mesma escolha, numa lista que abre.

Conferido em 2027-01-02.
