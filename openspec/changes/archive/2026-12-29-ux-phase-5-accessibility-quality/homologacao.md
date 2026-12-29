# Homologação técnica da fase 5

Flutter 1.0.0+1 · Web local em Windows · navegador integrado com sessão administrativa. Os registros descrevem tarefas e resultados sem dados da carteira. A versão do pacote permaneceu a mesma. Identificamos as rodadas por mudança e compilação local. A referência é o aceite da fase 4. A inspeção de navegador responsivo não representa o sistema operacional móvel.

## Diagnóstico e repetição

| Local | Evidência anterior | Ajuste e critério |
| --- | --- | --- |
| Navegação | Leitura duplicada de Início, Mais, destinos, busca, máscara e recolhimento. Marca identificava só o produto. | Um nome por botão, preservando etiqueta visual, ação, seleção e dica. Marca indica Visão Geral mesmo quando recolhida. Botão + identificado como Lançar. |
| Controles | Marca com 28 dp de altura, recolhimento com 32 e expansão com 36. | Alvos de 44 dp ou mais. Os ícones preservam seu tamanho. Movimento reduzido elimina a transição de largura do menu. |
| Busca local | Campo vazio repetia o texto de exemplo na árvore. | Usar a dica quando vazio e manter o nome ao preencher. |
| Privacidade | PrivacyMaskText pronunciava os caracteres da máscara. | Nome Valor protegido. Regressão com valor sintético ausente da árvore e cotação pública preservada. |
| Primeiro registro | Na primeira suíte ampliada, 1.448 passaram e dois casos falharam. Em 360 dp, 294 dp úteis, a prévia excedia a linha em 10 dp nos dois temas. | Identificação acima da cotação em largura curta ou fonte ampliada. Valor e ação podem ocupar linhas diferentes. Botão Usar nomeia a cotação de referência. |
| Saída de modais | Escape deixava Arquivos e Lançamento abertos com barreira não dispensável. | O atalho pede retorno à rota atual. PopScope mantém o bloqueio durante gravação. Cancelar continua separado da saída pelo sistema. |

## Contraste efetivo de pares sólidos

Razão pela luminância relativa sRGB, (L maior + 0,05) / (L menor + 0,05). Limiares de regressão de 4,5 para texto e 3 para foco. Cores resolvidas dos temas Flutter e do botão da busca. Escopo limitado aos pares abaixo, sem extrapolar para pixels de gráficos, imagens ou camadas translúcidas.

| Par | Papel quente | Grafite sóbrio |
| --- | --- | --- |
| Contorno de foco sobre controle do cabeçalho | 1,92 antes, **8,79** agora | 9,10 |
| Texto secundário sobre controle do cabeçalho | 7,89 | 8,17 |
| Texto secundário sobre cartão | 7,25 | 8,17 |
| Lançar sobre botão violeta | 5,70 | 5,70 |

O cabeçalho continua escuro no tema claro. A cor de foco geral #5B2BB8 sobre #221F28 tinha contraste insuficiente. O foco da navegação usa o token local #C4B5FD. A paleta das demais superfícies permanece intacta.

## Rastreabilidade

- navigation_phase4_test.dart verifica nomes, foco, contraste, áreas de toque, redução de movimento e as regressões de teclado. A matriz de navegação cobre 320, 360, 390, 679, 680, 767, 768, 1039, 1040, 1200 e 1440 dp nos dois temas. Os novos testes de área de toque usam sete dessas larguras.
- privacy_mask_text_and_shell_test.dart e personal_figures_mask_test.dart verificam a separação entre valores pessoais e indicadores públicos com dados sintéticos.
- portfolio_assets_dividends_depth_test.dart cobre primeiro registro simulado, espera, confirmação, posição e mercado, Meus Ativos, recuperação e Extrato. A extensão inclui 360 e 1440 dp. ux_phase_1_surfaces_test.dart cobre venda, arquivos e saída sem envio. As duas suítes juntas passaram em 101 testes.
- A galeria sintética foi exercitada em 390 e 1200 nos dois temas. Nos 60 estados de V01–V15 havia duas colunas ou quadros empilhados com conteúdo e sem excesso horizontal superior a 1 px no contêiner de cada artigo. A verificação estrutural não certifica leitura, recortes internos ou equivalência nativa de cada quadro.

## Pendências e critérios de encerramento

| Origem | Evidência parcial | O que falta |
| --- | --- | --- |
| H3.2.3 | Roteiro 05, 06 e 09 | Participantes interpretarem linguagem e horizontes |
| H3.3.1 | Regressões sintéticas e inspeção Web | Medir 04–07 por participante, largura e tema |
| H3.3.7 | Abertura contextual, máscara e cancelamento | V01–06 em aparelho com rotação, teclado e foco no primeiro erro |
| H3.4.1 | Limites de largura no Flutter | Completar matriz física com pinça e restauração |
| H4.2.1 e H4.3.1 | Permissões simuladas, tarefas 08 e 09 preparadas | Descoberta e compreensão antes de reagrupar |
| H4.3.2 | Ctrl+K no Windows e Meta no teste Flutter | Atalho nativo em macOS |
| H4.3.3 | Perfis em testes e administração autenticada | Sessão comum real e leitura assistiva a 200% nos dois perfis |

Flutter devices detectou Windows, Chrome e Edge. Android e iOS não estavam disponíveis. Não houve homologação de TalkBack, VoiceOver ou teclado virtual em aparelho. Rodadas de pesquisa e linha de base seguem abertas conforme [protocolo](roteiro.md). Nenhuma instrumentação foi ativada. Preservar [gaps de API da etapa 2](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-consolidada.md).

## Aplicação autenticada · primeira repetição após correções

| Fluxo | 390 Papel | 390 Grafite | 1200 Papel | 1200 Grafite |
| --- | --- | --- | --- | --- |
| Visão Geral, ocultar e reexibir | OK | OK | OK | OK |
| Busca, Ctrl+K, Tab, Shift+Tab, Escape | OK | OK | OK | OK |
| Importar → Exportar → Importar → Escape | OK | OK | OK | OK |
| Meus Ativos, lançamento contextual e saída sem envio | OK | OK | OK | OK |

390 × 844 e 1200 × 900. Cada OK refere-se à tarefa da linha. Nenhum arquivo pessoal foi selecionado. A conta disponível tinha posições. Não foi esvaziada para simular primeiro acesso.

- Na Visão Geral houve 37 ocorrências de proteção na árvore. A cotação pública do dólar permaneceu disponível. No desktop claro passaram de 19 para 1 as quantias em reais com centavos detectadas. A checagem textual isolada não cobre gráficos, outras moedas nem todas as dicas.
- Na busca, Tab chegou a Fechar busca e Shift+Tab retornou ao campo. O menu recolhido continuou oferecendo Visão Geral e a ação de expandir. Depois de alguns retornos do lançamento a árvore indicou o contêiner da página, sem confirmar o foco no botão contextual em todos os casos.
- Em 360 Grafite, logo após trocar de Proventos para Meus Ativos, o primeiro Escape não fechou a folha. Tab e Escape fecharam. A abertura passou a solicitar foco no botão Cancelar ou Fechar. Em Proventos as abas foram reduzidas a Análise, Extrato e Mapa anual conforme 06.
- Os testes de venda usam uma obstrução simulada de 280 dp em 320 e 390. O teste de 320 usa texto a 200%. A primeira operação confirmada e o bloqueio de saída durante gravação foram simulados, sem operação real.

## Repetição de aceite

- Em 360 e 1440 nos dois temas, a sessão autenticada percorreu Análise → Mapa anual → Extrato → Análise. A máscara produziu 41 ocorrências de proteção no recorte de Proventos e nenhum valor monetário com centavos detectado. A troca para Meus Ativos, seguida de abertura contextual e Escape, passou nas quatro combinações.
- Na etapa seguinte o botão da posição ganhou foco próprio. O teste Flutter filtra a lista, abre o lançamento, fecha por Escape, compara a identidade do foco e confere a permanência da seleção. Na aplicação autenticada conferimos o nome do botão de origem, foco em Cancelar e retorno ao mesmo ativo após Escape. Resultado de 8 em 8 em 360, 390, 1200 e 1440 dp nos dois temas. Os modais de arquivos também foram repetidos com sucesso em 390 e 1200 nos dois temas.
- Na amostra visual da galeria conferimos V06 claro em desktop com cotação e posição separadas, V04, V13, V14 e V15 em Grafite móvel com campos, prioridades, destinos e recuperação. V13 é proposta para pesquisa, sem decisão de alterar agrupamentos. A galeria não substitui a execução do Flutter.
- Revisão 2.4 inclui marca, navegação e repetição dos testes de recuperação de Explorar, Meus Ativos, Extrato, Notícias e Calendário conforme [fase 2](../2026-12-23-ux-phase-2-design-system/homologacao.md). Falhas e atrasos foram simulados localmente. Leitura de erros pelos leitores nativos ainda requer aparelhos.
- Comandos de reprodução no repositório Flutter — `flutter test --dart-define=PHASE2_LIMITS=true --no-pub -r expanded`, `flutter analyze --no-pub` e `flutter build web --no-pub --output build/ux-review --no-web-resources-cdn --no-wasm-dry-run`. A suíte completa passou em 1.450 testes. A revisão estática final motivou verificar a montagem diretamente no contexto antes de restaurar o foco.
