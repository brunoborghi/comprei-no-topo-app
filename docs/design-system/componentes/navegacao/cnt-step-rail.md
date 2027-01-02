# CntStepRail

Roteiro inteiro numa linha, com o estado de cada passo. Mostra onde a pessoa está e quanto falta.

![CntStepRail no tema claro: nenhum passo concluído, alguns, todos, no celular e com rótulos longos](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-step-rail-claro.png#only-light)
![CntStepRail no tema escuro: nenhum passo concluído, alguns, todos, no celular e com rótulos longos](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-step-rail-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntsteprail%2Festados)

## Anatomia

1. **Círculo** numerado, um por passo.
2. **Linha** entre os círculos.
3. **Rótulo**, embaixo.

## Variantes

| Forma | Quando aparece |
|---|---|
| Horizontal | O caso comum. O rótulo quebra entre as palavras |
| Vertical | Quando nem uma palavra cabe embaixo do círculo, como no texto muito ampliado |

A troca é automática.

## Estados

| Estado do passo | O que muda |
|---|---|
| `done` | Círculo violeta cheio, e a linha seguinte também violeta |
| `current` | Contorno violeta mais grosso e rótulo forte |
| `pending` | Contorno cinza |

O número continua à vista em todos.

## Quando usar e quando não usar

Use para:

- três a cinco passos que se repetem, como o roteiro do mês.

Não use para:

- passo com conteúdo dentro: use [CntStepHeading](cnt-step-heading.md);
- quanto falta de algo que se mede: use `CntProgress`;
- navegar: o trilho não é clicável.

## Conteúdo

- Uma palavra por passo, de preferência: "Proventos", "Aporte".

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** lê cada passo por inteiro: "Passo 3 de 4: Alocação, atual". Os outros estados são lidos como "concluído" e "pendente".
- **Escala:** o círculo cresce com a letra.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `onPrimary`, `borderControl`, `borderStrong`, `textSecondary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label`, `labelStrong`.
- [Medidas](../../fundamentos/_gerado/size.md): `avatarSm`.
- [Traço](../../fundamentos/_gerado/stroke.md): `focus`, `emphasis`, `hairline`.

## Código

- Componente: [cnt_step_rail.dart](../../../../lib/core/widgets/cnt_step_rail.dart)
- História: [habit_stories.dart](../../../../lib/widgetbook/stories/habit_stories.dart)

```dart
const CntStepRail(
  steps: [
    CntRailStep('Proventos', CntStepState.done),
    CntRailStep('Aporte', CntStepState.current),
    CntRailStep('Imposto', CntStepState.pending),
  ],
)
```

## Relacionados

- [CntStepHeading](cnt-step-heading.md): o passo com o conteúdo dele.

Conferido em 2027-01-02.
