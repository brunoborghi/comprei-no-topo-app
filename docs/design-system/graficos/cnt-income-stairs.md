# CntIncomeStairs

Mostra as despesas que a renda passiva já cobre, como degraus de uma escada.

![CntIncomeStairs no tema claro: sete degraus com rolagem, valores ocultos, celular, nenhum coberto, todos cobertos, dois, um, doze e rótulos longos](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-income-stairs-claro.png#only-light)
![CntIncomeStairs no tema escuro: sete degraus com rolagem, valores ocultos, celular, nenhum coberto, todos cobertos, dois, um, doze e rótulos longos](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-income-stairs-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntincomestairs%2Festados)

**Pergunta que responde:** o que a minha renda já paga, e qual é o próximo passo?

## Anatomia

1. **Degrau:** um patamar por despesa, ou por parte da meta de renda, com nome, valor e situação.
2. **Degrau coberto:** linha cheia em `primary`, com área e um tique.
3. **Próximo degrau** e os **distantes:** linha tracejada.
4. **Degrau que já foi coberto e deixou de ser:** ícone próprio, em `warning`.
5. **"Você está aqui":** o ponto na subida até o próximo degrau.

A altura indica a ordem, não a proporção do valor. Com mais de oito degraus, ou em largura menor que 900 px, a escada rola de lado e abre perto do ponto atual.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Sete degraus, com rolagem | Cobertos, o próximo e os distantes |
| Valores ocultos | Somem os valores. Nomes e situação ficam |
| Celular | Abre a partir do ponto atual |
| Nenhum coberto | O ponto na base |
| Todos cobertos | O ponto no alto |
| Dois, um e doze degraus | Os tamanhos extremos |
| Rótulos longos, com um que já foi coberto | O texto quebra, e o ícone do degrau perdido |
| Sem degraus | Não desenha nada. A tela mostra o vazio dela. Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- a aba Renda da Travessia.

Não use para:

- comparar valores pela altura: ela não é proporcional;
- o prazo até a independência: use [CntFireProjectionChart](cnt-fire-projection-chart.md).

## Conteúdo

- Cada degrau tem nome curto: "Internet", "10% da meta".
- `here` é o texto do ponto atual, com o valor da renda. `masked` não o esconde: escreva-o já com a máscara.
- O componente não tem moldura. Use-o num card sem recuo.

## Acessibilidade

- **Teclado:** as setas rolam a escada.
- **Leitor de tela:** ouve o resumo e depois cada degrau, em ordem, com a situação.
- **Tabela:** não tem. A leitura por degrau faz esse papel.
- **Cor:** coberto é linha cheia com tique; o resto é tracejado.
- **Texto grande:** o texto nunca encolhe. A escada rola.
- **Movimento reduzido:** sem entrada, e o halo do ponto atual fica parado. Sem isso, ele respira em repetição.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `warning`, `positive`, `borderStrong`, `borderSubtle`, `textPrimary`, `textSecondary`, `textTertiary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `linePrimary`, `lineSecondary`, `bandFill`, `invested`, `heightCompact`, `heightMedium`.
- [Medidas](../fundamentos/_gerado/size.md): `endDot`, `pinHalo`.

## Código

- Componente: [cnt_income_stairs.dart](../../../lib/core/widgets/charts/cnt_income_stairs.dart)
- História: [income_stories.dart](../../../lib/widgetbook/stories/income_stories.dart)

```dart
CntIncomeStairs(
  steps: steps,
  lastCovered: lastCovered,
  climb: climb,
  here: 'Você está aqui',
  masked: masked,
)
```

## Relacionados

- [CntWaterfall](cnt-waterfall.md): parcelas que formam um total, com altura proporcional.

Conferido em 2027-01-02.
