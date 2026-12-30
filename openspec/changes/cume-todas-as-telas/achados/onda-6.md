# Achados, Onda 6 (Proventos e Extrato)

## Aberto

| Item | Por quê | O que falta |
| :--- | :--- | :--- |
| PE-13, hora do dado antigo | O estado da carteira só guarda `lastQuotesUpdatedAt`, que é a hora das cotações. Usá-la diria uma hora errada para a carteira e os proventos | `PortfolioView` guardar a hora da última leitura da carteira, e `PortfolioReadFailure` passar `staleSince` |
| Lista fechada de Origem e Situação (D6) | O contrato declara texto livre | A API publicar os valores. Hoje os dois campos têm um exemplo |
| Mês preso ao topo no Extrato (D9) | A recomendação é não prender agora | `CntPagedList` aceitar grupos |

## Fora do alcance desta onda

- **"Anunciado" e "Previsto" no núcleo (V-01).** Os gráficos de proventos e a grade ainda usam os nomes antigos: `lib/core/widgets/cnt_analytical_charts.dart`, `cnt_badge.dart`, `cnt_dividend_ladder.dart` e `cnt_heat_grid.dart` (legenda e leitura falada). Na mesma tela, a barra diz "Previsto" e os cartões dizem "A receber". Precisa de uma tarefa no núcleo, com imagens novas.
- **`MODIFIED` de V-01** em `dividends-and-ledger`: fica com 16.6. A especificação vigente ainda pede "Anunciado".
- **`LedgerDateRange`** não é mais usado pela tela. O arquivo ficou porque o catálogo (`lib/widgetbook/analysis_preview.dart`) e `test/core/widgets/filter_controls_test.dart` ainda o usam. Pode sair com os dois.
- **Limite de 460 da busca.** `CntFilterBar` o tem escrito dentro do componente. O Extrato e o Mapa repetem o número em `statementSearchBox`. Uma constante pública no núcleo resolve os dois.
- **Meses de três letras.** `CntFormat` não publica a lista. `IncomeHeatmap.months` a deriva de `CntFormat.month`.
- **Valor principal e faixa na mesma linha.** O arranjo se repete em mais de uma tela e no exemplo do catálogo. Candidato a componente.
- **`AssetClass.label` no filtro de Classe do histórico.** A consulta recebe o nome da classe, como a pessoa digitava antes. O contrato não lista os valores aceitos.

## Decisões tomadas

- **Refluxo.** Mede a área útil, sem faixa nova (G-01). Valor e indicadores ficam lado a lado a partir de 960, a mesma medida do exemplo do catálogo. A divisão 6 + 6 e 4 + 8 começa quando oito colunas ainda guardam a tabela de pagadores completa. Entre 1040 e esse ponto, vale o 8 + 4 de antes. Resumo e "A receber" do Extrato dividem a linha a partir de 1200, quando há realizados: sem eles, a lista do que falta receber é o conteúdo da tela.
- **"Frequência e média" ao lado da grade** fica sempre aberta, porque fechada deixaria um vão. Abaixo de 1400 de área, continua recolhível.
- **Rosca com a lista ao lado (PE-05).** Mantive a lista da tela em vez de `showList`: ela filtra os pagadores, e a do componente junta as classes pequenas em "Outros", que não filtra.
- **Proventos por classe e pagadores com mesma altura.** Em área larga, o card da rosca acompanha a altura da lista e sobra espaço embaixo.
- **Valor unitário.** A coluna usa as mesmas casas em todas as linhas, de duas a seis, com os zeros finais apagados pelo próprio `CntAmount`.
- **`CntDelta` no histórico.** A consulta não traz variação. O componente segue só no valor principal da Análise.

## Medição

29/12/2026, em 2560 por 900, tema escuro, com o roteiro de 1.14 restrito às três vistas e outras portas. Três execuções, numa máquina que rodava os testes de outras ondas ao mesmo tempo.

| Tela | Batida mediana | Trabalho p95 | Maior quadro | Batidas perdidas |
|---|---|---|---|---|
| Proventos, Análise | 16,7 ms | 9,7 · 7,4 · 7,6 ms | 16,3 · 14,5 · 14,5 ms | 1 · 1 · 0 |
| Proventos, Mapa anual | 16,7 ms | 2,6 · 2,7 · 2,7 ms | 2,9 · 2,9 · 3,8 ms | 1 · 0 · 0 |
| Extrato | 16,7 ms | 5,8 · 6,0 · 6,1 ms | 12,4 · 10,8 · 7,3 ms | 0 · 0 · 0 |

- **Em 2560, o maior quadro de Proventos caiu de 36 a 38 ms para 14 a 16 ms.** Causa provável, não verificada: a página ficou mais curta e monta mais blocos já na abertura. O tempo da abertura não foi medido.
- Em 1440 não medi. `docs/design-system/pendencias.md` continua valendo para essa largura.
