# CntTermHelp

Explica um termo de mercado sem sair da tela: o que é, como calculamos e os outros nomes dele.

![CntTermHelp no tema claro: indicador que abre a explicação, rótulo com sublinhado pontilhado e botão de ajuda ao lado de um rótulo](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-term-help-claro.png#only-light)
![CntTermHelp no tema escuro: indicador que abre a explicação, rótulo com sublinhado pontilhado e botão de ajuda ao lado de um rótulo](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-term-help-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcnttermhelp%2Festados)

## Anatomia

1. **Gatilho:** o indicador inteiro ou um botão pequeno.
2. **Explicação:** nome, texto, "Como calculamos" e "Também chamado de".

A partir de 768 px, a explicação abre num balão junto do rótulo. No celular, abre numa folha.

## Variantes

| Peça | O que faz | Quando escolher |
|---|---|---|
| `CntTermHelp` | O indicador inteiro abre a explicação | O indicador não leva a outro lugar |
| `CntTermHelpButton` | Um botão de ajuda depois do rótulo | O rótulo já tem outra ação, como ordenar |
| `CntTermLabel` | Só o rótulo, com sublinhado pontilhado | Dentro de um `CntTermHelp`. Sozinho, não abre nada |

`detail` põe no alto da explicação o número por trás de uma leitura em palavras.

Para explicar vários termos de uma vez, `showCntTermsHelp` abre um painel com a lista.

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima e foco | Véu e anel em volta do indicador ou do botão |
| Aberta | O balão fica junto do rótulo; no celular, a folha cobre a tela |
| Valores ocultos | A explicação é texto público. Não passe dinheiro nem quantidade em `detail` |

## Quando usar e quando não usar

Use para:

- termo que quem começa a investir pode não conhecer.

Não use para:

- indicador com [CntMetric](cnt-metric.md) e `term`: ele já traz a explicação;
- a origem de um número: use [CntProvenance](cnt-provenance.md);
- aviso que todos precisam ler: escreva na tela.

## Conteúdo

- O texto vem de `CntTerm`. Não escreva a explicação na tela: acrescente o termo lá.
- O rótulo é o termo de mercado. O nome leigo fica na explicação.

## Acessibilidade

- **Teclado:** Tab chega ao gatilho, Enter e Espaço abrem, Esc fecha.
- **Leitor de tela:** o indicador é lido com a dica "Abre a explicação". O botão diz "Entenda" e o nome do termo.
- **Alvo de toque:** o indicador inteiro. O botão tem 32 px de largura e, no celular, 44 px de altura.
- **Cor:** o sublinhado pontilhado mostra que há explicação, sem depender de cor.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong`, `body`, `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `borderControl` no sublinhado, `textSecondary`.
- [Medidas](../../fundamentos/_gerado/size.md): `controlSm`, `touch`.
- [Larguras de mudança](../../fundamentos/_gerado/breakpoint.md): `tablet`, onde a folha vira balão.

## Código

- Componente: [cnt_term_help.dart](../../../../lib/core/widgets/cnt_term_help.dart). Os textos estão em [cnt_terms.dart](../../../../lib/core/copy/cnt_terms.dart).
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntTermHelpButton(CntTerm.rendimento12m)
```

## Relacionados

- [CntMetric](cnt-metric.md): o indicador que já explica o termo.
- [CntSortHeading](cnt-sort-heading.md): a ajuda no nome da coluna.

Conferido em 2027-01-02.
