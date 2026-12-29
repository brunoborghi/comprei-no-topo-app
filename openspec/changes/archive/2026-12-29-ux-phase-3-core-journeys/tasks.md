## 1. Preparação

- [x] 1.1 Ler AGENTS.md, proposta, design, deltas e referências da fase. Conferir contratos e testes existentes. Registrar estado inicial e cenários já atendidos com evidência.

## 2. Execução da fase 3

- [x] 2.1 Prototipar e homologar por ordem Visão Geral, primeiro acesso, Meus Ativos, abas de Explorar e detalhes. Testar retorno, lançamento contextual e privacidade.
- [x] 2.2 Conferir Proventos, Extrato, lançamentos e importação/exportação com arquivos sintéticos e cancelamento. [Matriz e recuperação de erros](lancamentos-arquivos.md).
- [ ] 2.3 Revisar Notícias, Calendário, Risco, Metas, FIRE, IR e estados de conta. Validar horizonte e linguagem com usuários e encaminhar destinos globais à fase 4.
- [x] 2.3a Revisar as cinco abas de Notícias e Calendário, detalhes, skeletons, recuperação e limites de dados. [Matriz autenticada e gaps](noticias-calendario.md).
- [x] 2.3b Revisar Risco e Metas, edição por classe, notas, cenários, gráficos e skeletons. [Matriz autenticada e gaps de API](risco-metas.md).
- [x] 2.3c Revisar configurações, projeções, premissas, gráfico e skeleton do FIRE. [Matriz autenticada e gaps](simulador-fire.md).
- [x] 2.3d Revisar Imposto de Renda, memória mensal, declaração anual, CSV, privacidade e carregamento. [Matriz autenticada e gaps](imposto-de-renda.md).
- [x] 2.3e Revisar estados de conta, preferências, gestão da carteira e administração global. [Matriz, limites da validação e gaps](conta-administracao.md).

- [x] 2.1a Visão Geral — retirar séries locais inventadas, indicar base e cobertura e testar ausência e lacunas. Ver [primeira entrega](visao-geral.md).

- [x] 2.1b Visão Geral — revisar indicadores, série mensal, risco e simulação de metas. [Validação autenticada](visao-geral.md) em quatro configurações.

- [x] 2.1c Primeiro acesso e Meus Ativos — guia autenticado, estados de leitura, filtro vazio, retorno e lançamento contextual. [Evidência e limites](primeiro-acesso-e-ativos.md).
- [x] 2.1d Carregamento — substituir CntListSkeleton, publicar Visão Geral no Widgetbook e verificar atraso e falha.

- [x] 2.1e Explorar Ativos — revisar as quatro abas e o Raio-X em sessão autenticada. [Roteiro e limites](explorar-ativos.md).
- [x] 2.1f Explorar Ativos — integrar skeletons oficiais e testar recuperação e confirmação dos alertas.

- [x] 2.1g Corrigir paginação dos FIIs e cobertura do Comparador no Flutter e revalidar os quatro cenários autenticados.

- [x] 2.2a Revisar as três abas de Proventos e Extrato, painéis, filtros, skeletons e recuperação. [Validação autenticada](proventos-extrato.md).

## 3. Pendências do plano original

- [ ] 3.1 Origem 2.1 Design — prototipar 04 a 07 em 360 e 1440 px nos dois temas e executar primeira rodada do roteiro.
- [x] 3.2 Origem 2.2 Engenharia — ajustar vazio, revisão de arquivo e retorno ao primeiro registro. [Matriz de validação e limites](primeiro-registro-e-busca.md).
- [x] 3.3 Origem 2.3 Engenharia — alinhar gráfico, cobertura, atualização e edição de metas aos cenários.
- [x] 3.4 Origem 2.4 Engenharia e QA — conferir proventos por mês e base, busca com destinos distintos e restauração de filtros. [Matriz de validação e limites](primeiro-registro-e-busca.md).
- [x] 3.5 Origem 4.2 Design — confrontar V01 e V02 com protótipos em 390 e 1440 px, incluindo valores ausentes e sinais opostos.
- [x] 3.6 Origem 4.3 Engenharia — verificar V03 com zero, fração pequena, limite e excesso. Investigar status e arredondamento com dados sintéticos, sem alterar cálculo fiscal por inferência visual.
- [ ] 3.7 Origem 5.7 P1 · V01–V06 — corrigir cortes, manter bases e unidades, testar retorno, máscara, teclado aberto e lançamentos contextuais.
- [x] 3.8 Origem 5.8 P1 · V07–V08 — priorizar métricas disponíveis, distinguir espera e zero, documentar timestamps e testar gesto de escala.
- [x] 3.9 Origem 5.9 P1 · V11–V12 — identificar cenários e escopos, testar cancelamento de ação global somente em ambiente isolado.

## 4. Aceite e continuidade

[Critérios, evidências, bloqueios e roteiro de validação](aceite-fase-3.md)

- [ ] 4.1 Executar a matriz de design.md e as regressões dos cenários de specs/. Rodar flutter analyze e flutter test nas suítes afetadas. Documentar falhas preexistentes separadamente.
- [x] 4.2 Registrar evidências anonimizadas nesta pasta e atualizar o comparativo e o piloto quando aplicável. Sincronizar apenas os itens de origem comprovados. Deixar impedimentos em aberto e justificar itens não aplicáveis.
- [x] 4.3 Executar `openspec validate ux-phase-3-core-journeys --strict` e revisar o diff antes de encerrar.

## Depois das cinco fases

[Mapa consolidado de contratos, regras e critérios de saída](etapa-2-api-consolidada.md)

- [ ] 2.3f Revalidar diagnóstico e prévia com resposta real de fontes após resolver os timeouts da API. A confirmação de escrita requer ambiente isolado.

- [ ] Etapa 2 — [API de catálogo e fundamentos](etapa-2-api-mercado.md).
- [ ] Etapa 2 — [API e dados de Proventos e Extrato](etapa-2-api-proventos.md).
- [ ] Etapa 2 — [Conta, recálculo, recuperação de backup, fontes e alterações administrativas](conta-administracao.md#etapa-2--api-e-dados).
- [ ] Etapa 2 — [Homologar regras fiscais por produto, inclusive renda fixa e CDB](imposto-de-renda.md).

## Continuidade

Os itens 2.3, 3.1, 3.7 e 4.1 continuam sem homologação e passam à [fila final da frente](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md). A fase 4 está liberada.
