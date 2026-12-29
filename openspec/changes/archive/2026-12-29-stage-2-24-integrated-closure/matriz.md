# Matriz de continuidade da etapa 2 · 24/12/2026

**Aceite integral retido. API publicada separadamente.** Esta rodada separa a execução local da decisão de publicar. Cada linha do [inventário](pendencias.md) mantém seu identificador e seu critério. A [matriz da 23](../2026-12-29-stage-2-23-acceptance/matriz.md) conserva a versão RC23.1 e suas medições. Consultar o [registro da 24](evidencias.md) para ensaios posteriores.

| Origem | Tarefa 24 | Decisão de publicação | Evidência ou condição para retomar |
|---|---|---|---|
| 01–02 | 3.1 | Impedido | [Superfícies, consultas, pico e recuperação locais](desempenho-api.md). Revalidar configuração e consumo no alvo. |
| 03–04 | 3.2–3.3 | Impedido | [Duas sessões HTTP sintéticas e cache privado](operacao-api.md). Verificar perfis, regras implantadas e clientes reais. |
| 05 · 3.4 | 1–2 | Impedido | [Controle segmentado da 23](../2026-12-29-stage-2-23-acceptance/segmentos.md). [Continuidade local executada](continuidade.md). Pendentes custo, autorização de prazo e reversão por ambiente. |
| 06 · 3.4 | 3.3 | Impedido | [Ensaio API](operacao-api.md) com recibos e edição posterior. Conexão cortada em 800/850. Falta fechamento nativo. |
| 07 | 3.4 | Impedido | [Cancelamento, resposta tardia, concorrência e permissões locais](operacao-api.md). Repetir com fontes autorizadas. |
| 08 e 15 | 3.5, 5.3 | Impedido | [25 testes da API fiscal](fiscal-24.md). Informes por exercício adiados. Faltam reprodução na interface e parecer independente. |
| 09–13 | 4.1 | Impedido | [Séries, direitos, retificação e paginação](guardrails-api.md). [Extrato e CSV após restauração](desempenho-api.md). Pendentes clientes e fontes externas. |
| 14 e 14a–e | 4.2, 5.1–5.2 | Impedido | [Referência K](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md). [Recorte gerencial por revisão e qualidade](guardrails-api.md). [Replay K](referencia-k-24.md) e [fonte oficial única](fonte-oficial.md). [79 meses parciais no replay local](gerencial-24.md), zero integrais e 279 pagamentos pendentes. A restrição vale para publicação integral. |
| 16–20 | 4.3 | Impedido | [Catálogo, atualidade e concorrência locais](dominios-api.md). Repetir com provedores e dispositivos reais. |
| 21–22 | 4.4 | Impedido | [Testes de risco e FIRE](dominios-api.md). Validar amostras, premissas e reversão independente. |
| 23 · 2.2 | 6.2 | Impedido | [Modelo de consumo](fechamento-24.md). Faltam telemetria autorizada e diferenças por campo. |
| 23 · 2.3 e UX 1–5 | 6.1 | Bloqueado para os fluxos afetados | [Auditoria de navegação](auditoria-navegacao.md). Revalidar máscara após mudança de tema e custo no Raio-X. Demais variantes sem prova continuam impedidas. |
| 23 · 3.4 | 6.2, 6.4 | Impedido | Fechar custo mensal e relatório por versão. |
| 23 · 3.5 | 6.3 | Impedido | [Plano de reversão](../2026-12-29-stage-2-23-acceptance/reversao.md). [Nove testes locais](fechamento-24.md). Repetir com binário anterior e transferência ativa. |

## Controle reproduzível da cobertura

Na pasta da 23, executar node gerar.cjs --check e node --test aceite.test.cjs. Na pasta da 24, executar node cobertura.cjs. A comparação integral detectou um link relativo incorreto em 14/3.4.3 da matriz gerada. Corrigido o gerador e repetida a comparação das 39 origens de produto, quatro da 23 e 33 de UX. Os dez testes do avaliador passaram. As duas changes passaram na validação estrita do OpenSpec.

A execução inicial sem provas formais retornou código 1 com 1.971 escopos impedidos, zero aprovados. A grade conservadora cruza 27 produtos com 72 variantes da [agenda](../2026-12-29-stage-2-23-acceptance/plataformas.csv) e uma variante API de integração. Nenhuma exclusão presumida. Antes da promoção, justificar variantes inaplicáveis e detalhar os perfis da API, dispositivos e sistemas nativos. O resultado automático mede ausência de provas submetidas. A [frente de UX](recuperacao-visual.md) registrou correções locais de privacidade. Manter a restrição da versão publicada até a revalidação correspondente.

Para nova rodada usar node cobertura.cjs provas.json resultado.json com caminhos fora do repositório. A entrada contém uma lista dos objetos prova do [avaliador](../2026-12-29-stage-2-23-acceptance/aceite.cjs), com variante no formato perfil / largura / tema ou integração para API. O arquivo de saída precisa ser novo. Não anexar identificadores pessoais. O controle recusa duplicatas, escopos desconhecidos e aprovação por subconjunto. Preservar a versão do oráculo da 23 até uma nova candidata formal.

## Ensaios locais adicionais

| Origem | Escopo executado | Resultado local | Condição pendente |
|---|---|---|---|
| 05 · 3.4 | API e Firestore local, 1.1–2.5 | [Quatro massas e cortes físicos](continuidade.md). Integridade exata, descarte retomado, restauração concorrente e legado. | [Nova conferência e oito cortes físicos](desempenho-api.md). Medir pico, tempo e custo no alvo. Confirmar política e execução sem tráfego. |
| 01–08 | API, 3.1–3.5 | [53 testes direcionados](operacao-api.md), importação 850 e edição em outra sessão. | Identidade real, regras implantadas, rede e revisão fiscal. |
| 14a–e | Leitura gerencial da API | [Comparação parcial](guardrails-api.md), 60 testes da frente 4.1–4.2. Não altera a apuração integral. | Validar cobertura, método, tela e confronto externo. |
| 16–22 | [55 testes de catálogo, mercado, risco e FIRE](dominios-api.md) | Duas rodadas aprovadas localmente. | Faltam atestes externos e aparelhos. |
| 09–22 | Regressão da API | Suíte principal com 253 casos, incluindo testes condicionais. | A execução local não confere por si só os critérios individuais ou externos. |
| 14, 14a–e | 5.1 · replay reservado | [1.682 movimentos e 1.259 pagamentos](referencia-k-24.md). Duas execuções finais idênticas. | Impedido o aceite financeiro, 980 compatíveis e 279 pendentes. |
| 14b–e | 5.2 · cobertura | [320 de 321 pares elegíveis](fonte-oficial.md), [janelas e qualidade](resultado-k-24.json). | IRDM11 sem fechamento em novembro de 2025. O agregado tem 81 lacunas iniciais de renda e uma de preço. |
| 14c–e | 5.2 · custos | Três baixas com brutos coincidentes, uma fora do extrato. Fator e preço da fração documentados. | [RDB adiado, IRDM11 e PTAX aceitos para comparação](gerencial-24.md). Sem comprovante individual exigido. |
| 08 e 15 | 5.3 · fiscal | Dois CDBs distinguidos por contrato e baixa integral ou parcial. Moeda incompatível recusada. | Sem liberação de DARF, informe real ou validação de interface. |
| 23 | 6.1–6.5 · aceite | [Controle da grade, custos e reversão](fechamento-24.md). | Sem dispensa automática de plataforma ou aprovação por subconjunto. |

## Preparação da publicação da API

[PR 23 da API](https://github.com/brunoborghi/comprei-no-topo-api/pull/23) integrado à main com a correção de fuso horário. Commit 93042c4, 265 testes Release aprovados localmente. O [roteiro de publicação e contrato para Flutter e Web](https://github.com/brunoborghi/comprei-no-topo-api/blob/93042c4aeafa9b4c295672c8c244e5192eaf0696/RELEASE-24.md) detalha condições de ativação, reversão, estados da tela e testes. Revisão validada no Cloud Run. Cobertura mensal parcial confirmada em produção. Sem promoção dos dados reservados ou alteração da interface.

[CI do PR](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51560015785) aprovado com restore, build Release e xUnit no GitHub Actions.

## Publicação da API · 24/12/2026

[Reconciliação e releitura em produção](producao-api-24.md). PR 23 integrado, cinco arquivos de mercado instalados na revisão 00032-led com 100% do tráfego. Escala a zero preservada, recover ativo enquanto a API executa e descarte desligado. Login regional concluído. Sem mudança de interface, IAM ou Firebase.

Aceite técnico da comparação mensal parcial em produção. 79 de 82 meses com taxa, 77 com estimativa. Abril a junho de 2020 indisponíveis. Zero meses integrais e percentual total ausente após reconciliação. Pendentes cobertura de proventos e base de desdobramentos, aceite financeiro integral e verificação visual.

## Extensão gerencial de 5.2 · escopo sem RDB

| Escopo | Decisão | Evidência e próxima verificação |
|---|---|---|
| 14a–e · seis frentes | Aceite técnico local | [82 meses com taxa e acumulado estimados](integral-gerencial-24.md). 81 meses com CDI comum. Em 79 meses ao menos uma posição usa custo. Preservadas séries observadas e comparação parcial. |
| 14a–e · produção | Aceite técnico após a limpeza | [PR 24 publicado na revisão 00033-h6n](producao-api-24.md). POST 200, GET e Firestore confirmaram 82 taxas e acumulados estimados sem RDB. CDI comum em 80 meses. Releitura estável e encadeamento conferido após a limpeza. |
| 08, 15 e interface | Sem promoção | Estimativas exclusivas da série gerencial, sem uso fiscal ou validação visual. |
| 24 · Comparação Investidor 10 | Replay aprovado, paridade parcial | [TWR principal](twr-principal-24.md). Erro médio de 0,2441 p.p. nos 81 meses encerrados e 0,2773 p.p. nos 82. Cinco diferenças acima de 1 p.p. [Referência anterior](twr-diario-24.md). |
| 24 · RDB e pagamentos | Integração local aprovada | [Arquivo privado por titular](twr-principal-24.md), cinco saldos, 1.259 pagamentos, 33 divergências de valor e 205 chaves exclusivas. Quatro excessos de resgate aguardam Nubank. |
| 24 · API e Flutter | API publicada e reconciliada | [PR 26 e revisão 00036-tnp](publicacao-twr-26.md). Tráfego 100%, saúde 200, carteira sem sessão 401. POST e leituras autenticadas 200. Flutter em frente separada. |
| 24 · Investigação da revisão 8 | Diagnóstico local concluído, correções abertas | [Cinco competências em produção](investigacao-r8.md). Atualizar 46 preços B3, 30 internacionais e uma taxa CDI reduziria a diferença de dezembro em 63,6%. Quatro meses acima de 1 p.p. apenas na simulação. |
| 24 · TWR e Dietz com RDB em produção | Aceite gerencial aprovado | [Projeção 8](publicacao-twr-26.md). Histórico intacto, 82 taxas e 82 acumulados por método. 81 meses fechados iguais ao replay persistido. Dezembro provisório com dez avisos de CDI ausente. Paridade externa parcial. |
| 23 · recuperação | Regressão local aprovada | [Quatro cenários até 20 mil](integral-gerencial-24.md). Confirmar pico de memória da API sob o limite do Cloud Run. |

[Limpeza da referência](producao-api-24.md) autorizada para as quatro compras TESTE. Pré-verificação aprovada para os quatro documentos e as 1.682 chaves importadas. Quatro exclusões confirmadas, 1.682 importadas intactas e nenhuma operação extra. Mantidas 1.091 movimentações de RDB no histórico, excluídas do cálculo gerencial.

## Interface Flutter · TWR diário com RDB

| Escopo | Decisão local | Evidência e limite |
|---|---|---|
| Resumo, gráfico, histórico e auditoria | Validados com fixtures | [Cenários, capturas e testes](interface-twr-24.md). TWR e Dietz com RDB comparados sob o mesmo escopo. Legado sem RDB isolado. |
| Acessibilidade e responsividade | 54 cenários do Widgetbook aprovados | Nove larguras, dois temas, texto ampliado a 200% em 320 px. |
| Integração com dados reais do TWR diário | Aprovado no teste de widget | [Revisão 9](publicacao-gerencial-27.md). Seleção principal e Dietz com RDB conferidos com a resposta autenticada. |

## Diretriz gerencial • Flutter e API

| Critério | Resultado local | Evidência |
|---|---|---|
| Resumo, histórico, ativos, movimentações, proventos, FIRE e risco | Aprovado em testes | [Design System, privacidade e estados](gerencial-flutter-api.md). 1.128 testes Flutter e dois condicionais aprovados à parte. |
| Leitura da série da API pelo Dart | Aprovado com resposta de produção | [Revisão 9](publicacao-gerencial-27.md). 328 valores mensais e acumulados de TWR e Dietz com RDB conferidos. |
| Fontes, curvas, pagamentos e conversões | Aprovado localmente | [321 testes da API e ensaio com quatro pares](gerencial-flutter-api.md). Um dia sem CDI para cinco produtos. |
| Publicação e manifesto | Aprovado em produção | [Revisão 00038-lrl](publicacao-gerencial-27.md) com 100% do tráfego e manifesto validado. |
| Tabela Flutter | Aprovado com resposta de produção | [82 meses em 390 e 1.200 px](publicacao-gerencial-27.md), seis expansões por largura. Login em dispositivo físico pendente. |
| Carteira após ativação | Aprovado em produção | [POST 200, revisão 9](publicacao-gerencial-27.md), releitura estável, histórico preservado e 1.682 operações conferidas no Flutter. |
| Diferença de 2,329845 p.p. | Explicada em reprodução controlada | [Preços de 21 a 23/12](cotacoes-e-pendencias.md). Apenas dezembro mudou. Os 75 preços aplicáveis reproduziram o cenário de 76. |
| Persistência dos fechamentos | Aprovada em emulador | Dois processos independentes, leitura sem fonte externa, preservação de preços antigos e conversão de USD com PTAX. |
| Visão Geral e Pendências | Aprovadas localmente | [TWR automático e orientação por tipo de pendência](cotacoes-e-pendencias.md). Flutter com 1.147 testes padrão aprovados e dois condicionais ignorados nesta rodada. |
| Atualização em produção | Pendente | Publicar, medir cobertura com a fonte real, trocar instância e conferir nova revisão e dispositivo. |
| Prévia local antes do merge | Disponível para revisão | Flutter Web Release em localhost na porta 7358 (IPv6 local, SHA-256 do JavaScript conferido). Prévia autenticada com projeção local. Aprovação do investidor e produção pendentes. |
| Curva gerencial com RDB | Aprovada localmente | 82/82 meses, maio de 2020 preservado e outros 81 estimados. [Reprodução e limites](cotacoes-e-pendencias.md). |
| Gráfico único e índices | Aprovados localmente | Abas, períodos e CDI e IPCA no card. 80 meses comuns no navegador, de abr/20 a nov/26. |
| KPI de patrimônio e fechamento | Pendente | KPI parcial e saldo gerencial estimado divergem. Verificar ativos e datas antes de equiparar as bases. |
| Verificação da curva | Aprovada em nova execução | API com 326 testes aprovados. Flutter com 50 testes focados e suíte final com 1.147 aprovados e dois condicionais ignorados. Primeira execução integral interrompida após travamento. OpenSpec estrito e contratos válidos. |
