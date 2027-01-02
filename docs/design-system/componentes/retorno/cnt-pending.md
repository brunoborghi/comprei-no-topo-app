# CntPending

Troca um conteúdo pelo esqueleto dele enquanto a resposta não chega. O que está em volta continua na tela.

![CntPending no tema claro: carregando, com um bloco no lugar do valor, e pronto](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-pending-claro.png#only-light)
![CntPending no tema escuro: carregando, com um bloco no lugar do valor, e pronto](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-pending-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntpending%2Festados)

## Anatomia

1. **Esqueleto** (`placeholder`), com a forma do conteúdo.
2. **Conteúdo** (`child`), quando chega.

## Variantes

| Parâmetro | Quando usar |
|---|---|
| `label` | Sempre que der para dizer o que está vindo: "Carregando proventos". Sem ele, é lido "Carregando" |
| `area` | A espera é a de uma área inteira da tela |

## Estados

| Estado | O que aparece |
|---|---|
| Até 300 ms | Nada: uma resposta rápida não pisca |
| Depois disso | O esqueleto, por ao menos 400 ms |
| Outro esqueleto já à vista | Este aparece junto, sem esperar |
| Resposta | O conteúdo |

## Quando usar e quando não usar

Use para:

- a primeira carga de um trecho da tela.

Não use para:

- atualizar o que já está à vista: mantenha o dado e use `CntRefreshMark`, que acende [CntTopProgress](cnt-top-progress.md);
- uma ação em andamento: use [CntButton](../acoes/cnt-button.md) com `loading`;
- uma seção com título: passe `loadingPlaceholder` a [CntSectionCard](../superficie/cnt-section-card.md), que já usa esta peça.

## Conteúdo

- O rótulo diz o que está vindo, e não "Aguarde".

## Acessibilidade

- **Teclado:** o esqueleto não recebe foco.
- **Leitor de tela:** um anúncio por região. Os blocos não são lidos.
- **Movimento reduzido:** o esqueleto fica parado.

## Tokens

- [Movimento](../../fundamentos/_gerado/motion.md): `skeletonDelay` e `skeletonHold`.

## Código

- Componente: [cnt_area_skeleton.dart](../../../../lib/core/widgets/cnt_area_skeleton.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
CntPending(
  loading: loading,
  label: 'Carregando proventos',
  placeholder: const CntShapedSkeleton.columns(),
  child: chart,
)
```

## Relacionados

- [CntShapedSkeleton](cnt-shaped-skeleton.md): as formas prontas.
- [CntAreaSkeleton](cnt-area-skeleton.md): a lista inteira de uma área.

Conferido em 2027-01-02.
