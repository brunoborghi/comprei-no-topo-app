# Etapa 2 · API, dados e regras de negócio

**Começar por [stage-2-01-contracts](tasks.md).** A proposta é preservar .NET 10, Firestore nomeado, Flutter e a automação existente. Priorizar fontes gratuitas. Nenhum novo custo sem aprovação. O [estudo de dados](dados.md) separa achados de hipóteses e as [decisões por change](execucao.md) indicam onde trabalhar e como validar.

O repositório Flutter contém o OpenSpec desta frente. O repositório irmão comprei-no-topo-api contém o serviço. Quando uma alteração de contrato o afetar, conferir também comprei-no-topo-web e a origem das cópias em openspec/contracts. Não iniciar outro catálogo OpenSpec na API.

## Ordem de execução

A coluna Depende lista as predecessoras diretas para integrar, não a ordem de leitura. A numeração é uma sequência linear válida para uma pessoa. P0 reduz risco de perda, exposição ou operação indevida. P1 cobre fontes e resultados de negócio. P2 depende de bases verificadas. A verificação integrada da 23 começa a acumular evidências na 01.

| Ordem | Prioridade | Change e tarefas | Depende | Origem UX |
| --- | --- | --- | --- | --- |
| 01 | P0 | [Contratos e mapa das leituras](tasks.md) · `stage-2-01-contracts` | — | 1,2,3,4,5 |
| 02 | P0 | [Completude do livro e consistência das posições](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md) · `stage-2-02-portfolio-coverage` | 01 | 1,3,5 |
| 03 | P0 | [Isolamento das consultas de IA e dados privados](../2026-12-29-stage-2-03-private-insights/tasks.md) · `stage-2-03-private-insights` | 01 | 1,4,5 |
| 04 | P0 | [Tentativas de gravação e confirmação recuperável](../2026-12-29-stage-2-04-operations/tasks.md) · `stage-2-04-operations` | 02 | 1,3,5 |
| 05 | P0 | [Backup verificável, reset e restauração](../2026-12-29-stage-2-05-backup-restore/tasks.md) · `stage-2-05-backup-restore` | 02, 04 | 1,3,5 |
| 06 | P0 | [Importação retomável e conflitos explícitos](../2026-12-29-stage-2-06-import-batches/tasks.md) · `stage-2-06-import-batches` | 02, 04 | 1,3,5 |
| 07 | P0 | [Diagnóstico parcial e confirmação administrativa versionada](../2026-12-29-stage-2-07-admin-dividends/tasks.md) · `stage-2-07-admin-dividends` | 01 | 3,4,5 |
| 08 | P0 | [Matriz fiscal e contenção de resultados indevidos](../2026-12-29-stage-2-08-tax-guardrails/tasks.md) · `stage-2-08-tax-guardrails` | 01 | 3,5 |
| 09 | P1 | [Identidade dos instrumentos, origem e unidades](../2026-12-29-stage-2-09-market-identity/tasks.md) · `stage-2-09-market-identity` | 01 | 2,3,4 |
| 10 | P1 | [Séries oficiais, calendários e sincronização incremental](../2026-12-29-stage-2-10-official-series/tasks.md) · `stage-2-10-official-series` | 09 | 2,3 |
| 11 | P1 | [Direito a proventos, moeda e reconciliação](../2026-12-29-stage-2-11-income-events/tasks.md) · `stage-2-11-income-events` | 02, 09, 10 | 1,3 |
| 12 | P1 | [Extrato paginado e totais auditáveis](../2026-12-29-stage-2-12-ledger-queries/tasks.md) · `stage-2-12-ledger-queries` | 02, 11 | 2,3,5 |
| 13 | P1 | [Avaliação por classe e produtos personalizados](../2026-12-29-stage-2-13-asset-pricing/tasks.md) · `stage-2-13-asset-pricing` | 02, 09, 10 | 3 |
| 14 | P1 | [Patrimônio, desempenho e comparação temporal](../2026-12-29-stage-2-14-portfolio-returns/tasks.md) · `stage-2-14-portfolio-returns` | 11, 13 | 3,5 |
| 15 | P1 | [Apuração por exercício e conciliação com informes](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md) · `stage-2-15-tax-reconciliation` | 08, 11, 12, 13 | 3,5 |
| 16 | P1 | [Catálogo de FIIs, busca e paginação estável](../2026-12-29-stage-2-16-market-catalog/tasks.md) · `stage-2-16-market-catalog` | 09 | 2,3,4 |
| 17 | P1 | [Fundamentos, Comparador e indicadores por classe](../2026-12-29-stage-2-17-fundamentals/tasks.md) · `stage-2-17-fundamentals` | 09, 10, 16 | 2,3 |
| 18 | P1 | [Cotações, macroeconomia, Focus, Tesouro e fluxo](../2026-12-29-stage-2-18-market-freshness/tasks.md) · `stage-2-18-market-freshness` | 09, 10 | 2,3,5 |
| 19 | P1 | [Cobertura das notícias e agenda de eventos](../2026-12-29-stage-2-19-news-calendar/tasks.md) · `stage-2-19-news-calendar` | 09, 10 | 2,3,4 |
| 20 | P1 | [Metas, notas, alertas e estado de sincronização](../2026-12-29-stage-2-20-account-targets/tasks.md) · `stage-2-20-account-targets` | 02, 04, 09 | 3,4,5 |
| 21 | P2 | [Risco, correlações e sensibilidade a juros](../2026-12-29-stage-2-21-risk-series/tasks.md) · `stage-2-21-risk-series` | 10, 13, 14 | 3,4 |
| 22 | P2 | [FIRE, renda histórica e hipóteses de projeção](../2026-12-29-stage-2-22-fire-assumptions/tasks.md) · `stage-2-22-fire-assumptions` | 11, 13, 14, 20 | 3,4 |
| 23 | P2 | [Reconciliação integrada, custo e liberação](../2026-12-29-stage-2-23-acceptance/tasks.md) · `stage-2-23-acceptance` | 03, 05, 06, 07, 12, 15, 17, 18, 19, 20, 21, 22 | 1,2,3,4,5 |

## Sequência e condições de avanço

1. **Conter riscos antes de expandir.** Executar 01. Se uma leitura limitada puder provocar perda, bloquear a operação afetada na 02 antes de otimizar. Não disparar reset nem publicação global para demonstrar um problema. Com a 01 disponível, 03, 07 e 08 podem começar independentemente da carteira. A 08 protege a interface desde cedo, enquanto a 15 depende das bases de cálculo.
2. **Escritas seguras.** Após 02 e 04, 05 e 06 podem prosseguir separadamente. A 06 não restaura backup integral. Não habilitar restauração cruzada antes de aprovar a 05. A 07 só pode escrever com autorização administrativa e prévia íntegra.
3. **Dados de mercado.** A 09 organiza identidades. 10 e 16 podem seguir em paralelo técnico. A 10 valida séries antes que alimentem resultados. Se a 09 revelar referências apresentadas como valores reais, ocultar o uso operacional afetado antes de aguardar a entrega completa de 17/18/21.
4. **Conciliação.** 11 e 13 compartilham insumos e podem ser desenvolvidas independentemente. 12 precisa de direitos verificados, 14 precisa de avaliação e fluxos. 15 depende da matriz fiscal 08. Não usar o resumo como oráculo.
5. **Consultas e planejamento.** 17–20 podem avançar assim que suas predecessoras estiverem prontas. 21 depende do histórico alinhado. 22 usa metas confirmadas, sem autorização implícita para persistir cenários. 23 verifica também dependências transitivas, reversão e custo.
6. **Parada.** Divergência fiscal não explicada, perda de lançamento, sucesso falso, vazamento, histórico truncado em operação integral ou nova despesa suspendem a liberação da operação afetada. Documentar o caso sem dados pessoais. Não declarar toda a frente homologada enquanto restarem validações externas.

## Rastreabilidade das fases

| Origem | O que continua | Changes |
| --- | --- | --- |
| [Fase 1](../2026-12-29-ux-phase-1-transaction-integrity/evidencias.md) | Timeout sem recibo, rascunho após reinício, duplicidade, confirmação real e recuperação de arquivos | 02, 04–06, 12, 23 |
| [Fase 2](../2026-12-23-ux-phase-2-design-system/homologacao.md) | Falha versus vazio, skeletons, atualização com dado anterior, limpeza rápida e indicadores ausentes | 09, 12, 16–19, 23 |
| [Fase 3](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-consolidada.md) | Conta e reset 02/05/20, importação 04/06, fontes 07/10, IR 08/15, renda 11/12, ativos 13, visão 14, mercado 16–19, risco 20/21, FIRE 22 | 01–23 |
| [Fase 4](../2026-12-29-ux-phase-4-navigation/homologacao.md) | Destinos autorizados, cache privado, distinção posição/mercado, calendário e preferências | 03, 07, 09, 16, 19, 20, 23 |
| [Fase 5](../2026-12-29-ux-phase-5-accessibility-quality/homologacao.md) | Privacidade inclusive em conteúdo auxiliar e exportado, bloqueio durante escrita, retorno de foco, falha recuperável | 03–06, 12, 15, 23 |
| [Homologação externa](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md) | Preservar H3.2.3, H3.3.1, H3.3.7, H3.4.1 e H4.2.1, H4.3.1, H4.3.2, H4.3.3. Pesquisa, aparelhos, leitores nativos e macOS não se encerram por testes de API | 23 registra o estado, sem duplicar o aceite |

### Trabalho anterior que não deve ser refeito

- [Pipeline oficial, item 4.2](../2026-12-29-official-market-data-b3-bcb-pipeline/tasks.md). Revisar na 10, conciliar na 11 e homologar na 23. Não agendar segunda coleta.
- [BFF por classe, item 6.2](../2026-12-29-bff-asset-class-contracts-and-valuation-engines/tasks.md). Reutilizar perfis na 13 e conferir dados por classe na 17.
- [Motor TWR, item 5.2](../2026-12-29-portfolio-profitability-twr-engine/tasks.md). Reusar engine na 14. Comparar com casos independentes, sem considerar concordância com outro aplicativo como prova.
- [Diagnóstico administrativo, item 2.3f](../2026-12-29-ux-phase-3-core-journeys/tasks.md). A 07 exige leitura e prévia após resolver o timeout. Escrita global continua isolada.

## Protocolo

Cada chat deve ler o [mapa técnico](execucao.md), localizar a linha pelo número e consultar o proposal, o design, o delta e as tarefas da change. Manter as fontes canônicas e os contratos derivados consistentes. Não editar contratos gerados sem confirmar a direção da geração. Atualizar testes, fixtures, mocks e clientes antes de promover uma quebra. Registrar quando uma mudança é documental e um teste de runtime não se aplica.

1. Identificar revisões e alterações locais dos repositórios envolvidos. Usar fixtures sintéticas por padrão, relógio fixo e provedores simulados. Não versionar chaves, amostras da carteira ou logs pessoais. Para integração real, registrar autorização, escopo e data. Não fazer reset, importação, reconciliação persistente ou confirmação global na conta do usuário para validar estas changes.
2. Registrar o caso falho, o oráculo independente e a tolerância por unidade. Valores monetários finais devem coincidir na precisão homologada. Para índices, documentar método, retorno percentual ou fração e margem antes do teste. Conferir idempotência, concorrência, troca de proprietário e autorização da rota. Campos desconhecidos devem ser compatíveis com o cliente anterior.
3. No diretório da API executar `dotnet build CompreiNoTopo.sln` e `dotnet test CompreiNoTopo.sln`. No app executar `flutter analyze --no-pub` e `flutter test --no-pub --dart-define=PHASE2_LIMITS=true`. Executar a suíte do web se o consumidor for afetado. No app rodar a validação strict da change. Separar falhas preexistentes de regressões.
4. Para mudança visível, conferir Web autenticada em 390 × 844 e 1200 × 900 nos temas Papel quente e Grafite sóbrio. Acrescentar 360 e 1440 para primeiro registro, valores, busca e retorno. Verificar espera, vazio real, parcial, falha, recuperação, dados anteriores, máscara, teclado e retorno. Documentar diferenças entre simulação, navegador e aparelho.
5. Anexar evidencias.md com versão, dados sintéticos, esperado, observado, testes, diferenças, custo, reversão ensaiada e pendências. Marcar apenas tarefas comprovadas. Manter aprovação de despesa, validação fiscal e homologação de aparelho como decisões externas.

## Instrução para outro chat

> Execute somente a change stage-2-01-contracts no OpenSpec de comprei-no-topo-app. Leia primeiro plano.md, dados.md e execucao.md da etapa 2. Considere os repositórios irmãos indicados, confira as dependências antes de integrar e atualize as tarefas e evidências. Não execute a change seguinte, não use dados pessoais nem autorize despesas.

Nas próximas execuções substituir o identificador pelo da linha escolhida. As numerações 01–23 desta etapa são independentes das fases de UX.

## Continuidade após a versão K

Por decisão do usuário, o [aceite financeiro da 14](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md) fica adiado. A próxima execução é a [15 — apuração por exercício e conciliação com informes](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md), com dependências 08, 11, 12 e 13. Seguir a ordem das demais changes. O adiamento não autoriza publicar o consolidado sem cobertura nem utilizar estimativas gerenciais no IRPF.
