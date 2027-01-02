# CntPeriodReturns

Compara o retorno de um ativo com o CDI e o Ibovespa em cada período. Responde se valeu mais que deixar no CDI.

![CntPeriodReturns no tema claro: tabela de retorno por período com CDI, Ibovespa e diferença, sem um índice, no celular e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-period-returns-claro.png#only-light)
![CntPeriodReturns no tema escuro: tabela de retorno por período com CDI, Ibovespa e diferença, sem um índice, no celular e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-period-returns-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntperiodreturns%2Festados)

## Anatomia

1. **Período:** de um mês até "Desde a primeira compra".
2. **Ativo, CDI e Ibovespa:** o retorno de cada um.
3. **Diferença para o CDI**, em pontos percentuais, com uma barra que sai do centro. Todas as linhas usam a mesma escala.
4. **Aviso de índice ausente**, quando há, no rodapé.

## Variantes

Não há variantes. A forma muda com a largura: abaixo de 560 px, cada período vira um [CntRecord](cnt-record.md) com os mesmos dados.

## Estados

| Estado | O que aparece |
|---|---|
| Carregando | Os períodos à vista e esqueletos nos números |
| Falta um número | Um travessão, e o motivo de `note` na linha: "Faltam 2 meses fechados" |
| Índice sem nenhum dado | A coluna some, e o rodapé diz "CDI indisponível agora." Sem o CDI, a diferença também some |
| "Mostrar leitura dos gráficos" ligado | A frase de leitura aparece na tela |
| Valores ocultos | Nada muda: só há percentuais |

## Quando usar e quando não usar

Use para:

- o desempenho de um ativo contra os índices, em períodos fixos.

Não use para:

- a evolução ao longo do tempo: use um gráfico de linha;
- o retorno mês a mês: use `CntReturnsTable`.

## Conteúdo

- Ordene do período mais curto ao mais longo.
- Os retornos vêm em porcento: 12,4, e não 0,124.
- Não há juízo: a tabela mostra a diferença e não recomenda nada.

## Acessibilidade

- **Leitor de tela:** cada linha é lida como uma frase, com todos os números e o motivo da falta.
- **Teclado e toque:** não há controle dentro, e nada recebe foco.
- **Cor:** a diferença tem sinal, e a barra vai para lados opostos.
- **Escala do texto:** com texto maior, a lista de registros aparece mais cedo.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `positive`, `negative`, `borderStrong`, `textSecondary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `labelStrong`, `caption`.

## Código

- Componente: [cnt_period_returns.dart](../../../../lib/core/widgets/cnt_period_returns.dart)
- História: [lens_a_stories.dart](../../../../lib/widgetbook/stories/lens_a_stories.dart)

```dart
CntPeriodReturns(
  name: ticker,
  rows: const [
    CntPeriodReturn(12, pct: 14.2, cdiPct: 11.8, ibovPct: 9.4),
    CntPeriodReturn.sinceFirst(pct: 31.0, cdiPct: 27.5, ibovPct: 22.1),
  ],
)
```

## Relacionados

- [CntDelta](cnt-delta.md): cada variação da tabela.
- [CntReadoutText](cnt-readout-text.md): a frase de leitura.

Conferido em 2027-01-02.
