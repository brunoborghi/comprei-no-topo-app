# Auditoria UX/UI e plano de redesign

## Escopo e evidência

Inspeção heurística do código Flutter local (base f13e7c0 com alterações locais), testes de widgets e consulta pontual ao React. Caminhos abaixo são relativos a lib/, salvo indicação. A prioridade considera consequência e possibilidade de recuperação. Frequência, impacto em conversão, aparência em aparelho real e comportamento com tecnologia assistiva ainda precisam de medição. Não houve sessão autenticada, inspeção visual em produção ou entrevistas. O escopo cobre o investidor, sem auditoria administrativa ou de regras fiscais.

**Decisão central** — a pessoa deve conseguir responder “meus dados chegaram?”, “o que acabei de salvar?” e “quanto já recebi?” antes de interpretar indicadores avançados.

## Diagnóstico por jornada

P0 bloqueia a entrega do fluxo afetado por risco de registro indevido ou informação enganosa. P1 dificulta tarefas centrais. P2 precisa de validação antes de alterar a navegação ou o vocabulário. As observações são de implementação. Os efeitos previstos são hipóteses de uso.

| ID | Evidência observada | Risco e decisão proposta |
|---|---|---|
| 01 · P0 | features/assets/presentation/widgets/quick_composer_sheet.dart 954–980 despacha o evento, fecha e mostra sucesso. O portfolio_bloc.dart 245–311 ainda pode falhar. app/app.dart 144–167 também mostra mensagem e Desfazer. | Uma falha pode ser precedida de sucesso e o formulário já foi perdido. Manter o rascunho, associar a resposta ao envio e emitir uma única confirmação com Desfazer. |
| 02 · P0 | features/portfolio/presentation/pages/portfolio_overview_page.dart 176–195 trata ativos vazios fora de loading como carteira vazia. O bloc emite failure na linha 166. | Uma pessoa pode tentar reimportar a carteira depois de uma falha. Separar erro, ausência confirmada, histórico sem posições abertas e dados anteriores. |
| 03 · P0 | features/explore_fire_tax/presentation/pages/tax_report_page.dart 181–188 chama o formulário de venda real por “Simular / Lançar venda”. | Quem quer testar um cenário pode alterar o extrato. Renomear para “Registrar venda” e explicar o efeito antes de confirmar. Não criar simulador nesta entrega. |
| 04 · P1 | core/widgets/cnt_empty_portfolio_state.dart 49–70 usa o mesmo componente para Importar, Lançar e Explorar. O smart_import_export_sheet.dart distingue revisão e confirmação e também contém reset. | Três verbos exigem conhecimento prévio. Dar destaque ao registro manual, oferecer importação para histórico e deixar exploração como link. Abrir direto na importação e manter exclusão fora desse caminho. Validar a ordem com usuários que já têm arquivo. |
| 05 · P1 | portfolio_overview_page.dart 202–244, 393–470 e 799–820 reúne quatro indicadores, gráfico com dois modos, risco e metas editáveis. Atualização por gesto termina após despachar o evento. | É possível confundir variação por aportes com desempenho ou presumir atualização concluída. Priorizar patrimônio, período, estado dos preços e explicação do retorno. Vincular o indicador de atualização ao resultado. |
| 06 · P1 | dividends_ledger_page.dart 264–306, 599–726 combina três abas, ano, mês, base e três estados de pagamento. | A legenda já distingue estados. Tornar essa distinção legível também nos totais e no caminho até os registros. Substituir “Análise & Ano a Ano” por “Análise” e “Mapa Anual (Heatmap)” por “Mapa anual”. |
| 07 · P1 | assets_page.dart 246–372 diferencia filtros, classes, lista e carteira vazia. explore_page.dart 206–291 oferece outro buscador com múltiplos e alertas. | Preservar a distinção já existente. Usar “Na minha carteira” e “No mercado” na busca global, conservar filtros no retorno e oferecer limpeza quando a combinação não produzir resultados. |
| 08 · P2 | core/navigation/app_destination.dart lista Início, Ativos, Proventos e Mercado na barra. Mais contém Risco, Notícias, Explorar, FIRE e IR. app_shell.dart 350–388 inclui ações de conta e lançamento. | Não há evidência para trocar abas. Agrupar Mais por tarefa, manter pesquisa por siglas e medir se as pessoas encontram IR e metas. |
| 09 · P2 | risk_cerrado_page.dart 214–249 e 522–563 combina notas, Sharpe e Beta. fire_simulator_page.dart 245, 424–506 usa “Número Mágico”, cenários e premissas. live_market_page.dart 109–116 oferece EMA, BB e RSI. | Apresentar primeiro a pergunta respondida. Manter os termos técnicos pesquisáveis e explicar metodologia sob demanda. Distinguir “Restaurar metas” de “Restaurar notas” conforme o efeito real, com prévia do que será substituído. |

## Benchmarks e critérios de design

Consulta a documentação pública, sem teste de contas concorrentes. As referências mostram padrões disponíveis. Não demonstram superioridade nem aumento de conversão.

| Referência | Padrão observado | Aplicação e limite |
|---|---|---|
| [Kinvo Web — cadastro e movimentações](https://suporte.kinvo.com.br/articles/5c50738e-16a5-46ec-ada4-47e6287d3f24) | Um produto cadastrado dá acesso a aplicações, resgates e edição. | 04/07 — oferecer lançamento contextual com ativo preenchido, permitindo revisão. Manter o caminho global para o primeiro ativo. |
| [Status Invest — carteira](https://statusinvest.com.br/produtos/carteira-de-investimentos) | Liga eventos aos ativos e explica como o histórico de transações afeta a posição. | 02/06 — permitir conferir o evento e explicar lacunas de histórico. Evitar prometer cobertura integral de importações. |
| [Sharesight — comparação de desempenho](https://help.sharesight.com/benchmarking/) | Explicita a base comum e o período da comparação. | 05 — informar janela e cobertura das séries. Não transplantar o cálculo do concorrente. |
| [WCAG 2.2](https://www.w3.org/TR/WCAG22/) | Contraste, refluxo, foco, mensagens de estado e prevenção de erros. | Aplicar os critérios abaixo na web e verificar equivalentes nativos. A conformidade exige auditoria posterior. |

## Composição proposta

### Primeiro acesso e recuperação

Após leitura bem-sucedida sem posições nem histórico, mostrar “Comece sua carteira” e “Registre uma operação ou traga seu histórico de um arquivo”. Botão principal “Registrar primeira operação”, secundário “Importar arquivo”, link “Explorar mercado”. Na revisão, indicar quantos itens estão prontos e quais precisam de correção. Cancelar retorna à origem sem gravar. Se houver apenas histórico, exibir “Sem posições abertas” e “Ver extrato”.

Na falha inicial, trocar o bloco por “Não conseguimos carregar sua carteira” e “Tentar novamente”. Na atualização com dados anteriores da mesma conta, manter valores e mostrar “Atualização indisponível” com última leitura conhecida. Sem horário confiável, usar “Horário indisponível”. Limpar dados da sessão anterior na troca de conta. O protótipo React já distingue indisponibilidade de cotações e base local em src/App.tsx 963–966.

### Registro e resposta

Ordem de leitura do formulário — tipo e ativo, data, quantidade e preço, custos, total e ação específica. Adaptar campos ao produto. Erro junto ao campo com foco no primeiro inválido. Exemplo de rodapé de venda “Registrar venda altera sua carteira e seu extrato” e botão “Registrar venda”. Mostrar o resumo no próprio formulário, sem um diálogo adicional para toda operação.

Durante o envio, usar “Salvando…” e bloquear novo envio. Um identificador local por tentativa deve separar o resultado de eventos de cotação e de mensagens anteriores. A confirmação local não implica sincronização remota. Falha confirmada conserva campos e oferece correção. Resultado indeterminado pede conferência do extrato antes de repetir. Manter um único responsável pelo aviso global e pelo Desfazer, vinculado ao registro correto. Se produto personalizado e operação forem gravados separadamente, reconciliar sucesso parcial antes de repetir.

### Visão geral com dados

Esquema de leitura proposto, com campos ilustrativos e sem mudança de tokens.

| Ordem | Celular | Desktop |
|---|---|---|
| 1 | Início, busca, ocultar valores | Menu lateral, título, busca, privacidade e lançamento |
| 2 | Patrimônio em largura total e situação das cotações | Faixa de indicadores com patrimônio em destaque e horário de referência |
| 3 | Retorno identificado pelo período, demais indicadores acessíveis em detalhes | Evolução em oito colunas e saúde em quatro, como hoje |
| 4 | Patrimônio / Retorno, período e gráfico com resumo textual | Controles junto ao gráfico, resumo e acesso à tabela |
| 5 | Saúde, alocação e acesso a editar metas | Alocação e resumo das metas, edição explícita |

Preservar os quatro indicadores e os cortes atuais da visão geral em 680 e 1040 unidades lógicas. Se o retorno disponível for acumulado desde o início, rotulá-lo assim mesmo ao filtrar o gráfico. Em Patrimônio, explicar “Aportes e retiradas também alteram o saldo”. Em Retorno, identificar metodologia e cobertura efetivamente disponíveis. Mostrar lacunas sem preencher com zero. Trocar o modo conserva o horizonte quando suportado. “Editar metas” abre rascunho com Salvar e Cancelar. Sair com alterações pede decisão.

### Proventos, busca e ferramentas

Em Proventos, mostrar ano e base no título do resumo, depois “Recebido”, “Anunciado” e “Estimado” com texto e símbolo. Tocar em um mês abre o detalhamento com filtros visíveis. Se a previsão não tiver lançamento, explicar sua origem e não inventar linha no extrato. Voltar restaura mês, base, aba e rolagem. Na busca, um mesmo ticker pode levar à posição ou à ficha de mercado. Nomear o destino em cada resultado.

Em Mais, testar “Planejar” com Risco e metas e Independência financeira (FIRE), “Pesquisar” com Explorar e Notícias e “Relatórios” com Imposto de renda (IR). Conta e ações rápidas continuam separadas. Preservar acesso administrativo condicional. Em FIRE, colocar premissas e horizonte junto da projeção. Em Mercado, agrupar indicadores técnicos em um seletor com nomes expandidos. Validar com usuários experientes se o acesso permanece rápido.

## Sistema visual e acessibilidade

- Preservar grafite e papel quente, tipografia e escalas de openspec/contracts/design-tokens.json. Um botão preenchido por grupo de decisão. Alinhar valores à direita em tabelas, usar formatação pt-BR, sinal explícito e unidade no cabeçalho. Verificar rótulos longos e montantes de oito dígitos.
- WCAG 1.4.1, 1.4.3 e 1.4.11 — texto comum 4,5:1, grande 3:1, controles e elementos gráficos essenciais 3:1. Verificar ambos os temas. Usar padrões ou símbolos além da cor e tabela equivalente para gráficos.
- WCAG 1.4.4 e 1.4.10 — texto a 200% e refluxo a 320 CSS px. Empilhar controles, restringir rolagem horizontal a conteúdo bidimensional necessário. Na web testar zoom de 400% a partir de 1280 px.
- WCAG 2.1.1, 2.4.7, 2.4.11 e 2.5.8 — teclado completo, foco visível sem obstrução, restaurado ao fechar painel. Manter meta interna de 44 unidades lógicas nos controles de toque, distinguindo-a do mínimo AA de 24 CSS px com exceções. Oferecer entrada numérica equivalente ao arraste de metas (2.5.7).
- WCAG 3.3.1, 3.3.4 e 4.1.3 — erros específicos, revisão ou reversão e anúncio único de resultado. Com máscara ativa, ocultar montantes também em semântica, dicas, gráfico, tabela e avisos. Respeitar redução de movimento ao atualizar cotações.

## Validação e medição

Nove testes existentes passaram em shell_touch_and_search_semantics_test, shell_typography_floor_test, privacy_mask_text_and_shell_test e empty_wallet_actions_test. Cobrem partes da estrutura atual. Os novos cenários ainda precisam ser implementados.

Realizar duas rodadas moderadas com cinco participantes cada, incluindo iniciantes, pessoas com histórico importável e usuários de tecnologia assistiva. Alternar ordem entre versão atual e protótipo, usar dados fictícios equivalentes e registrar primeira tentativa, tempo, retorno e interpretação. Roteiro sem apontar controles:

1. “A carteira não apareceu. Descubra o que houve sem cadastrar tudo de novo.”
2. “Registre uma compra. A conexão falhou. Confira se ela entrou uma única vez.”
3. “Você quer entender uma venda hipotética sem alterar a carteira. O que faria aqui?”
4. “O saldo subiu depois de um aporte. Como saber se houve rendimento?”
5. “Quanto entrou em março e quanto ainda é previsão? Mostre a origem.”
6. “Encontre a projeção de independência financeira e volte ao ativo filtrado.”

Critério proposto para avançar — zero alteração involuntária, zero falso sucesso e ao menos quatro de cinco conclusões sem ajuda por tarefa na segunda rodada. Usar como sinal qualitativo, sem inferência estatística.

Instrumentar apenas se autorizado, sem valores, ticker, arquivo, identificador pessoal ou mensagens livres. Medir durante dois ciclos semanais antes e depois, por plataforma e versão. Ativação = sessões com primeiro registro confirmado / sessões com vazio confirmado. Recuperação = falhas seguidas de sucesso na mesma sessão / sessões com falha (contar uma por sessão). Tempo de registro = mediana entre abertura e confirmação, separando manual de importação e acompanhando abandono. Monitorar desfazimentos e falhas por envio como sinais de regressão. Definir metas quantitativas após linha de base. Suspender expansão diante de gravação involuntária, exposição de valor mascarado ou sucesso falso confirmado.

## Inspeção visual autenticada

Complemento posterior à inspeção de código. Em 22/12/2026, a sessão autenticada no Chrome para Windows em compreinotopo.borghi.dev.br mostrava perfil conectado à nuvem e carteira preenchida. Janela de 2560 × 1392 pixels, área de conteúdo aproximada de 2560 × 1272, tema claro com navegação grafite. Percurso pela Visão Geral, Proventos e Extrato, Imposto de Renda e formulário aberto pelo botão de venda. Fechamento sem preencher ou enviar e retorno à origem.

[Abrir comparativo](comparativo.html) no navegador local. Alternar pelas quatro jornadas ou reduzir a largura das colunas. Os quadros são recortes reconstruídos em HTML, com exemplos inventados e controles de produto ilustrativos. A composição na largura estreita é uma hipótese. Nenhuma captura com dados pessoais foi incluída. Os exemplos de gráfico são esquemáticos. A proposta de venda mostra a etapa preenchida e o original mostra a abertura.

| Evidência e prioridade | Leitura visual | Decisão e verificação |
|---|---|---|
| V01 · P1 · #/visao-geral | Quatro cartões iguais. Em Lucro acumulado, variação negativa e rentabilidade positiva aparecem lado a lado com abreviações. O score mostra um traço. O painel de risco tem métricas sem valor, algumas já explicadas. Rebalancear divide espaço com a troca de série. | Preservar o gráfico e explicitar as bases dos indicadores. Levar a ação de rebalancear ao bloco de metas. Em teste, pedir que a pessoa explique os sinais e identifique indisponibilidade sem interpretar zero. Validar o período real do retorno antes de nomeá-lo. |
| V02 · P1 · #/proventos | O primeiro cartão identifica ano e base e o quinto esclarece que provisionados ficam fora do recebido. Média, YoC e renda diária se interpõem. A instrução de filtrar pelo mês já existe. | Revisão do achado 06. Preservar separação, instrução e legenda. Aproximar os três totais, com previsão fora da soma. A seleção e o retorno do detalhe ainda precisam de teste com dados controlados. |
| V03 · P0 · #/ir | O texto de simulação antecede o botão “Simular / Lançar venda”. Com vendas zeradas, há uma faixa verde. O mínimo visual de 2% aparece em tax_report_page.dart:229. Linhas com “DARF a pagar” exibem R$ 0,00 e existe representação de zero negativo. | Retirar a promessa de simulação da ação. P1 para fidelidade da barra e formatação. Investigar precisão, arredondamento e origem do status antes de mudar rótulos. A observação visual não permite concluir se existe imposto devido. Preservar o valor original para cálculo. |
| V04 · P0 · formulário em #/ir | Abertura confirmou Lançamento Rápido, Venda, quantidade 10, preço zero, total automático e botão roxo Registrar Lançamento. Fechar pelo X foi possível. | Usar título e ação específicos, quantidade sem sugestão pré-selecionada, atalhos explícitos e cancelamento visível. A aparência do botão não comprova que o envio inválido seja aceito. O falso sucesso do achado 01 continua baseado no código. |

Preservar o contraste estrutural entre a navegação e a área de trabalho, a localização estável da busca e privacidade e a formatação monetária local. Os recortes omitem a barra lateral e módulos secundários para facilitar a comparação. Não removê-los da aplicação. O cabeçalho mostrou o atalho ⌘K no Windows. Verificar o atalho efetivo antes de mostrar Ctrl+K.

Ainda pendentes em ambiente de teste: larguras reais de telefone e tablet, tema escuro, medição de contraste, leitor de tela, demais rotas, gravação e falhas induzidas. Não inferir aprovação de acessibilidade ou usabilidade a partir desta sessão.

## Segunda rodada de inspeção

A [auditoria responsiva e do tema grafite](auditoria-responsiva.md) atualiza o alcance da primeira rodada, detalha os perfis A–F e vincula V01–V15 ao [comparativo](comparativo.html). A inspeção administrativa ficou restrita à tela de entrada. V10 e V15 entram em P0 antes da reorganização visual. A validação móvel foi feita no layout responsivo da web. A homologação em aparelhos permanece pendente.

## Componentes compartilhados

A [proposta de evolução do Design System](design-system.md) relaciona V01–V15 aos contratos DS01–DS06, compara bibliotecas e orienta a expansão do Widgetbook. Consulte a [prévia interativa](componentes.html) e os [critérios de aceite do shell](specs/shell-and-design-system/spec.md).
