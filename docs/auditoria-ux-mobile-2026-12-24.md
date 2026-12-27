# Auditoria de UX · Flutter mobile · 24/12/2026

> Registro da auditoria inicial. Consulte as [mudanças P1](ux-p1-flutter.md) e as [mudanças P2](ux-p2-flutter.md) para o estado atualizado.

Base local em 08287a9. O inventário segue os construtores de lib/app/router/app_router.dart, linhas 126–220, e lib/core/navigation/app_destination.dart. São nove destinos do investidor e um administrativo. Os caminhos em inglês redirecionam para destinos existentes. A página de fundação e o placeholder não estão nessa árvore. O código sustenta os achados abaixo. Impacto e facilidade de descoberta são hipóteses a validar com pessoas. Não houve operação em conta real.

## Decisões prioritárias

1. **P1 · Evitar registro acidental.** Em lib/features/assets/presentation/widgets/quick_composer_sheet.dart, linhas 162–170, a quantidade começa em 10 fora da venda, a taxa em 6.5 e a instituição em BTG Pactual. O controlador da instituição recebe também valores do rascunho ou de produto existente, mas não aparece ligado a um campo editável. A linha 1227 o usa na criação do produto. Reproduzir abrindo um produto novo sem rascunho e conferindo o objeto antes do envio. Exigir escolha explícita onde o dado for obrigatório, mostrar exemplos como dica, restaurar apenas dados do próprio rascunho. Testar também selecionar um produto e voltar à criação.
2. **P1 · Distinguir registro e execução.** No mesmo formulário, linhas 333–342 e 525, “Registrar venda” muda para “Confirmar venda real”. O subtítulo explica a mudança no extrato. Adotar “Registrar venda no extrato” e mostrar ativo, quantidade, preço, taxas, data e efeito no saldo antes de confirmar. Em teste de compreensão, pedir à pessoa para dizer o que acontecerá ao tocar no botão. Preservar cancelamento sem gravação.
3. **P2 · Recuperar o contexto.** Em lib/core/widgets/app_shell.dart, linhas 373–376, o ícone verde da nuvem depende de isCloudSynced, preenchido por isAuthenticated no roteador. Há feedback separado de falha de preferências em auth_account_button.dart:417. Testar sessão válida com gravação pendente. Reservar “Salvo” à confirmação do dado correspondente e mostrar “Conta conectada” para a sessão. Separar a hora das cotações.

## Arquitetura e revisão por destino

Os quatro atalhos Início, Ativos, Proventos e Mercado favorecem a consulta recorrente. Mais concentra cinco destinos e acrescenta Administração por perfil. Manter o limite de cinco itens na barra. No celular, priorizar a passagem do resumo para um detalhe com retorno previsível. Reservar a comparação simultânea de muitas colunas ao desktop. Referências abreviadas apontam para arquivos em lib/features/<módulo>/presentation/pages/.

| Destino e evidência | Avaliação e mudança proposta | Critério para nova validação |
|---|---|---|
| /visao-geral · portfolio_overview_page.dart 117–204, 400–484 | Há erro com última carteira, início vazio, hora ausente e alternância Patrimônio/Retorno. Aproximar período, unidade e atualização do valor que qualificam. | Alternar para retorno com dados antigos e identificar período e defasagem sem abrir outra tela. |
| /ativos · assets_page.dart 225–306, 365–372, 712 | O vazio da carteira difere do filtro sem resultados. Conservar essa distinção em Por classe e Lista. Mostrar “Limpar filtros” junto ao vazio e o número de posições visíveis. | Abrir detalhe após filtrar e voltar ao mesmo item e modo. |
| /proventos · dividends_ledger_page.dart 314–332, 1098–1150 | Análise, Extrato e Mapa anual convivem com “Registrar aporte / provento”. Separar a escolha de tipo. Tornar explícito o corte entre recebido e anunciado ao abrir o pagador. | Conciliar o ano e o pagador da análise com os recebimentos do extrato. |
| /risco · risk_cerrado_page.dart 235–290, 614–649, 786–787 | Quatro abas incluem Notas por ativo e Simulações. “Diagrama do Cerrado” e “Índice HHI” exigem repertório. Antepor “Notas da carteira” e explicar concentração sob demanda. | Identificar a maior exposição e distinguir simulação de edição de metas sem depender da cor. |
| /mercado · live_market_page.dart 110–117, 734–743, 982–1002 | Vol, BB e RSI comprimem termos técnicos. Manter abreviação no gráfico e fornecer nome completo no seletor e ao leitor de tela. Usar “Registrar movimentação” no nome acessível de “Lançar”. | Alternar período e indicador, consultar último valor e sair da tela cheia preservando ativo. |
| /noticias · news_focus_page.dart 154–164, 221 | A entrada Notícias abriga também Focus, Tesouro, Fluxo B3 e Calendário. Dar acesso a “Agenda” no contexto do ativo e testar “Notícias e agenda” em Mais. | Localizar próximo evento sem adivinhar a aba e manter posição ao retornar de uma fonte externa. |
| /explorar · explore_page.dart 342–357, 657–684 | “Buscador (Screener)” e “Fundos Imobiliários” pesam na barra com Comparador e Alertas. Testar “Buscar”, “FIIs”, “Comparar”, “Alertas”, com nomes completos acessíveis. | Filtrar e comparar dois ativos na mesma métrica e moeda. Confirmar alerta e voltar à seleção. |
| /fire · fire_simulator_page.dart 324–325, 441–442, 817–818, 927 | “Número Mágico” exige leitura do subtítulo. Usar “Renda para comprar uma unidade por mês”. Repetir “Cenário temporário” junto ao resultado. | Alterar aporte e explicar se a meta da carteira mudou. Conferir entendimento de reais de hoje. |
| /ir · tax_report_page.dart 93–110, 143–189 | Ano-calendário e exercício coexistem. A conferência envolve baixar, editar e reenviar JSON. Oferecer revisão por item no telefone e manter o arquivo como opção avançada. | Identificar ambos os anos e conseguir retomar após cancelar o seletor ou enviar arquivo inválido. |
| /admin · admin_panel_page.dart 30–68, 107–136 | Há verificação, restrição e aviso de alcance global. Repetir o alcance no ponto de confirmação de mudanças coletivas. | Com perfis simulados, verificar ausência em Mais, acesso direto restrito e conexão indisponível. Evitar alterações reais. |

## Superfícies complementares e jornadas

Referências em presentation/widgets do respectivo módulo, exceto onde indicado.

| Jornada | Evidência e avaliação | Teste de aceite proposto |
|---|---|---|
| Entrar → primeira posição | auth_login_gate.dart 338–386 promete sincronização em tempo real. Preferir “Entre com sua conta Google autorizada para acompanhar sua carteira”. Indicar a atualização por fonte. | Testar conta sem acesso, tentativa interrompida, carteira vazia e retorno do primeiro registro. |
| Mais → busca → conta | core/widgets/cnt_command_bar.dart 152–204 alterna “Novo lançamento (+ Lançar)”, “Conta, Nuvem & Preferências” e verbos técnicos. Padronizar “Registrar movimentação”, “Conta e preferências”, “Ocultar valores” ou “Mostrar valores” conforme estado. | Testar busca por vender, extrato e imposto, foco ao fechar, valores ocultos também na fala. |
| Posição → Raio-X → movimentação | open_portfolio_position.dart 16–42 abre tela inteira abaixo de 768 e painel lateral a partir dessa largura. Preservar a adaptação. Diferenciar ativo pesquisado e posição pessoal no cabeçalho. | Conferir 767 e 768, voltar pelo sistema, recuperar filtro e rolagem. |
| Histórico → filtros → exportação | dividends/presentation/pages/ledger_panel.dart 55–61, 222–238, 347–350, 383 exige digitação de datas AAAA-MM-DD. Seletor com período comum e DD/MM/AAAA na tela. Manter ISO na consulta. Explicar indisponibilidade do CSV por privacidade ou consulta incompleta. | Selecionar mês, corrigir intervalo invertido e revisar filtros ativos antes de exportar. |
| Metas → editar → salvar | allocation_targets_dialog.dart 29–61, 93–159 aceita vírgula e inicia com ponto. Mostrar vírgula e diferença até a meta total, com o teclado aberto. | Corrigir uma classe inválida e alcançar Salvar sem perder o total. |
| Arquivos → prévia → correção | smart_import_export_sheet.dart 382–444, 1088 oferece IA, mapeamento local e backup. Explicar “Mapear neste aparelho” e indicar quais linhas ainda precisam de revisão. | Simular erro na prévia, recuperar sem duplicar registros, cancelar e conferir a carteira original. |
| Notícias → resumo por IA | ai_market_briefing_card.dart 108–195 mistura “Resumo Diário Inteligente com IA”, “Gerar Briefing”, “fallback” e “cache”. Usar “Resumo com IA”, “Gerar resumo”, “Modelo alternativo” e “Resumo salvo”. Preservar o aviso de dados compartilhados antes de gerar. | Distinguir conteúdo salvo de geração nova. Simular indisponibilidade e nova tentativa. |
| Raio-X → análise → alerta | security_raiox_pane.dart 187–198, 436–458 mescla “Valuation, Checklist & IA” na mesma aba. Testar “Avaliação” com seções internas e acesso direto a Alertas. O texto de explore_page.dart 1837 já distingue alerta de operação. | Entrar pela posição e pelo mercado, distinguir análise pessoal de informação pública, conferir ticker no alerta. |

## Validação executada e limites

Em 24/12/2026, o comando abaixo terminou em 52 segundos com **549 testes aprovados, 2 ignorados e nenhuma falha**. A contagem inclui testes de lógica e de interface, inclusive cenários desktop. Os dois testes condicionais de test/features/stage23_acceptance_test.dart dependem de ACCEPTANCE_BACKUP e ACCEPTANCE_23.

```powershell
flutter test --no-pub -r expanded test/core/widgets test/features
```

| Evidência executada em test/ | Cobertura observável |
|---|---|
| core/widgets/mobile_foundation_test.dart, a11y_text_scale_floor_test.dart | Navegação em 320 e 390 com texto a 200%, cabeçalho, barra e KPI. |
| core/widgets/shell_touch_and_search_semantics_test.dart | Alvos de privacidade, busca e fechar Mais de pelo menos 44 dp em 390 × 844. A verificação do nome único da busca usa largura 1200. |
| features/ux_phase_1_surfaces_test.dart, ux_phase_1_command_transfer_test.dart | Venda sem quantidade inicial, teclado simulado, cancelamento sem evento, recuperação de importação, mudança de tamanho e acesso pela busca nos dois temas. |
| features/market_news/live_market_start_and_mobile_chart_test.dart, mobile_ux_layout_and_data_polish_test.dart | Posição inicial do gráfico em 390 × 844, alinhamento de manchetes e erro por tempo de espera. |
| features/privacy/personal_figures_mask_test.dart | Verificações em largura 1200. Repetir em celular com leitura falada antes de concluir sobre privacidade. |

Os testes montam widgets em ambiente simulado. Não comprovam todos os estados visuais das dez páginas, contraste em tela física, navegação assistida real, WebView, seletor de arquivos, Google ou API ao vivo. Na próxima rodada, repetir os critérios de cada linha em Android e iOS, claro e escuro, 320–430 de largura, texto normal e ampliado. Incluir rotação, teclado, gesto de voltar, TalkBack e VoiceOver. Em cada gráfico, conferir alternativa textual para período, série, valor ausente e variação com sinal. Em cada formulário, conferir foco no primeiro erro, leitura do motivo e preservação das entradas.

### Casos para o Widgetbook

Priorizar variações dos componentes atuais com dados fictícios. Para o formulário, incluir compra sem quantidade, novo produto sem instituição, rascunho e venda com teclado. Para o histórico, testar filtro de datas inválido e exportação indisponível. Para a conta, mostrar sessão ativa com alteração pendente ou rejeitada. Para o resumo, comparar dado antigo, horário ausente e valor zero. Registrar esses cenários como pendências até haver uma prévia reproduzível. Manter os tokens locais e consultar o Carbon da IBM ao introduzir componentes.
