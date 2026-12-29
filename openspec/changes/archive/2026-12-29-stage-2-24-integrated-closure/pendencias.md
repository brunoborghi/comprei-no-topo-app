# Inventário inicial · 24/12/2026

76 itens abertos em checklists. A contagem inclui subtarefas e critérios compartilhados. Não equivale ao número de defeitos. Preservar esta fotografia e registrar decisões em [evidencias.md](evidencias.md). Consultar também os critérios adicionais de cada produto na [matriz da 23](../2026-12-29-stage-2-23-acceptance/matriz.md), inclusive onde consta Revalidar.

## Changes 01–22 e 14a–e · 39 itens

| Origem | Critério |
|---|---|
| [05 · 3.4](../2026-12-29-stage-2-05-backup-restore/tasks.md#L26) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar manifesto de backup e relatório de restauração. |
| [06 · 3.4](../2026-12-29-stage-2-06-import-batches/tasks.md#L26) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar relatório de conflito por linha e recibos por lote. |
| [07 · 2.3](../2026-12-29-stage-2-07-admin-dividends/tasks.md#L14) | Testar cancelamento e resposta tardia, duas prévias concorrentes, expiração, troca de perfil e replay. Registrar auditoria mínima, preservar eventos fora da janela e validar 249/250/251. Repetir leitura e prévia com fontes autorizadas, escrita só em ambiente isolado. |
| [07 · 3.4](../2026-12-29-stage-2-07-admin-dividends/tasks.md#L22) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar diagnóstico por provedor, diff e recibo da prévia. |
| [08 · 1.2](../2026-12-29-stage-2-08-tax-guardrails/tasks.md#L8) | Reproduzir com dois CDBs com mesmo emissor, contratos distintos, um vencido e um com resgate parcial. Registrar o comportamento inicial ou demonstrar que uma proteção já existe. |
| [08 · 2.1](../2026-12-29-stage-2-08-tax-guardrails/tasks.md#L12) | Inventariar regras reais e premissas no app e no contrato. Montar tabela por ano-calendário, exercício, produto, modalidade, tipo de rendimento e situação, com fonte oficial, versão e revisor fiscal. Separar simulação, comprovante e dado insuficiente. |
| [08 · 2.2](../2026-12-29-stage-2-08-tax-guardrails/tasks.md#L13) | Congelar informes sintéticos de CDB, RDB, LCI, LCA, debênture e Tesouro com resgate parcial, vencimento, múltiplos títulos e posição encerrada. Conferir o mesmo resultado na tela, cópia, detalhe e CSV. Preservar quantidades internas para cálculo. |
| [08 · 3.4](../2026-12-29-stage-2-08-tax-guardrails/tasks.md#L22) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar matriz fiscal por exercício e arquivos esperados. |
| [08 · 3.5](../2026-12-29-stage-2-08-tax-guardrails/tasks.md#L23) | Ensaiar a reversão. Manter as salvaguardas já entregues. Desativar somente resultados sem fundamento verificado e reter as versões anteriores de regras. |
| [09 · 3.4](../2026-12-29-stage-2-09-market-identity/tasks.md#L22) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar dicionário de dados e tabela de aliases. |
| [09 · 3.5](../2026-12-29-stage-2-09-market-identity/tasks.md#L23) | Ensaiar a reversão. Publicar identificadores adicionais e comparar endereçamento antigo e novo. Voltar ao leitor anterior mantendo mapeamento e quarentena de colisões. |
| [10 · 2.2](../2026-12-29-stage-2-10-official-series/tasks.md#L13) | Substituir a dependência de amostra silenciosa por universo autorizado, deduplicado e paginado sem publicar vínculos de usuários. Ingerir por fonte e intervalo, registrar marca de progresso, revisar janela recente, tratar correção retroativa e invalidar apenas dependentes. |
| [10 · 3.4](../2026-12-29-stage-2-10-official-series/tasks.md#L22) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar manifesto de ingestão e relatório de comparação. |
| [10 · 3.5](../2026-12-29-stage-2-10-official-series/tasks.md#L23) | Ensaiar a reversão. Desligar publicação da nova geração e manter o agendador existente sem duplicar jobs. Bloquear gastos adicionais não aprovados. |
| [11 · 2.2](../2026-12-29-stage-2-11-income-events/tasks.md#L13) | Entregar unitário, quantidade de direito, bruto, retenção, outros descontos, líquido, moeda nativa, taxa aplicada, fonte e data. Conferir TotalBrl manual e evitar câmbio duplo. Impedir que taxa ausente vire 1 ou 5,72 observado. Preservar overrides auditáveis. |
| [11 · 2.3](../2026-12-29-stage-2-11-income-events/tasks.md#L14) | Homologar JCP e dividendo no mesmo dia, parcelas, FII, renda internacional, venda posterior, retificação e duplicidade manual. Conciliar por competência e caixa. Fixar janela comum de 12 meses com fuso, limites, ano bissexto e período de cobertura. Separar previsão por metodologia. |
| [11 · 3.4](../2026-12-29-stage-2-11-income-events/tasks.md#L22) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar livro de direitos e conciliação por parcela. |
| [11 · 3.5](../2026-12-29-stage-2-11-income-events/tasks.md#L23) | Ensaiar a reversão. Comparar por evento em paralelo, mantendo lançamentos manuais intactos. Desligar a leitura nova sem apagar vínculos e não reativar bruto sem cobertura. |
| [12 · 2.3](../2026-12-29-stage-2-12-ledger-queries/tasks.md#L16) | Comparar 499/500/501, 60/61 ativos, 2 mil e 20 mil linhas, datas empatadas, atualização entre páginas, busca rápida e mudança de ano. Conferir Análise, Extrato, Mapa anual, exportação e explicação de lacuna versus mês sem pagamentos. |
| [12 · 3.4](../2026-12-29-stage-2-12-ledger-queries/tasks.md#L24) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar exemplos de cursor e reconciliação de totais. |
| [13 · 2.3](../2026-12-29-stage-2-13-asset-pricing/tasks.md#L16) | Criar casos independentes de planilha sintética para juros, aportes, taxas, resgate parcial e câmbio. Incluir posição com saldo manual legítimo, PU faltante e preço zero. Comparar Visão Geral, Raio-X e Outros Ativos após reconcile sem substituir saldo manual por curva indevida. |
| [13 · 3.4](../2026-12-29-stage-2-13-asset-pricing/tasks.md#L24) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar memória de cálculo por produto e displayProfile. |
| [14 · 3.4](../2026-12-29-stage-2-14-portfolio-returns/tasks.md#L32) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar série de referência e relatório de diferenças por ponto. |
| [14 · 3.4.2](../2026-12-29-stage-2-14-portfolio-returns/tasks.md#L34) | Homologar atualização remota recorrente, publicação operacional e custos. |
| [14 · 3.4.3](../2026-12-29-stage-2-14-portfolio-returns/tasks.md#L35) | [Aceite financeiro](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md) com intervalos comprovados e diferenças documentadas por escopo. |
| [14a · 1.3](../2026-12-29-stage-2-14a-market-data-pipeline/tasks.md#L5) | Homologar recorrência remota e reversão na infraestrutura definitiva. |
| [14b · 1.3](../2026-12-29-stage-2-14b-dividend-coverage/tasks.md#L5) | Comprovar integralidade financeira com documentação independente. |
| [14d · 1.3](../2026-12-29-stage-2-14d-international-income/tasks.md#L5) | Validar câmbio, posição e tributação com casos sintéticos e documentos independentes. |
| [14e · 1.2](../2026-12-29-stage-2-14e-financial-acceptance/tasks.md#L4) | Conferir as quatro baixas em três RDBs e os 82 meses com documentação independente. |
| [14e · 1.3](../2026-12-29-stage-2-14e-financial-acceptance/tasks.md#L5) | Validar API e interfaces autenticadas nos dois temas, custos, reversão e aceite por janela. |
| [15 · 2.3](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md#L16) | Homologar com informes sintéticos independentes de ações, FIIs, ETFs, BDRs, previdência, renda fixa, exterior e cripto. Reconciliar saldos inicial e final, resumo, memória, cópia e CSV. Verificar máscara e impedir atribuir formato oficial ao CSV sem validação. |
| [15 · 3.4](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md#L24) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar memória de apuração, informes sintéticos e CSV esperado. |
| [16 · 3.4](../2026-12-29-stage-2-16-market-catalog/tasks.md#L24) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar instantâneo de catálogo e sequência de páginas esperadas. |
| [17 · 3.4](../2026-12-29-stage-2-17-fundamentals/tasks.md#L24) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar dicionário de indicadores e comparação entre consumidores. |
| [18 · 3.4](../2026-12-29-stage-2-18-market-freshness/tasks.md#L26) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar matriz de atualização, frequência e proveniência. |
| [19 · 3.4](../2026-12-29-stage-2-19-news-calendar/tasks.md#L26) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar contrato de janela e cenários de continuidade. |
| [20 · 3.4](../2026-12-29-stage-2-20-account-targets/tasks.md#L26) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar tabela de precisão e histórico de versões por campo. |
| [21 · 3.4](../2026-12-29-stage-2-21-risk-series/tasks.md#L24) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar matriz de amostras e memória por indicador. |
| [22 · 3.4](../2026-12-29-stage-2-22-fire-assumptions/tasks.md#L24) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar memória dos cenários e registro de decisão de persistência. |

## Change 23 · quatro itens parciais ou sem execução

A [recuperação de 20 mil](../2026-12-29-stage-2-23-acceptance/segmentos.md) passou localmente. As pendências de continuidade, memória, retenção e descarte são tratadas nas seções 2 e 3 do [roteiro](tasks.md).

| Origem | Critério |
|---|---|
| [23 · 2.2](../2026-12-29-stage-2-23-acceptance/tasks.md) | Executar matriz de reconciliação API, projeção, Flutter, CSV e backup. Comparar documentos lidos, chamadas, bytes, duração, taxa de cache e custo contra 01. Investigar diferenças além da tolerância por campo. Medir tempo para restaurar geração anterior. |
| [23 · 2.3](../2026-12-29-stage-2-23-acceptance/tasks.md) | Repetir fluxos autenticados a 390 e 1200, 360 e 1440 nos dois temas, convidado, perfil comum e administrativo autorizado. Testar máscara, skeletons, falha, foco e retorno. Relacionar pendências das fases anteriores sem confundir testes de aparelho com Web. |
| [23 · 3.4](../2026-12-29-stage-2-23-acceptance/tasks.md) | Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar relatório de aceite por versão e manual de reversão. |
| [23 · 3.5](../2026-12-29-stage-2-23-acceptance/tasks.md) | Ensaiar a reversão. Exercitar rollback por domínio e preservar recibos, versões e auditoria. Arquivar apenas changes com evidência específica e registrar pendências externas. |

## UX · 33 itens

Fase 1 com cinco, fase 2 arquivada sem caixas abertas, fase 3 com nove, fase 4 com quatro e fase 5 com quinze.

| Origem | Critério |
|---|---|
| [UX 1 · 2.2](../2026-12-29-ux-phase-1-transaction-integrity/tasks.md#L8) | Cobrir contratos V10 em dados congelados e reproduzir V15 via busca e abertura direta antes de editar o seletor. |
| [UX 1 · 3.5](../2026-12-29-ux-phase-1-transaction-integrity/tasks.md#L16) | Origem 4.4 QA — validar V04 com quantidade vazia, atalho explícito, cancelamento, falha e confirmação em ambiente isolado. |
| [UX 1 · 3.6](../2026-12-29-ux-phase-1-transaction-integrity/tasks.md#L17) | Origem 5.5 P0 · V15 — reproduzir em build publicado equivalente, capturar erro sem dados pessoais e cobrir abertura, troca de abas, redimensionamento e falha recuperável. |
| [UX 1 · 3.8](../2026-12-29-ux-phase-1-transaction-integrity/tasks.md#L19) | Origem 6.4 DS05–06 — validar tentativa única, montagem e recuperação de painéis, teclado virtual e foco em registro e arquivos. |
| [UX 1 · 4.1](../2026-12-29-ux-phase-1-transaction-integrity/tasks.md#L23) | Executar a matriz de design.md e as regressões dos cenários de specs/. Rodar flutter analyze e flutter test nas suítes afetadas. Documentar falhas preexistentes separadamente. |
| [UX 3 · 2.3](../2026-12-29-ux-phase-3-core-journeys/tasks.md#L9) | Revisar Notícias, Calendário, Risco, Metas, FIRE, IR e estados de conta. Validar horizonte e linguagem com usuários e encaminhar destinos globais à fase 4. |
| [UX 3 · 3.1](../2026-12-29-ux-phase-3-core-journeys/tasks.md#L32) | Origem 2.1 Design — prototipar 04 a 07 em 360 e 1440 px nos dois temas e executar primeira rodada do roteiro. |
| [UX 3 · 3.7](../2026-12-29-ux-phase-3-core-journeys/tasks.md#L38) | Origem 5.7 P1 · V01–V06 — corrigir cortes, manter bases e unidades, testar retorno, máscara, teclado aberto e lançamentos contextuais. |
| [UX 3 · 4.1](../2026-12-29-ux-phase-3-core-journeys/tasks.md#L46) | Executar a matriz de design.md e as regressões dos cenários de specs/. Rodar flutter analyze e flutter test nas suítes afetadas. Documentar falhas preexistentes separadamente. |
| [UX 3 · 2.3f](../2026-12-29-ux-phase-3-core-journeys/tasks.md#L54) | Revalidar diagnóstico e prévia com resposta real de fontes após resolver os timeouts da API. A confirmação de escrita requer ambiente isolado. |
| [UX 3 · Etapa](../2026-12-29-ux-phase-3-core-journeys/tasks.md#L56) | 2 — [API de catálogo e fundamentos]. |
| [UX 3 · Etapa](../2026-12-29-ux-phase-3-core-journeys/tasks.md#L57) | 2 — [API e dados de Proventos e Extrato]. |
| [UX 3 · Etapa](../2026-12-29-ux-phase-3-core-journeys/tasks.md#L58) | 2 — [Conta, recálculo, recuperação de backup, fontes e alterações administrativas]. |
| [UX 3 · Etapa](../2026-12-29-ux-phase-3-core-journeys/tasks.md#L59) | 2 — [Homologar regras fiscais por produto, inclusive renda fixa e CDB]. |
| [UX 4 · 2.1](../2026-12-29-ux-phase-4-navigation/tasks.md#L7) | Mapear destinos por perfil, avaliar busca e agrupamentos de Mais com usuários e registrar decisão antes de editar menus. |
| [UX 4 · 3.1](../2026-12-29-ux-phase-4-navigation/tasks.md#L12) | Origem 3.1 Produto — testar agrupamentos 08 e linguagem 09 antes de mudar o menu. |
| [UX 4 · 3.2](../2026-12-29-ux-phase-4-navigation/tasks.md#L13) | Origem 4.5 QA — validar atalho de busca no Windows e macOS e conferir a legenda em cada sistema. |
| [UX 4 · 3.3](../2026-12-29-ux-phase-4-navigation/tasks.md#L14) | Origem 5.10 P1 · V13–V14 — conferir conta, tema, fechamento, foco e leitura assistiva a 200%, com e sem acesso administrativo. |
| [UX 5 · 2.1](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L7) | Preparar roteiro de registro, recuperação, conferência, busca e retorno. Definir sucesso, ajuda, tempo e falhas. Agendar primeira rodada com a fase 3 e retestar problemas na segunda. |
| [UX 5 · 2.2](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L8) | Medir contraste de textos e controles nos estados reais, navegação por Tab, Shift+Tab e Escape, semântica mascarada, redução de movimento e foco com teclado virtual. |
| [UX 5 · 2.3](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L9) | Executar testes Flutter e inspeções reais com TalkBack no Android e VoiceOver no iOS. Registrar dispositivo, sistema e impedimentos. Verificar a galeria V01–V15. |
| [UX 5 · 3.1](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L15) | Origem 3.2 QA — verificar 320, 360, 679/680, 1039/1040 e 1440, teclado virtual, zoom, contraste, TalkBack, VoiceOver e teclado desktop. Aplicar em cada entrega desde P0. |
| [UX 5 · 3.2](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L16) | Origem 3.3 Design — conduzir segunda rodada, documentar falhas por tarefa e repetir testes críticos após ajustes. |
| [UX 5 · 3.3](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L17) | Origem 3.4 Produto — estabelecer linha de base, validar privacidade da medição e comparar resultados conforme design.md. |
| [UX 5 · 3.4](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L18) | Origem 5.12 Ampliar a revisão visual da galeria além da amostra V10 e homologar as propostas no Flutter Android e iOS com dados sintéticos e nos dois temas. |
| [UX 5 · H3.2.3](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L30) | Validar com participantes a compreensão de linguagem e horizontes. |
| [UX 5 · H3.3.1](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L31) | Executar 04 a 07 em 360 e 1440 nos dois temas, com registro anônimo por tarefa. |
| [UX 5 · H3.3.7](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L32) | Verificar V01 a V06 em aparelhos com teclado virtual, rotação, máscara e lançamento contextual. |
| [UX 5 · H3.4.1](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L33) | Completar a matriz em aparelho, inclusive pinça, e anexar resultados por plataforma. |
| [UX 5 · H4.2.1](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L39) | Medir descoberta dos destinos pelos dois perfis com participantes. |
| [UX 5 · H4.3.1](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L40) | Comparar agrupamentos 08 e linguagem 09 antes de alterar os menus. |
| [UX 5 · H4.3.2](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L41) | Confirmar ⌘K, legenda e retorno de foco no macOS real. |
| [UX 5 · H4.3.3](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md#L42) | Confirmar Mais e Conta a 200% com leitores de tela nos dois perfis reais. |
