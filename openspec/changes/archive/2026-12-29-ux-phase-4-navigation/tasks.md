## 1. Preparação

- [x] 1.1 Ler AGENTS.md, proposta, design, deltas e referências da fase. Conferir contratos e testes existentes. Registrar estado inicial e cenários já atendidos com evidência.

## 2. Execução da fase 4

- [ ] 2.1 Mapear destinos por perfil, avaliar busca e agrupamentos de Mais com usuários e registrar decisão antes de editar menus.
- [x] 2.2 Testar rotas diretas, voltar do sistema, teclado, restauração de posição e filtros após abrir detalhes e transição celular/desktop.

## 3. Pendências do plano original

- [ ] 3.1 Origem 3.1 Produto — testar agrupamentos 08 e linguagem 09 antes de mudar o menu.
- [ ] 3.2 Origem 4.5 QA — validar atalho de busca no Windows e macOS e conferir a legenda em cada sistema.
- [ ] 3.3 Origem 5.10 P1 · V13–V14 — conferir conta, tema, fechamento, foco e leitura assistiva a 200%, com e sem acesso administrativo.
- [x] 3.4 Origem 5.11 P2 · V09 — testar descoberta de calendário, ausência de data e retorno ao item do feed.

## 4. Aceite e continuidade

- [x] 4.1 Executar a matriz de design.md e as regressões dos cenários de specs/. Rodar flutter analyze e flutter test nas suítes afetadas. Documentar falhas preexistentes separadamente.
- [x] 4.2 Registrar evidências anonimizadas nesta pasta e atualizar o comparativo e o piloto quando aplicável. Sincronizar apenas os itens de origem comprovados. Deixar impedimentos em aberto e justificar itens não aplicáveis.
- [x] 4.3 Executar `openspec validate ux-phase-4-navigation --strict` e revisar o diff antes de encerrar.

## Controle de aceite

Consultar [decisões](decisoes.md) e [resultados por ambiente](homologacao.md). Os itens de pesquisa, macOS nativo e tecnologia assistiva exigem evidência adicional. As quatro homologações anteriores permanecem no [fechamento da fase 5](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md).
