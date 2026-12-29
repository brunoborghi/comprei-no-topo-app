# Auditoria de navegação autenticada · 24/12/2026

Diagnóstico da publicação Flutter Web em Chrome. Código local consultado em dff107f. Sem alteração funcional, sem aceite da change 24. Os achados abaixo estão abertos. Sem dados de posição, identificadores de conta ou imagens pessoais neste relatório.

Desktop em 2560 × 1249 e 1366 × 850, celular simulado em 390 × 844. Tema claro predominante no desktop e grafite no celular, com troca nos dois tamanhos. Cobertura dos dez destinos do menu. A passagem entre larguras preservou estado de telas. Repetir a homologação com sessões novas em cada combinação.

## P0 · proteger a sessão antes de qualquer revisão visual

1. **A troca de tema desfaz a privacidade.** Com a preferência de entrada desativada, tocar no olho para ocultar valores, abrir Mais e mudar o tema. O olho volta a aberto. Reproduzido nos dois sentidos em 390 px. A barra chama PrivacyCubit.toggle em app_shell.dart. AuthControlSheet.toggleTheme grava o perfil. shouldApplyAuthenticatedPreferences aceita mudanças de tema e o segundo listener de app.dart reaplica startMasked. Separar a inicialização por identidade da atualização de preferências. Verificar tema, densidade, texto, contraste, movimento, resposta atrasada e falha de gravação com a máscara ligada e desligada. Garantir que nova identidade continua recebendo suas próprias preferências.
2. **Raio-X revela dados de custo.** Ocultar valores, abrir Mercado ao Vivo e tocar em Raio-X de um ativo em carteira. Saldo e quantidade aparecem protegidos, mas PM e variação continuam legíveis. Em security_raiox_pane.dart, linhas 1164–1247, tanto o PM em duas colunas como a versão em linha usam Text. effectiveVariationPct pode usar profitPct como alternativa em portfolio_asset_entity.dart. Conferir também YoC quando disponível. Preservar cotação pública, ocultar informações dependentes da posição em texto, cor, tooltip e semântica. Testar dados sintéticos com PM diferente da cotação e sem variationPct nas duas larguras.

## P1 · continuidade da tarefa e interpretação dos dados

| Área | Evidência da navegação | Critério para encerrar |
|---|---|---|
| Mercado → Raio-X | Voltar à lista abriu Meus Ativos. O ativo do gráfico perdeu o contexto de origem. | Retornar a Mercado com ativo e período preservados. Repetir a partir de Meus Ativos, Explorar e busca. Usar destino padrão somente sem origem. |
| Mercado → Raio-X | O cabeçalho, o gráfico e o detalhe apresentaram preços diferentes para o mesmo símbolo. O detalhe mostrou data ISO com fração, fuso e **vundefined**. | Mostrar fonte, data local e natureza de cada preço. Omitir versão ausente. Verificar timestamps e payload antes de atribuir erro a qualquer cotação. |
| Visão Geral | Aviso de avaliação parcial encostado na linha de atualização. A memória abriu uma sequência de mensagens centralizadas e alinhadas à esquerda, com revisão técnica e meses indisponíveis. A seleção de 6M mudou, sem série elegível. | Associar aviso ao resumo. Abrir memória a partir de Evolução, com resumo, escopo, intervalo e linhas mensais sob demanda. Distinguir ausência de série de retorno zero. Manter explicação e acesso às limitações. |
| Proventos e Extrato | Análise, Extrato e Mapa anual repetem “Consultar histórico na API”. Ao expandir aparecem outra busca, outra segmentação e seis campos independentes. Em 390 px os campos estreitos ficam centralizados em coluna, com o X mesmo na busca vazia. | Uma busca por tarefa. Histórico no contexto do Extrato, escopo e cobertura explícitos. Preservar acesso a Movimentos, Renda e Direitos. Reutilizar barra de filtros do DS, preencher largura disponível e validar limpar, voltar, paginação e resposta fora de ordem. Não somar resultados de universos diferentes. |
| Mapa anual | Contagem zero e convite a selecionar mês aparecem junto de mensagem de dados insuficientes. | Mostrar orientação de seleção somente com células disponíveis. Distinguir falta de cobertura de ausência confirmada de pagamentos. |
| Notícias | As contagens surgiram após a carga e mudaram a posição das abas. Um clique na posição anterior de Fluxo B3 manteve Tesouro. Na nova posição abriu Fluxo. | Reservar espaço dos contadores desde o carregamento. Testar clique durante a transição e quebra de linha no celular. |
| Boletim Focus | Linhas soltas com sgs:4389, observed e stale acima dos indicadores. | Exibir data brasileira e situação em português junto à série. Manter códigos e origem em detalhes da fonte. |
| Mercado ao Vivo | Índices com traços enquanto a faixa de ativos já mostrava dados. O gráfico inicialmente vazio carregou depois. | Diferenciar atualização, indisponibilidade e falha por bloco. Usar skeleton compatível com o gráfico e ação de recuperação quando aplicável. Verificar novamente com fonte lenta. |
| Explorar · FIIs | “32 de 32”, “consulta parcial” e “Carregar mais fundos” simultâneos. | Diferenciar quantidade carregada do total conhecido. Oferecer nova página apenas com continuidade indicada pelo contrato. Validar deduplicação e fim de lista. |
| Imposto de Renda | Com privacidade, três abas exibem apenas “Dados ocultos” e exportação inativa. Sem máscara, surgem versão interna e ações JSON acima das abas, deslocando a navegação. | Explicar como reexibir dados e por que exportar está indisponível. Agrupar conferência com informes, manter ressalva fiscal destacada e separar versão técnica. Nenhuma alteração de cálculo ou de elegibilidade no cliente. |

## P2 · consistência e pontos que responderam

| Destino | Verificação e encaminhamento |
|---|---|
| Meus Ativos | Por Classe → Lista → busca sem resultado → limpar restaurou a lista. Filtros abriram. Preservar este comportamento como referência. |
| Risco e Metas | Risco, Metas, Notas por ativo e Simulações trocaram conteúdo. Padronizar atalhos de retorno e seleção de cenário. Revalidar aberturas por classe com séries incompletas. |
| Notícias e Calendário | Lista de notícias carregou. Tesouro abriu os filtros. Fluxo B3 informou indisponibilidade duas vezes no mesmo cartão. Calendário repetiu cobertura parcial no subtítulo e na lista. Consolidar cada aviso num único estado contextual. Busca global → Calendário → voltar funcionou. Filtros abriram no celular. |
| Explorar | Buscador, FIIs, Comparador e Alertas abriram. Harmonizar caixa dos títulos de colunas, controles de setor e ordenação, posição de carregar mais e alinhamento dos campos de alerta. |
| FIRE | Premissas resumidas soltas entre atalhos e indicadores, junto a uma linha fina. Integrar origem e validade ao bloco de projeção. Preservar acesso às hipóteses e indicação de simulação local. |
| Administração | Entrada abriu e campo de ticker e botão Consultar fontes ficaram alinhados no estado inicial. Menu Mais usa descrição técnica de dumps. Substituir por descrição de propósito. Não houve execução de operações compartilhadas. |
| Conta e lançamentos | Painel de preferências e lançamento rápido abriram. Fechar o formulário funcionou. Rever divergência entre nome do tema no painel e no menu. Não houve gravação de lançamento. |

## Inventário do Flutter

Busca reproduzível com `rg -n 'ExpansionTile\(' lib/features`. Nove ocorrências em seis arquivos. Presença no código não comprova falha de interação.

| Arquivo e linhas da revisão | Destino recomendado |
|---|---|
| returns_audit.dart 80, 193, 207 | Painel de memória com seções navegáveis, sem expansão aninhada. |
| ledger_panel.dart 146, 240 | Histórico integrado e totais mensais vinculados ao mesmo filtro. |
| risk_cerrado_page.dart 950 | Linha de risco com detalhe por classe. |
| fire_simulator_page.dart 384 | Ação de consultar premissas junto à projeção. |
| news_focus_page.dart 560 | Histórico semanal acessível a partir do indicador. |
| smart_import_export_sheet.dart 899 | Separar backup e exclusão, com ação destrutiva identificada e confirmação preservada. |

## Limites e próxima validação

Houve timeouts de captura de cinco segundos, inclusive após abrir o histórico. A interface voltou a responder. Isso não mede a duração de uma requisição. Instrumentar tempo de resposta, montagem de linhas e frames antes de classificar a causa.

Repetir os P0 primeiro em 390 e 1366 px, claro e grafite. Depois testar abertura fria, carregamento lento, vazio, falha, recuperação, retorno e troca de aba com filtros. Conferir componentes isolados no Widgetbook e integrados com volume real. Usar dados sintéticos em capturas compartilháveis. Não considerar uma suíte verde como aceite visual.

Faltam matriz completa por tema e largura, dispositivo físico, todos os detalhes e interações de gráfico, importação, exportação, gravação, exclusão, troca de conta, primeiro acesso e falhas induzidas. Não foram auditados os cálculos financeiros ou fiscais. Tema, privacidade e viewport foram restaurados ao final.
