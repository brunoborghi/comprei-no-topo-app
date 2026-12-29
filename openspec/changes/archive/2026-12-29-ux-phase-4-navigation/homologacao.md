# Fase 4 · Evidências de navegação

Flutter Web 1.0.0+1, compilação local de produção, navegador integrado no Windows. Sessão administrativa já autenticada. Medidas em pixels lógicos do navegador. Dados da carteira, imagens da conta e identificadores pessoais omitidos. As combinações abaixo consolidam as rodadas de diagnóstico e repetição após ajustes.

| Ambiente | Tarefa e critério | Observação |
| --- | --- | --- |
| 390 × 844 · Papel quente | Encontrar conta, tema e agenda sem rolar horizontalmente | Mais abre com preferências e Fechar no topo. As cinco abas de Notícias ocupam duas linhas a 100%. IR encontra Imposto de Renda. Agenda abriu o detalhe e retornou. |
| 390 × 844 · Grafite sóbrio | Alterar escala depois do tema e fechar a folha longa | A escolha pelo Mais sobreviveu à mudança para 200%. Foi possível voltar a 100%, buscar a agenda e ler data e tipo do evento. |
| 1200 × 900 · Papel quente | Usar busca por teclado sem apagar a consulta local | Ctrl+K sobre o filtro de Notícias, Esc, busca sem acento e retorno ao mesmo trecho. Na amostra, AAPL reduziu 104 notícias para 8 e a lista continuou filtrada. O link direto abriu a agenda com 25 eventos. |
| 1200 × 900 · Grafite sóbrio | Preservar preferências ao redimensionar e recarregar | Tema e escala de 200% persistiram. Marca compacta no lugar do nome cortado. IR abriu como opção de navegação e a agenda permitiu abrir e fechar um evento. |

## Problemas reproduzidos e correções

1. A 320 dp e 200%, Conta começava aproximadamente em y=1108 no perfil comum e y=1208 no administrativo. A folha agora mantém Fechar fixo e põe preferências antes dos destinos. Os percentuais quebram em linhas. Mantida a ordem relativa das seções conforme [decisões](decisoes.md).
2. O filtro de comandos exibia Administração sem permissão. O roteador fornece a mesma condição à navegação e à busca. O controle da página continua independente. A consulta IR antes correspondia ao trecho final de “abrir”. Um destino exato agora precede ações e posições parciais. Consultas de mercado permanecem disponíveis para tickers.
3. O tema local podia ser substituído pelo tema anterior do perfil quando outra preferência era salva. As três entradas agora usam a mesma atualização do perfil. A escala e o tema originais foram restaurados após os testes.
4. O foco após o fechamento podia cair em Notícias a 200%. O botão do cabeçalho recebe foco antes da abertura. O atalho de teclado mantém a origem no campo em uso. O teste verifica o nó de foco após o fechamento.
5. A busca abre o calendário sobre a origem. O endereço /noticias?tab=calendario permite entrar diretamente. A troca entre abas mantém o feed montado. Eventos reais tinham datas. A ausência foi simulada em market_news_focus_treasury_calendar_test.dart com a indicação “Data a confirmar”.
6. Risco e Visão Geral esclarecem os indicadores no contexto. FIRE explicita o poder de compra. Os textos não alteram as fórmulas. A compreensão efetiva ainda requer pesquisa.

## Alcance das evidências

- navigation_phase4_test.dart cobre 320, 360, 390, 679, 680, 767, 768, 1039, 1040, 1200 e 1440 dp nos dois temas, incluindo texto a 200% em 320. Exercita os dois perfis em Mais, restrição na busca, retorno pelo mecanismo de voltar do Flutter e teclados simulados.
- account_a11y_menu_test.dart verifica o envio da preferência de tema e a troca de escala. Os testes não comprovam sincronização entre aparelhos distintos.
- 2.1 e 3.1 continuam parciais. Aplicar o roteiro de descoberta e compreensão com participantes antes de reagrupar destinos. A análise técnica não mede sucesso humano.
- 3.2 requer macOS real com ⌘K. 3.3 requer leitor de tela, aparelho e sessão comum real. A conta disponível era administrativa. Não houve alteração de permissões.
- Esta rodada usa navegador responsivo e testes Flutter. Não houve nova inspeção manual do Widgetbook, teclado virtual, VoiceOver ou TalkBack. As quatro pendências da fase 3 constam no [fechamento da frente](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md). Gaps de API permanecem na etapa 2.

## Repetição final

- Fechar busca por toque devolveu o foco a Buscar ativo ou seção em 390 e 1200 dp, em Papel quente a 100% e Grafite sóbrio a 200%. A busca IR exibiu o destino fiscal nas quatro combinações.
- No desktop, a sequência agenda → Risco e Metas → FIRE seguida de dois comandos Voltar do navegador devolveu primeiro Risco e depois a agenda com eventos. O link antigo /explore?ticker=CMIG4 chegou a /explorar?ticker=CMIG4 com o ativo disponível no resultado.
- A compilação Web passou. A suíte completa com PHASE2_LIMITS=true passou em 1.406 testes, incluindo os 32 da navegação. A análise apontou uma asserção de nulidade redundante no tooltip, removida na revisão final.
