# CntStepHeading

Passo de um roteiro, com número, título e o conteúdo dele dentro. Os passos formam uma coluna, na ordem em que se fazem.

![CntStepHeading no tema claro: um passo feito, um atual com conteúdo e um a fazer](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-step-heading-claro.png#only-light)
![CntStepHeading no tema escuro: um passo feito, um atual com conteúdo e um a fazer](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-step-heading-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntstepheading%2Festados)

## Anatomia

1. **Círculo** com o número ou, no passo feito, um tique.
2. **Título**.
3. **Resumo** (`summary`), opcional: o que já foi feito.
4. **Conteúdo** (`child`), opcional.
5. **Linha** até o passo seguinte. O último, com `last`, não tem.

## Variantes

Uma forma só. O que muda é o estado.

## Estados

| Estado (`state`) | O que muda |
|---|---|
| `done` | Círculo verde suave, com tique |
| `current` | Círculo violeta cheio, com o número |
| `pending` | Só o contorno, com o número |

## Quando usar e quando não usar

Use para:

- tarefa com ordem, feita na mesma tela, como apurar, gerar e pagar um DARF.

Não use para:

- mostrar o roteiro inteiro de relance: use [CntStepRail](cnt-step-rail.md);
- lista sem ordem: use `CntSectionCard` ou uma lista comum.

O passo não abre nem fecha sozinho. Quem usa decide o conteúdo de cada um.

## Conteúdo

- O título é uma ação: "Confira as operações".
- O resumo diz o resultado: "12 vendas em março de 2026".

## Acessibilidade

- **Teclado:** o passo não recebe foco. Tab vai direto ao que estiver dentro dele.
- **Leitor de tela:** lê o número, o estado e o título, como um cabeçalho: "Passo 2, atual. Gere o DARF".
- **Estado:** não depende só da cor. O feito tem tique, e o leitor diz o estado.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `positive`, `positiveSoft`, `primaryButtonBg`, `textOnPrimary`, `borderControl`, `borderFaint`, `textSecondary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `sectionTitle`, `caption`, `labelStrong`.
- [Medidas](../../fundamentos/_gerado/size.md): `iconSm`.
- [Espaço](../../fundamentos/_gerado/space.md): `x6` no círculo e `x3` até o texto.

## Código

- Componente: [cnt_step_heading.dart](../../../../lib/core/widgets/cnt_step_heading.dart)
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

```dart
CntStepHeading(
  number: 2,
  title: 'Gere o DARF',
  state: CntStepState.current,
  child: darfForm,
)
```

## Relacionados

- [CntStepRail](cnt-step-rail.md): os mesmos estados, numa linha.

Conferido em 2027-01-02.
