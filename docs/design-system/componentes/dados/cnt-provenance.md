# CntProvenance

De onde vem um número. Um ponto diz a situação do dado e, ao tocar, abre a fonte, o período, a publicação e a fórmula.

![CntProvenance no tema claro: indicadores com dado atual, defasado, estimado e indisponível, e o ponto sozinho nas quatro situações](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-provenance-claro.png#only-light)
![CntProvenance no tema escuro: indicadores com dado atual, defasado, estimado e indisponível, e o ponto sozinho nas quatro situações](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-provenance-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntprovenance%2Festados)

## Anatomia

1. **Ponto** de 6 px, na cor da situação.
2. **Painel da origem**, ao tocar: a situação, o motivo, a fonte, o período, a publicação, a coleta, a fórmula e o botão do documento, nesta ordem.

O que a origem não traz não aparece no painel: não há linha com travessão.

## Variantes

| Variante | O que é o alvo | Quando escolher |
|---|---|---|
| `CntProvenance` | Só o ponto | Ao lado de um rótulo de tabela ou de faixa |
| `CntProvenance.around` | O indicador inteiro | Indicador solto. `CntMetric.withProvenance` já usa esta |

Com `term`, a explicação do termo vem antes da origem, no mesmo painel.

## Estados

| Situação (`CntOriginStatus`) | Ponto | O que dizer |
|---|---|---|
| `current` | Verde, cheio | O dado é o mais recente |
| `stale` | Cor de atenção, cheio | `reason` diz por que está velho |
| `estimated` | Cinza, cheio | Estimativa ou valor de referência |
| `unavailable` | Cinza, vazado | Não há número. `reason` é obrigatório |

Os outros estados:

| Estado | O que muda |
|---|---|
| Aberto no celular | Folha, com o nome do indicador no título |
| Aberto a partir de 768 px | Balão ancorado no rótulo |
| Valores ocultos | Nada some: a origem é pública |

## Quando usar e quando não usar

Use para:

- indicador que vem de documento, de fonte externa ou de estimativa.

Não use para:

- a hora de uma cotação: use [CntFreshness](cnt-freshness.md);
- explicar o que o termo significa, sem falar da fonte: use [CntTermHelp](cnt-term-help.md);
- situação de um registro da pessoa, como "A receber": use [CntBadge](cnt-badge.md).

## Conteúdo

- `label` é o nome do indicador.
- `period` já vem escrito: "Até 30/09/2026".
- O motivo é uma frase: "A empresa ainda não publicou o balanço deste ano."
- Indisponível é travessão, nunca zero.

## Acessibilidade

- **Teclado:** Tab chega ao ponto ou ao indicador; Enter e Espaço abrem. Esc fecha o balão e devolve o foco.
- **Leitor de tela:** "Origem de Preço / lucro, Dado atual", com a dica "Abre a origem do dado". O conteúdo do balão é lido ao abrir.
- **Alvo de toque:** só o ponto, 44 × 44 no celular e 24 × 32 nas outras telas.
- **Cor:** só o indisponível tem outra forma. Atual, defasado e estimado se distinguem pela cor; o texto da situação está no painel e no leitor de tela.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `positive`, `warning`, `textTertiary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong`, `body`, `label`.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`, `controlSm`. [Traço](../../fundamentos/_gerado/stroke.md): `hairline`.

## Código

- Componente: [cnt_provenance.dart](../../../../lib/core/widgets/cnt_provenance.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntProvenance(
  const CntOrigin(
    status: CntOriginStatus.stale,
    source: 'CVM',
    period: 'Até 30/06/2026',
    reason: 'O resultado do trimestre seguinte já foi publicado.',
  ),
  label: 'P/L',
)
```

## Relacionados

- [CntMetric](cnt-metric.md): `CntMetric.withProvenance` junta o indicador e a origem.
- [CntFreshness](cnt-freshness.md): de quando é a cotação.
- [CntTermHelp](cnt-term-help.md): o que o termo quer dizer.

Conferido em 2027-01-02.
