# CntEmptyState

O que aparece quando não há conteúdo: diz por que está vazio e qual é o próximo passo.

![CntEmptyState no tema claro: página ainda sem dados, seção com filtro sem resultado, nada pendente, dado inexistente na fonte, valores ocultos, linha dentro de tabela e celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-empty-state-claro.png#only-light)
![CntEmptyState no tema escuro: página ainda sem dados, seção com filtro sem resultado, nada pendente, dado inexistente na fonte, valores ocultos, linha dentro de tabela e celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-empty-state-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntemptystate%2Festados)

## Anatomia

1. **Arte** da marca, ou um ícone.
2. **Título:** o estado.
3. **Mensagem**, opcional: o próximo passo.
4. **Ação** principal e ação secundária, opcionais.

`CntStateLayout` é a montagem comum a esta peça e a [CntLoadFailure](cnt-load-failure.md). Aceita também um `detail`, como um selo, entre a mensagem e as ações.

## Variantes

| Motivo (`kind`) | Quando escolher | Ação |
|---|---|---|
| `first` | Ainda não há dados | A que começa, em destaque |
| `filtered` | O filtro escondeu tudo | "Limpar filtros" |
| `done` | Não há nada pendente | Nenhuma |
| `unavailable` | A fonte não tem esse dado | Opcional |
| `masked` | Os valores estão ocultos | "Mostrar valores" |

| Tamanho (`size`) | Aparência | Quando escolher |
|---|---|---|
| `page` | Arte de 160 px e título grande | A página inteira está vazia |
| `section` | Arte de 96 px e título de seção | Uma seção está vazia. É o padrão |
| `inline` | Ícone e uma linha | Dentro de tabela ou de card pequeno |

O texto tem até 440 px de largura.

## Quando usar e quando não usar

Use para:

- lista, gráfico ou página sem nada a mostrar.

Não use para:

- uma falha: use [CntLoadFailure](cnt-load-failure.md);
- uma espera: use [CntPending](cnt-pending.md);
- a carteira sem ativos: use [CntEmptyPortfolioState](cnt-empty-portfolio-state.md);
- a carteira só com posições encerradas: use [CntClosedPortfolioState](cnt-closed-portfolio-state.md).

## Conteúdo

- O título diz o estado: "Nenhum provento neste período".
- A mensagem diz o que fazer. Não culpa a pessoa.
- Se o dado não existe na fonte, diga isso. Não sugira tentar de novo.

## Acessibilidade

- **Teclado:** só as ações recebem foco.
- **Leitor de tela:** o título é um cabeçalho, menos em `inline`. A arte não é lida.
- **Alvo de toque:** o de [CntButton](../acoes/cnt-button.md).
- **Texto ampliado:** em `page`, o título tem um limite próprio de ampliação.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `display`, `sectionTitle` e `body`. [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`, e `positive` em `done`.
- [Espaço](../../fundamentos/_gerado/space.md): `x2`, `x3`, `x4`, `x6` e `x8`. [Medidas](../../fundamentos/_gerado/size.md): `iconXl`.

## Código

- Componente: [cnt_empty_state.dart](../../../../lib/core/widgets/cnt_empty_state.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
CntEmptyState(
  kind: CntEmptyKind.filtered,
  title: 'Nenhum ativo com esses filtros',
  onAction: clearFilters,
)
```

## Relacionados

- [CntLoadFailure](cnt-load-failure.md): a mesma forma, para a falha.
- [CntPinArt](../marca/cnt-pin-art.md): a arte de cada motivo.

Conferido em 2027-01-02.
