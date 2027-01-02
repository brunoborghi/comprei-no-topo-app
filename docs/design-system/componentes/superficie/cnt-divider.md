# CntDivider

Uma linha fina entre dois assuntos da mesma superfície.

![CntDivider no tema claro: linha com e sem respiro, com rótulo no meio e na vertical](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-divider-claro.png#only-light)
![CntDivider no tema escuro: linha com e sem respiro, com rótulo no meio e na vertical](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-divider-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntdivider%2Festados)

## Anatomia

1. **Linha** de 1 px.
2. **Respiro** (`gap`), opcional: o espaço total que a linha ocupa.
3. **Rótulo** (`label`), opcional, no meio da linha.

## Variantes

| Variante | Quando escolher |
|---|---|
| Sem respiro | Entre linhas que já têm espaço próprio |
| `gap` de `x4`, `x6` ou `x8` | Entre dois blocos. Outro valor não é aceito |
| `label` | Começa um grupo, e a linha traz o nome dele |
| `CntDivider.vertical` | Entre peças lado a lado. Quem usa define a altura |

## Quando usar e quando não usar

Use para:

- separar o rodapé, o cabeçalho preso ou os itens de uma lista.

Não use para:

- separar cards: o espaço entre eles já faz isso;
- contornar um conteúdo: use [CntCardSurface](cnt-card-surface.md) com `outline`.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** a linha não é lida. O rótulo é.
- **Contraste:** em alto contraste, a linha usa a borda forte.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `borderFaint`, e `borderStrong` em alto contraste.
- [Traço](../../fundamentos/_gerado/stroke.md): `hairline`. [Espaço](../../fundamentos/_gerado/space.md): `x4`, `x6` e `x8` no respiro, e `x3` em volta do rótulo.
- [Tipografia](../../fundamentos/_gerado/typography.md): `overline`.

## Código

- Componente: [cnt_divider.dart](../../../../lib/core/widgets/cnt_divider.dart)
- História: [surface_stories.dart](../../../../lib/widgetbook/stories/surface_stories.dart)

```dart
const CntDivider(gap: CntSpace.x6)
```

## Relacionados

- [CntDisclosure](cnt-disclosure.md): o grupo já traz os divisores.
- [CntSectionCard](cnt-section-card.md): o rodapé já vem com um.

Conferido em 2027-01-02.
