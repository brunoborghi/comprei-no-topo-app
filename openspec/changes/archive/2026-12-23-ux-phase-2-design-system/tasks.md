## 1. Preparação

- [x] 1.1 Ler AGENTS.md, proposta, design, deltas e referências da fase. Conferir contratos e testes existentes. Registrar estado inicial e cenários já atendidos com evidência.

## 2. Execução da fase 2

- [x] 2.1 Inventariar lacunas por grupo no catálogo. Documentar tokens, botões, formulários, tabelas, KPIs, gráficos, navegação, mensagens e sobreposições com exemplos e estados desabilitado, foco e erro.
- [x] 2.2a Biblioteca do roadmap — organizar os oito grupos em português e isolar as telas históricas das propostas. Ver [matriz](evidence.md#biblioteca-do-roadmap-22).
- [x] 2.2b Implementar os exemplos interativos de ações, formulário, navegação, paginação, recuperação e sobreposições. Rodar test/widgetbook, test/core/widgets e test/features/portfolio_assets_dividends_depth_test.dart.
- [x] 2.2c Homologar o uso dos controles nas jornadas reais. Registrar 5 telas × 2 larguras × 2 temas com sessão autenticada, teclado e lista rolada conforme 3.5–3.6. Registrar consumidores e lacunas antes de promover componentes em todas as telas.
- [x] 2.3 Registrar decisão sobre cada skeleton. Se aprovado, validar primeiro Explorar com conteúdo real e redução de movimento antes de expandir.

- [x] 2.4 Revisar os oito grupos com referência Carbon e aplicar os padrões compartilhados.
- [x] 2.5 Integrar os gráficos ao produto e apresentar doze exemplos no Widgetbook.
- [x] 2.6 Gerar matriz com 39 exemplos em quatro configurações e testar integridade das séries. Ver [roteiro](carbon.md).

- [x] 2.7 Promover CntAreaSkeleton nas cinco superfícies e mover exemplos para Feedback.

- [x] 2.8 Publicar raios por superfície e verificar a largura completa dos cabeçalhos ordenáveis.

## 3. Pendências do plano original

- [x] 3.1 Origem 6.5 DS04 — implementar seleção acessível e testar alvo real de toque, inclusive em densidade compacta.
- [x] 3.2 Origem 6.6 Ampliar Widgetbook com casos financeiros, larguras e escalas do contrato. Verificar as quatro paletas com fixtures locais.
- [x] 3.3 Origem 6.7 Revisar adoção de tipografia, componentes de máscara, documentação de temas e navegação, usos e licenças de gráficos antes de remover dependências.
- [x] 3.4 Origem 6.8 Comparar custo e regressões de uma biblioteca alternativa apenas se o piloto revelar lacuna funcional.
- [x] 3.5 Origem 7.2 QA — repetir no build atualizado e autenticado as cinco áreas × duas larguras × Papel quente e Grafite. Com página rolada, aplicar filtro, buscar termo sem resultado e limpar rapidamente. Conferir toque único, contagem, filtros, teclado, retorno e ausência de salto. Registrar os 20 resultados.
- [x] 3.6 Origem 7.3 Design e QA — na mesma rodada, testar alinhamento de cabeçalho e ações, seta de ordenação, paginação ou carregamento progressivo, labels, espaçamento e foco nas superfícies aplicáveis. Registrar exceções por tela.
- [x] 3.7 Origem 7.5 Integrar os cinco skeletons e combinar a verificação autenticada de conteúdo com injeção controlada de atraso, falha e recuperação nas páginas. A revisão adicional de acessibilidade passa à fase 5.

- [x] 3.8 Tratar a distinção entre falha, vazio e dados anteriores em Calendário, Notícias, Extrato e Meus Ativos. Reproduzir os cenários de [homologação](homologacao.md) com falhas isoladas e testar a recuperação.

## 4. Aceite e continuidade

- [x] 4.1 Executar a matriz de design.md e as regressões dos cenários de specs/. Rodar flutter analyze e flutter test nas suítes afetadas. Documentar falhas preexistentes separadamente.
- [x] 4.2 Registrar evidências anonimizadas nesta pasta e atualizar o comparativo e o piloto quando aplicável. Sincronizar apenas os itens de origem comprovados. Deixar impedimentos em aberto e justificar itens não aplicáveis.
- [x] 4.3 Executar `openspec validate ux-phase-2-design-system --strict` e revisar o diff antes de encerrar.

## Estado da entrega — 2026-12-23

- Rodada inicial de inventário e testes na cópia isolada; ver [evidências](evidence.md).
- Item 3.4: não aplicável nesta rodada (nenhuma lacuna comprovada que justifique trocar a biblioteca). Não há nova dependência.
- [Matriz autenticada e limitações](homologacao.md). 2.2c, 3.5 e 3.6 têm evidência funcional, inspeção visual amostral e regressões automatizadas.
- A matriz de recuperação cobre vinte combinações. Ver [fechamento](homologacao.md). A suíte ampliada e a análise passaram.
