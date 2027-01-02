# CntAreaSkeleton

O esqueleto da primeira carga de uma lista, com a forma das linhas que vão chegar.

![CntAreaSkeleton no tema claro: o esqueleto de cada área: Visão geral, Explorar ativos, Meus ativos, Proventos e extrato, Notícias e Calendário](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-area-skeleton-claro.png#only-light)
![CntAreaSkeleton no tema escuro: o esqueleto de cada área: Visão geral, Explorar ativos, Meus ativos, Proventos e extrato, Notícias e Calendário](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-area-skeleton-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntareaskeleton%2Festados)

## Anatomia

1. **Linhas** com blocos no lugar do logo, dos textos e dos valores.
2. **Divisor** entre as linhas.
3. **Trilho do topo**, aceso enquanto a espera durar.

## Variantes

| Área (`area`) | Forma |
|---|---|
| Visão geral, Explorar ativos, Meus ativos, Proventos e extrato, Notícias, Calendário | A linha de cada lista |
| `CntAreaSkeleton.custom` | Outra forma, montada por quem usa, com o rótulo dela |

`rows` muda o número de linhas.

**Largura.** A forma muda em 800 px, e o limite cresce com o tamanho do texto. Com o texto muito ampliado, os blocos empilham.

## Estados

| Estado | O que muda |
|---|---|
| Esperando | Os blocos pulsam devagar |
| `paused` | Os blocos ficam parados |

## Quando usar e quando não usar

Use para:

- a primeira leitura de uma lista longa.

Não use para:

- um valor, um gráfico ou uma tabela pequena: use [CntPending](cnt-pending.md) com [CntShapedSkeleton](cnt-shaped-skeleton.md);
- uma lista que já tem dados: mantenha os dados à vista.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** um anúncio só, com o nome da área. Os blocos não são lidos.
- **Movimento reduzido:** os blocos ficam parados.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `borderSubtle`. As cores e o pulso dos blocos são os de [CntSkeleton](cnt-skeleton.md).

## Código

- Componente: [cnt_area_skeleton.dart](../../../../lib/core/widgets/cnt_area_skeleton.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
CntAreaSkeleton.custom(
  label: 'Carregando pendências',
  child: const CntShapedSkeleton.lines(),
)
```

## Relacionados

- [CntShapedSkeleton](cnt-shaped-skeleton.md): a forma de um bloco.
- [CntTopProgress](cnt-top-progress.md): o trilho do topo.

Conferido em 2027-01-02.
