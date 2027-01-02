# CntQueryPanel

A moldura de uma consulta ao mercado: escolhe entre o resultado, a espera, a falha e o vazio.

![CntQueryPanel no tema claro: o painel de uma consulta com resultado, com falha na atualização, com falha inicial e sem resultado](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-query-panel-claro.png#only-light)
![CntQueryPanel no tema escuro: o painel de uma consulta com resultado, com falha na atualização, com falha inicial e sem resultado](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-query-panel-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntquerypanel%2Festados)

## Anatomia

1. **Marca de atualização**, no topo da superfície, quando há resultado e chega outro.
2. **Aviso de falha**, acima do resultado que continua na tela.
3. **Resultado** (`child`).

## Variantes

Não há variantes de aparência. O que muda é o estado.

## Estados

| Situação | O que aparece |
|---|---|
| Primeira carga | O `child`, que já traz o próprio esqueleto |
| Atualização com dados | O resultado anterior e a marca de atualização |
| Falha com dados | O resultado anterior e o aviso, com nova tentativa |
| Falha na primeira carga | [CntLoadFailure](cnt-load-failure.md) |
| Sem resultado, com filtro (`onClear`) | "Nenhum ativo atende a esses critérios" |
| Sem resultado, sem filtro | "Nenhum ativo disponível", com "Atualizar lista" |

Uma atualização que falha nunca apaga o que estava na tela.

## Quando usar e quando não usar

Use para:

- uma lista de ativos consultada no mercado.

Não use para:

- outra lista: os textos falam de ativos. Monte com [CntPending](cnt-pending.md), [CntLoadFailure](cnt-load-failure.md) e [CntEmptyState](cnt-empty-state.md);
- dados da carteira: a página já trata esses estados, em [CntPageScaffold](../superficie/cnt-page-scaffold.md).

## Acessibilidade

- **Teclado:** só os botões da falha e do vazio, e o que houver no resultado.
- **Leitor de tela:** a falha é anunciada. O resultado anterior continua na árvore de leitura.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x3`, entre o aviso e o resultado.

## Código

- Componente: [cnt_market_data.dart](../../../../lib/core/widgets/cnt_market_data.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
CntQueryPanel(
  loading: state.loading,
  failed: state.failed,
  hasData: state.items.isNotEmpty,
  onRetry: reload,
  onClear: clearFilters,
  child: results,
)
```

## Relacionados

- [CntTopProgress](cnt-top-progress.md): o trilho que a marca de atualização acende.

Conferido em 2027-01-02.
