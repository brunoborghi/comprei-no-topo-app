# Achados da onda 16, frente B (documentos e especificação)

30/12/2026. Só documentos: nenhum arquivo de código, teste ou imagem mudou.

## Divergências entre decisão e código

| Decisão | O que o código faz | O que ficou na especificação ou nos documentos |
| :--- | :--- | :--- |
| RI-18, ações das notas num rodapé. **Fechado na onda 16, frente G: ver `onda-16-g.md`, item 3** | "Redefinir notas para 5", "Cancelar edição" e "Salvar notas" continuam no cabeçalho do card. O rodapé preso existe e é usado só pelas metas | O cenário "Edição de notas no mobile" descreve o cabeçalho, com os nomes de hoje |
| V-01, "A receber" em tudo | Vale nos cartões, filtros, pagadores e Extrato de Proventos. `cnt_analytical_charts.dart`, `cnt_badge.dart`, `cnt_dividend_ladder.dart`, `cnt_heat_grid.dart`, `cnt_month_strip.dart` e `cnt_chart_parts.dart` dizem "Previsto" ou "Anunciado". A Visão geral diz "Já anunciados" e "Total anunciado a receber", e a Independência, "Anunciado a receber" | Os requisitos de `dividends-and-ledger` citam só cartões, ranking, detalhes e Extrato. Nada diz que os gráficos usam o termo. **Fechado em [16-f](onda-16-f.md): o código e o requisito dizem "A receber".** |
| V-02, "Desvio da meta" | As telas usam. O título padrão de `CntDriftChart` diz "Distância da meta por classe", e a coluna da tabela, "Diferença" | Anotado em `graficos.md` 4.3 e em `pendencias.md`. **Fechado em [16-f](onda-16-f.md).** |
| Cenário "Preço na lista da carteira" desta mudança, com todos os preços do mesmo tamanho. **Fechado na onda 16, frente G: ver `onda-16-g.md`, item 1** | `CntQuoteTile` ainda reduz o preço longo (ME-09) | O cenário não mudou e segue sem cumprir por inteiro. Falta corrigir o componente ou rever o cenário antes de arquivar |
| R-03, "neste aparelho" | A conta mudou. Arquivos ainda diz "neste dispositivo", em `plan_statement_sheet.dart` e `smart_import_tab.dart` | `pendencias.md`. A resposta cita só a conta. **Fechado em [16-f](onda-16-f.md).** |
| R-10 e a regra "percentuais continuam visíveis". **Fechado na onda 16, frente G: ver `onda-16-g.md`, item 2** | Em Pendências, o histórico de rentabilidade some inteiro com valores ocultos | `pendencias.md`. Nenhuma decisão trata do caso |

## Escolhas sem decisão escrita

- **R-04 na especificação.** O requisito das boas-vindas desta mudança dizia que elas aparecem prontas com movimento reduzido. Passou a dizer que não aparecem, como R-04 decidiu e o código faz.
- **Pulso do esqueleto.** O requisito da Visão geral mandava interromper o pulso depois de 4,8 segundos. O código não interrompe, e `componentes.md` já dizia que esse ciclo saiu. A frase saiu do requisito.
- **"Estimado indisponível".** O resumo anual de Proventos não mostra esse rótulo, e ele saiu do cenário "Comparação anual sem soma de provisões". O estimado continua no cenário "Conferência de proventos", porque "Proventos de stocks" traz os brutos estimados.
- **Raio-X por perfil.** O requisito de `displayProfile` entra em E-04 pelas abas antigas. Os nomes dos campos de cada perfil foram acertados junto, pelo que a tela mostra.
- **Títulos dos cenários.** `openspec validate` exige manter o título de cada cenário existente. Por isso "Taxa de referência visível" e "Anunciado de dezembro separado do recebido" ficaram com o nome antigo e o conteúdo novo.
- **Exceções além das pedidas.** `padroes.md` 1.5 inclui também M-06, porque a roda que não amplia difere do comum em gráfico de preço.

## Para outras frentes

- `portfolio-user-experience` ainda usa "anunciado" em dois requisitos. V-01 aprova só `dividends-and-ledger`, e o texto não mudou.
- `tokens.md` e `componentes.md` já descrevem o fim de `contentMax` e de `fill`. Dependem da frente A: os dois ramos precisam entrar juntos.
- `catalog_fixtures.dart` ainda diz "Simulador FIRE". No catálogo, "Entrada" (`widgetbook/main.dart`) repete as histórias "Entrada e acesso" e "Conta".
