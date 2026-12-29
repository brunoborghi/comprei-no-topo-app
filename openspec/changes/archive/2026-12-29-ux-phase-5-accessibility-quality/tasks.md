## 1. Preparação

- [x] 1.1 Ler AGENTS.md, proposta, design, deltas e referências da fase. Conferir contratos e testes existentes. Registrar estado inicial e cenários já atendidos com evidência.

## 2. Execução da fase 5

- [ ] 2.1 Preparar roteiro de registro, recuperação, conferência, busca e retorno. Definir sucesso, ajuda, tempo e falhas. Agendar primeira rodada com a fase 3 e retestar problemas na segunda.
- [ ] 2.2 Medir contraste de textos e controles nos estados reais, navegação por Tab, Shift+Tab e Escape, semântica mascarada, redução de movimento e foco com teclado virtual.
- [ ] 2.3 Executar testes Flutter e inspeções reais com TalkBack no Android e VoiceOver no iOS. Registrar dispositivo, sistema e impedimentos. Verificar a galeria V01–V15.

- [x] 2.4 Retomar a revisão de acessibilidade da fase 2, incluindo marca no menu lateral, navegação e recuperação dos cinco fluxos.

## 3. Pendências do plano original

- [ ] 3.1 Origem 3.2 QA — verificar 320, 360, 679/680, 1039/1040 e 1440, teclado virtual, zoom, contraste, TalkBack, VoiceOver e teclado desktop. Aplicar em cada entrega desde P0.
- [ ] 3.2 Origem 3.3 Design — conduzir segunda rodada, documentar falhas por tarefa e repetir testes críticos após ajustes.
- [ ] 3.3 Origem 3.4 Produto — estabelecer linha de base, validar privacidade da medição e comparar resultados conforme design.md.
- [ ] 3.4 Origem 5.12 Ampliar a revisão visual da galeria além da amostra V10 e homologar as propostas no Flutter Android e iOS com dados sintéticos e nos dois temas.

## 4. Aceite e continuidade

- [x] 4.1 Executar a matriz de design.md e as regressões dos cenários de specs/. Rodar flutter analyze e flutter test nas suítes afetadas. Documentar falhas preexistentes separadamente.
- [x] 4.2 Registrar evidências anonimizadas nesta pasta e atualizar o comparativo e o piloto quando aplicável. Sincronizar apenas os itens de origem comprovados. Deixar impedimentos em aberto e justificar itens não aplicáveis.
- [x] 4.3 Executar `openspec validate ux-phase-5-accessibility-quality --strict` e revisar o diff antes de encerrar.

## Homologação final da frente · pendências transferidas da fase 3

Executar antes do encerramento da frente. [Critérios de origem](../2026-12-29-ux-phase-3-core-journeys/aceite-fase-3.md).

- [ ] H3.2.3 Validar com participantes a compreensão de linguagem e horizontes.
- [ ] H3.3.1 Executar 04 a 07 em 360 e 1440 nos dois temas, com registro anônimo por tarefa.
- [ ] H3.3.7 Verificar V01 a V06 em aparelhos com teclado virtual, rotação, máscara e lançamento contextual.
- [ ] H3.4.1 Completar a matriz em aparelho, inclusive pinça, e anexar resultados por plataforma.

## Homologação final da frente · pendências da fase 4

[Origem](../2026-12-29-ux-phase-4-navigation/homologacao.md) · [Roteiro das duas rodadas](roteiro.md)

- [ ] H4.2.1 Medir descoberta dos destinos pelos dois perfis com participantes.
- [ ] H4.3.1 Comparar agrupamentos 08 e linguagem 09 antes de alterar os menus.
- [ ] H4.3.2 Confirmar ⌘K, legenda e retorno de foco no macOS real.
- [ ] H4.3.3 Confirmar Mais e Conta a 200% com leitores de tela nos dois perfis reais.

## Evidências e bloqueios

[Matriz de execução e limites](homologacao.md). A pesquisa com participantes, os ciclos de medição e a validação em dispositivos continuam em aberto. As etapas de código não encerram as pendências humanas.
