# CntArrangeBar

Barra presa acima do conteúdo enquanto a pessoa organiza a tela. Diz o que está sendo organizado e como sair.

![CntArrangeBar no tema claro: no computador sem e com mudança, no tablet e no celular com as ações no pé](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-arrange-bar-claro.png#only-light)
![CntArrangeBar no tema escuro: no computador sem e com mudança, no tablet e no celular com as ações no pé](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-arrange-bar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntarrangebar%2Festados)

## Anatomia

1. **Título:** "Organizando" e o nome da tela, a visão e o tamanho de tela.
2. **Desfazer** e **Restaurar padrão**.
3. **Cancelar** e **Concluir**.

## Variantes

| Lugar | O que muda |
|---|---|
| Computador, com espaço | Desfazer e Restaurar padrão têm nome e ícone |
| Tablet, painel ou letra muito ampliada | Os dois ficam só com o ícone e o balão de ajuda |
| Celular | Cancelar e Concluir vão para o pé da tela, em `CntArrangeActions`, no lugar da barra inferior |

## Estados

| Estado | O que muda |
|---|---|
| Sem mudança (`onUndo` nulo) | Desfazer fica desabilitado |
| Já no padrão (`onRestore` nulo) | Restaurar padrão fica desabilitado |
| Tela igual nas duas visões (`lens` nula) | O título não cita a visão |

## Quando usar e quando não usar

Use para:

- nada, direto numa tela: `CntArrangeHost` monta a barra e guarda o rascunho.

Não use para:

- salvar ou cancelar um formulário: use [CntActionBar](../acoes/cnt-action-bar.md);
- organizar o menu do app: use [CntNavArrange](cnt-nav-arrange.md).

Para uma tela entrar no modo, declare os blocos numa `CntArrangeSurface`.

## Acessibilidade

- **Teclado:** Tab percorre Desfazer, Restaurar padrão, Cancelar e Concluir.
- **Leitor de tela:** o título é um cabeçalho e é anunciado quando a barra aparece.
- **Alvo de toque:** ao menos 44 px em cada ação.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `canvas`, `textPrimary`, `textSecondary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `body`, `bodyStrong`.
- [Espaço](../../fundamentos/_gerado/space.md): `x2`, `x4`.

## Código

- Componente: [cnt_arrange_bar.dart](../../../../lib/core/widgets/cnt_arrange_bar.dart)
- História: [arrange_stories.dart](../../../../lib/widgetbook/stories/arrange_stories.dart)

```dart
CntArrangeBar(
  screen: 'Visão geral',
  form: form,
  lens: lens,
  onUndo: changed ? undo : null,
  onRestore: custom ? restore : null,
  onCancel: cancel,
  onConclude: conclude,
)
```

## Relacionados

- [CntArrangeCells](cnt-arrange-cells.md): abas e indicadores no mesmo modo.
- `CntArrangeBlocks`: os blocos da tela no mesmo modo.

Conferido em 2027-01-02.
