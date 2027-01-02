# CntNumberField

Campo para dinheiro, percentual, quantidade e número inteiro. Aceita o que a pessoa digita ou cola e formata ao sair.

![CntNumberField no tema claro: dinheiro, percentual, quantidade com botões, dólar com erro, preço com doze casas e cotas no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-number-field-claro.png#only-light)
![CntNumberField no tema escuro: dinheiro, percentual, quantidade com botões, dólar com erro, preço com doze casas e cotas no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-number-field-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntnumberfield%2Festados)

## Anatomia

1. **Moldura** de [CntFieldWell](cnt-field-well.md).
2. **Unidade:** a moeda antes do número, ou o sinal de porcentagem depois.
3. **Número**, alinhado à direita.
4. **Botões de menos e mais** (`stepper`), opcionais.

## Variantes

| Tipo (`kind`) | Casas decimais | Quando escolher |
|---|---|---|
| `money` | 2 | Preço e total. `currency` troca o real pelo dólar |
| `percent` | 2 | Taxa e meta |
| `quantity` | Até 8, só as que existirem | Cotas e frações |
| `integer` | Nenhuma | Contagem |

`decimals` aceita mais casas quando o preço é muito pequeno, como o de cripto. `stepper` serve para quantidades pequenas, que se acertam de um em um.

## Estados

| Estado | O que muda |
|---|---|
| Foco | Os pontos de milhar saem, e fica fácil editar |
| Sem foco | O número volta formatado |
| Erro | O de [CntFieldWell](cnt-field-well.md) |
| No limite de `min` ou `max` | O botão de passo daquele lado desabilita |

## Quando usar e quando não usar

Use para:

- todo valor numérico exato de um formulário.

Não use para:

- ajuste aproximado dentro de um intervalo: use [CntSliderField](cnt-slider-field.md);
- poucos valores fixos: use [CntChoiceChips](cnt-choice-chips.md);
- mostrar um valor: use [CntAmount](../dados/cnt-amount.md).

`min` e `max` limitam só o passo. O número digitado fora deles é aceito: quem usa valida e mostra o erro.

## Conteúdo

- Não escreva a unidade no rótulo. Ela já está no campo.
- O erro diz qual valor serve: "Informe um valor maior que zero."

## Acessibilidade

- **Teclado:** as setas para cima e para baixo somam um passo (`step`). Com Shift, dez passos. Ponto ou vírgula viram a casa decimal.
- **Colar:** entende "1.234,56" e "1,234.56".
- **Leitor de tela:** lê o rótulo e o número. Os botões dizem o que fazem e em qual campo.
- **Alvo de toque:** 48 px de altura no celular.
- **Celular:** abre o teclado numérico.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `body`, com algarismos da mesma largura.

O resto vem de [CntFieldWell](cnt-field-well.md) e de [CntIconButton](../acoes/cnt-icon-button.md).

## Código

- Componente: [cnt_text_fields.dart](../../../../lib/core/widgets/cnt_text_fields.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntNumberField(
  label: 'Quantidade',
  kind: CntNumberKind.quantity,
  stepper: true,
  value: quantity,
  onChanged: (value) => setState(() => quantity = value),
)
```

`onChanged` chega a cada tecla. O campo vazio manda nulo, e não zero.

## Relacionados

- [CntSliderField](cnt-slider-field.md): ajusta arrastando.
- [CntTextField](cnt-text-field.md): para texto.

Conferido em 2027-01-02.
