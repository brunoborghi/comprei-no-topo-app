# CntEmptyPortfolioState

A carteira ainda sem ativos: três jeitos de começar. Também abre como guia para quem já tem carteira.

![CntEmptyPortfolioState no tema claro: o primeiro acesso, o vazio de uma seção e o celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-empty-portfolio-state-claro.png#only-light)
![CntEmptyPortfolioState no tema escuro: o primeiro acesso, o vazio de uma seção e o celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-empty-portfolio-state-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntemptyportfoliostate%2Festados)

## Anatomia

1. **Arte, título e mensagem.**
2. **Registrar**, a opção em destaque.
3. **Importar** uma planilha.
4. **Explorar** ativos.

## Variantes

| Variante | Quando escolher |
|---|---|
| `CntEmptyPortfolioState.start` | O primeiro acesso, na Visão geral |
| `title` e `message` próprios | O vazio de outra tela da carteira |
| `showGuide` | Abrir as mesmas opções num diálogo largo, a pedido da pessoa |

**Largura.** Com 920 px ou mais, as opções ficam em duas colunas. O limite cresce com o tamanho do texto. No guia, é sempre uma coluna.

## Estados

| Estado | O que muda |
|---|---|
| No guia | Há um "Fechar guia", e escolher uma opção fecha o diálogo antes de seguir. Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- qualquer tela que depende da carteira, quando ela nunca teve um ativo.

Não use para:

- uma carteira só com posições encerradas: use [CntClosedPortfolioState](cnt-closed-portfolio-state.md);
- um filtro sem resultado: use [CntEmptyState](cnt-empty-state.md);
- uma carteira que não carregou: use [CntLoadFailure](cnt-load-failure.md).

## Conteúdo

- O título da seção diz o que aparecerá ali: "Seus proventos aparecem aqui".
- As opções são as mesmas em toda tela. Não crie uma quarta.

## Acessibilidade

- **Teclado:** Tab passa pelas três opções, na ordem da tela. Enter e Espaço acionam.
- **Leitor de tela:** cada opção é um botão, com título e explicação.
- **Alvo de toque:** a opção inteira.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `pageTitle` e `body`. [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`.
- [Espaço](../../fundamentos/_gerado/space.md): `x2`, `x4` e `x10`.

## Código

- Componente: [cnt_empty_portfolio_state.dart](../../../../lib/core/widgets/cnt_empty_portfolio_state.dart). Registrar e importar chegam por `PortfolioEntryActions`, acima dele na árvore.
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
const CntEmptyPortfolioState(
  title: 'Seus proventos aparecem aqui',
  message: 'Registre a primeira compra para começar.',
)
```

## Relacionados

- [CntClosedPortfolioState](cnt-closed-portfolio-state.md): a carteira que já teve ativos.
- [CntEmptyState](cnt-empty-state.md): o vazio comum.

Conferido em 2027-01-02.
