## Retomada em outros chats

Cada change abaixo concentra a execução de sua fase. Este documento mantém o histórico e o índice das tarefas de origem. Evitar executar o plano central em paralelo com as fases. Mantê-lo disponível até reconciliar os resultados das cinco changes.

| Fase e tarefas | ID OpenSpec | Origem |
| --- | --- | --- |
| 1 · [Integridade das operações](../2026-12-29-ux-phase-1-transaction-integrity/tasks.md) | `ux-phase-1-transaction-integrity` | 1.1, 1.2, 1.3, 1.4, 4.4, 5.5, 5.6, 6.4 |
| 2 · [Consolidação do Design System](../2026-12-23-ux-phase-2-design-system/tasks.md) | `ux-phase-2-design-system` | 6.5, 6.6, 6.7, 6.8, 7.2, 7.3, 7.5 |
| 3 · [Readequação das jornadas principais](../2026-12-29-ux-phase-3-core-journeys/tasks.md) | `ux-phase-3-core-journeys` | 2.1, 2.2, 2.3, 2.4, 4.2, 4.3, 5.7, 5.8, 5.9 |
| 4 · [Arquitetura da informação e navegação](../2026-12-29-ux-phase-4-navigation/tasks.md) | `ux-phase-4-navigation` | 3.1, 4.5, 5.10, 5.11 |
| 5 · [Acessibilidade, usabilidade e qualidade](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md) | `ux-phase-5-accessibility-quality` | 3.2, 3.3, 3.4, 5.12 |

No repositório Flutter, substituir ID pelo identificador da tabela e usar `openspec instructions apply --change ID --json` para consultar o roteiro. Em um novo chat, pedir “Implemente a change OpenSpec ID no comprei-no-topo-app. Leia os artefatos e as referências, execute as tarefas e os testes, registre evidências e atualize apenas os itens de origem validados.”

Executar 1 a 4 em sequência. Iniciar a preparação da fase 5 antes das mudanças quando possível e concluir a homologação após a fase 4. A validação dos artefatos pelo CLI não comprova implementação.

## Plano de execução consolidado

**Objetivo** — permitir que a pessoa consulte, interprete e registre movimentações com segurança, sem perder contexto, em qualquer largura ou tema. Usar o Design System Flutter com IBM Carbon como referência de interação. Priorizar jornadas completas.

**Ponto de partida** — a auditoria autenticada, os 15 recortes, o inventário e o piloto de Explorar já existem. A tarefa 6.9 registra a rodada autenticada anterior. A última correção do Extrato passou por testes automatizados. Sua homologação manual está separada em 7.2. O skeleton continua em avaliação.

| Ordem proposta | Trabalho e referências | Evidência para encerrar |
| --- | --- | --- |
| 1 · Integridade | 1.1–1.4, 4.4, 5.5–5.6 e 6.4. Começar pelo registro, seguir com erro versus vazio, venda em IR, importação e indicadores de Explorar. | Uma confirmação por gravação, rascunho recuperável, cancelamento sem efeito, importação operável, nulo e zero distintos em cartão e tabela. Reproduzir cada risco no código atual antes de alterar. |
| 2 · Fechar o piloto | 7.1–7.5, 6.5 e 4.5. Consolidar paginação, ordenação, ações, busca, filtros, seleção e estados de carga. | Matriz autenticada por tela e aceite explícito do skeleton antes de substituir o atual. |
| 3 · Jornadas principais | 2.1–2.4, 4.2–4.3, 5.7–5.10. Primeiro acesso e importação, visão geral, ativos, proventos, detalhes e ações globais. | Revisar cada fluxo com dados sintéticos, máscara, unidades, retorno e recuperação. Documentar a primeira rodada de uso. |
| 4 · Expansão | 3.1, 5.11–5.12 e 6.6–6.8. Navegação, linguagem, calendário, galeria, quatro paletas e plataformas nativas. | Validar descoberta e acessibilidade no Android e iOS. Avaliar outra biblioteca só diante de lacuna documentada. |
| Em cada entrega | 3.2–3.4. Começar a linha de base antes da mudança se houver autorização. | Verificar teclado, foco, escala, contraste e leitores de tela. Repetir tarefas críticas, registrar falhas e comparar ativação, recuperação e tempo de registro. |

**Regra de acompanhamento** — marcar a tarefa com evidência do cenário e da versão. Diferenciar teste automatizado, inspeção no Widgetbook, sessão autenticada no navegador e aparelho físico. Manter o comparativo anonimizado. Interromper expansão se houver gravação involuntária, sucesso falso ou exposição de valores mascarados.

[Diagnóstico e métricas](design.md) · [Auditoria](auditoria-responsiva.md) · [Comparativo](comparativo.html) · [Design System](design-system.md) · [Componentes](componentes.html) · [Piloto](pilot.md)

## Fase 1 — execução de 23/12/2026

Implementação e regressão automatizada em cópia do checkout local: [tarefas da fase](../2026-12-29-ux-phase-1-transaction-integrity/tasks.md) · [evidências e limitações](../2026-12-29-ux-phase-1-transaction-integrity/evidencias.md). Sincronizados 1.1–1.4 e 5.6 pelo resultado das fixtures. 4.4, 5.5 e 6.4 permanecem em aberto para QA autenticado/isolado, reprodução no build publicado e foco/teclado reais. O comparativo original é histórico; não representa capturas do build corrigido. Ainda não houve integração/publicação.

## 1. P0 — Integridade da interação

- [x] 1.1 Engenharia e QA — reproduzir 01 com resposta tardia, dupla ativação, falha, sucesso parcial e duas operações iguais consecutivas. Verificar contagem no extrato.
- [x] 1.2 Engenharia — atrelar confirmação, erro e Desfazer à tentativa e remover aviso antecipado.
- [x] 1.3 Engenharia — implementar matriz de estados 02 e testar desconexão, troca de conta e carteira encerrada.
- [x] 1.4 Design e engenharia — corrigir ação 03 em IR e testar cancelamento sem gravação.

## 2. P1 — Jornadas centrais

- [ ] 2.1 Design — prototipar 04 a 07 em 360 e 1440 px nos dois temas e executar primeira rodada do roteiro.
- [x] 2.2 Engenharia — ajustar vazio, revisão de arquivo e retorno ao primeiro registro. [Evidência da fase 3](../2026-12-29-ux-phase-3-core-journeys/primeiro-registro-e-busca.md).
- [x] 2.3 Engenharia — alinhar gráfico, cobertura, atualização e edição de metas aos cenários.
- [x] 2.4 Engenharia e QA — conferir proventos por mês e base, busca com destinos distintos e restauração de filtros. [Evidência da fase 3](../2026-12-29-ux-phase-3-core-journeys/primeiro-registro-e-busca.md).

## 3. P2 — Descoberta e validação

- [ ] 3.1 Produto — testar agrupamentos 08 e linguagem 09 antes de mudar o menu.
- [ ] 3.2 QA — verificar 320, 360, 679/680, 1039/1040 e 1440, teclado virtual, zoom, contraste, TalkBack, VoiceOver e teclado desktop. Aplicar em cada entrega desde P0.
- [ ] 3.3 Design — conduzir segunda rodada, documentar falhas por tarefa e repetir testes críticos após ajustes.
- [ ] 3.4 Produto — estabelecer linha de base, validar privacidade da medição e comparar resultados conforme design.md.


## 4. Evidências visuais e regressão

- [x] 4.1 Inspecionar V01 a V04 na sessão desktop autenticada e criar comparativo anonimizado.
- [x] 4.2 Design — confrontar V01 e V02 com protótipos em 390 e 1440 px, incluindo valores ausentes e sinais opostos.
- [x] 4.3 Engenharia — verificar V03 com zero, fração pequena, limite e excesso. Investigar status e arredondamento com dados sintéticos, sem alterar cálculo fiscal por inferência visual.
- [ ] 4.4 QA — validar V04 com quantidade vazia, atalho explícito, cancelamento, falha e confirmação em ambiente isolado.
- [ ] 4.5 QA — validar atalho de busca no Windows e macOS e conferir a legenda em cada sistema.

## 5. Rodada responsiva e tema grafite

- [x] 5.1 Inspecionar as dez rotas de entrada nas duas rodadas, registrar os perfis observados e verificar retorno da posição.
- [x] 5.2 Comparar a aba de importação em claro e grafite, alternar para Exportar e voltar, sem arquivos reais.
- [x] 5.3 Ampliar o HTML para 15 recortes e verificar a geração dos quadros nas seis larguras e três modos.
- [x] 5.4 Calcular contraste dos tokens opacos e executar as seis suítes locais descritas na auditoria.
- [ ] 5.5 P0 · V15 — reproduzir em build publicado equivalente, capturar erro sem dados pessoais e cobrir abertura, troca de abas, redimensionamento e falha recuperável.
- [x] 5.6 P0 · V10 — rastrear nulo e zero do contrato até o cartão, aplicar formatador comum e comparar ordem e contagem com dados congelados.
- [ ] 5.7 P1 · V01–V06 — corrigir cortes, manter bases e unidades, testar retorno, máscara, teclado aberto e lançamentos contextuais.
- [x] 5.8 P1 · V07–V08 — priorizar métricas disponíveis, distinguir espera e zero, documentar timestamps e testar gesto de escala.
- [x] 5.9 P1 · V11–V12 — identificar cenários e escopos, testar cancelamento de ação global somente em ambiente isolado.
- [ ] 5.10 P1 · V13–V14 — conferir conta, tema, fechamento, foco e leitura assistiva a 200%, com e sem acesso administrativo.
- [x] 5.11 P2 · V09 — testar descoberta de calendário, ausência de data e retorno ao item do feed.
- [ ] 5.12 Ampliar a revisão visual da galeria além da amostra V10 e homologar as propostas no Flutter Android e iOS com dados sintéticos e nos dois temas.


## 6. Design System e catálogo

- [x] 6.1 Inventariar os componentes e identificar pontos de sobreposição, dependências e alternativas de mercado.
- [x] 6.2 Preparar prévia HTML com dados sintéticos e executar os testes existentes do catálogo, toque e privacidade.
- [x] 6.3 DS01–03 — implementar piloto em Explorar com modelo de apresentação comum, ordenação estável e ausência explícita.
- [ ] 6.4 DS05–06 — validar tentativa única, montagem e recuperação de painéis, teclado virtual e foco em registro e arquivos.
- [x] 6.5 DS04 — implementar seleção acessível e testar alvo real de toque, inclusive em densidade compacta.
- [x] 6.6 Ampliar Widgetbook com casos financeiros, larguras e escalas do contrato. Verificar as quatro paletas com fixtures locais.
- [x] 6.7 Revisar adoção de tipografia, componentes de máscara, documentação de temas e navegação, usos e licenças de gráficos antes de remover dependências.
- [x] 6.8 Comparar custo e regressões de uma biblioteca alternativa apenas se o piloto revelar lacuna funcional.

- [x] 6.9 Validar o fluxo de busca e filtros nas cinco telas autenticadas em duas larguras e dois temas. Registrar desvios, correções e retestes em [pilot.md](pilot.md).

## 7. Fechamento do piloto e decisão sobre carregamento

- [x] 7.1 Reproduzir a limpeza rápida na página de Extrato e testar os componentes das cinco áreas antes e após o debounce em 390 e 1200 dp, nos dois temas. Ver [regressão](pilot.md#limpeza-rápida-da-consulta).
- [x] 7.2 QA — repetir no build atualizado e autenticado as cinco áreas × duas larguras × Papel quente e Grafite. Com página rolada, aplicar filtro, buscar termo sem resultado e limpar rapidamente. Conferir toque único, contagem, filtros, teclado, retorno e ausência de salto. Registrar os 20 resultados.
- [x] 7.3 Design e QA — na mesma rodada, testar alinhamento de cabeçalho e ações, seta de ordenação, paginação ou carregamento progressivo, labels, espaçamento e foco nas superfícies aplicáveis. Registrar exceções por tela.
- [x] 7.4 Criar comparação Atual, Proposta e Conteúdo no Widgetbook para cinco áreas. Testar geometria da amostra, pausa e redução de movimento nos dois temas e larguras.
- [x] 7.5 Skeletons integrados nas cinco áreas. Validação de conteúdo autenticado complementada por vinte cenários com falhas e atrasos injetados em testes Flutter.

### Retomada da fase 2 — 2026-12-23

[Estado e evidências técnicas](../2026-12-23-ux-phase-2-design-system/evidence.md): 6.5 seleção, foco e toque; 6.6 catálogo financeiro, quatro paletas, larguras e escalas; 6.7 revisão de adoção e licenças; 6.8 não aplicável (mantidos Cnt/Carbon e dependências existentes). [Matriz de 20 combinações autenticadas](../2026-12-23-ux-phase-2-design-system/homologacao.md). Os skeletons foram promovidos. A revisão adicional de acessibilidade passa à fase 5.