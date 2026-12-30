# Achados da onda 2 (Visão geral e Pendências)

## Escolhas desta onda

- **Primeiro bloco ao lado da coluna lateral.** Com o painel de mercado, a coluna lateral é bem mais alta que o gráfico principal. Se todos os blocos fossem para `after`, sobraria um vão embaixo do gráfico. Por isso o primeiro bloco de cada visão fica no `body` e os outros oito vão para `after`. A ordem de leitura não muda. Abaixo de 1200 a ordem é a de antes.
- **Pares (M-12).** Dois gráficos vizinhos dividem a linha quando cada um tem 720 de área. Como o primeiro bloco já está ao lado da coluna lateral, os pares são: em Fundamentos, rentabilidade com risco e retorno, e rentabilidade mensal com atribuição; em Técnica, rentabilidade mensal com risco e retorno. Em Técnica, a atribuição fica sozinha, porque o bloco seguinte (alocação) já é um par de cards.
- **Valor e indicadores na mesma linha (G-02).** Em 1440 os indicadores ficam com menos largura e usam o rótulo curto que `CntTerm` já tem ("Investido", "Proj. 12m", "YoC"). Em 1920 volta o nome completo. O seletor de visão fica abaixo do valor.
- **Valores ocultos (G-04).** Pendências mostra ativo, tipo, data e contagem, que não são valores. O histórico de rentabilidade, dentro dela, usa o estado de oculto que a tabela já tinha.
- **VG-14** não mudou: o botão violeta do primeiro cartão segue a G-07.
- **VG-22:** `CntAssetCell` não recebe setor nem peso. Ficou `CntRecord`, com `CntSize.logoMd`.

## Fora dos arquivos da onda

| Item | Onde | O que falta |
|---|---|---|
| VG-17 | `lib/shared/portfolio/portfolio_read_status.dart` e o estado da carteira | O estado não diz se a falha foi de conexão. As telas avisam por `CntOfflineNotice`, mas o aviso de falha não traz a causa |
| VG-15 | `lib/shared/portfolio/portfolio_read_status.dart` | `PortfolioReadFailure` não aceita tamanho. Pendências usa `CntLoadFailure` direto na falha sem dado |
| VG-16 | mesma peça | Meus ativos, Extrato e Travessia ainda não passam a hora do dado antigo |
| VG-21 | `lib/core/widgets/cnt_empty_portfolio_state.dart` | As opções do vazio são montadas à mão, sem `CntLinkCard` |
| VG-25 | `lib/core/widgets/charts/cnt_summit_chart.dart` | "Distância do topo" não é um `CntTerm` com ajuda. O texto precisa de aprovação |
| VG-28 | `lib/shared/portfolio/portfolio_filters.dart` | Espaços escritos no código |
| Faixa de `CntReturnsTable` | `lib/core/widgets/cnt_returns_table.dart` | A faixa interna não tem largura máxima. Com dois itens, eles se afastam em telas largas |
| Novo topo | `CntVoice.newSummit` | Título e apoio vêm num texto só. A tela separa no primeiro ponto. O melhor é `CntVoice` entregar os dois |
| Valor ao lado da faixa | `overview_sections.dart` | Outra tela com a mesma composição deveria usar um componente. Hoje só esta usa |
| Cards em par | `CntFlowGrid` | Os dois cards têm a mesma altura. Quando um gráfico é mais baixo, sobra espaço embaixo dele |
