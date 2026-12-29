## 1. Preparação

- [x] 1.1 Ler AGENTS.md, proposta, design, deltas e referências da fase. Conferir contratos e testes existentes. Registrar estado inicial e cenários já atendidos com evidência.

## 2. Execução da fase 1

- [x] 2.1 Reproduzir dupla ativação, resposta após troca de conta, gravação seguida de falha de atualização e tentativa idêntica legítima em bloc_test. Conferir quantidade de lançamentos e associação do Desfazer.
- [ ] 2.2 Cobrir contratos V10 em dados congelados e reproduzir V15 via busca e abertura direta antes de editar o seletor.

## 3. Pendências do plano original

- [x] 3.1 Origem 1.1 Engenharia e QA — reproduzir 01 com resposta tardia, dupla ativação, falha, sucesso parcial e duas operações iguais consecutivas. Verificar contagem no extrato.
- [x] 3.2 Origem 1.2 Engenharia — atrelar confirmação, erro e Desfazer à tentativa e remover aviso antecipado.
- [x] 3.3 Origem 1.3 Engenharia — implementar matriz de estados 02 e testar desconexão, troca de conta e carteira encerrada.
- [x] 3.4 Origem 1.4 Design e engenharia — corrigir ação 03 em IR e testar cancelamento sem gravação.
- [ ] 3.5 Origem 4.4 QA — validar V04 com quantidade vazia, atalho explícito, cancelamento, falha e confirmação em ambiente isolado.
- [ ] 3.6 Origem 5.5 P0 · V15 — reproduzir em build publicado equivalente, capturar erro sem dados pessoais e cobrir abertura, troca de abas, redimensionamento e falha recuperável.
- [x] 3.7 Origem 5.6 P0 · V10 — rastrear nulo e zero do contrato até o cartão, aplicar formatador comum e comparar ordem e contagem com dados congelados.
- [ ] 3.8 Origem 6.4 DS05–06 — validar tentativa única, montagem e recuperação de painéis, teclado virtual e foco em registro e arquivos.

## 4. Aceite e continuidade

- [ ] 4.1 Executar a matriz de design.md e as regressões dos cenários de specs/. Rodar flutter analyze e flutter test nas suítes afetadas. Documentar falhas preexistentes separadamente.
- [x] 4.2 Registrar evidências anonimizadas nesta pasta e atualizar o comparativo e o piloto quando aplicável. Sincronizar apenas os itens de origem comprovados. Deixar impedimentos em aberto e justificar itens não aplicáveis.
- [x] 4.3 Executar `openspec validate ux-phase-1-transaction-integrity --strict` e revisar o diff antes de encerrar.

## Evidências e pendências — 23/12/2026

[Relatório de execução e regressão](evidencias.md). Os itens marcados representam verificação automatizada nesta cópia do checkout, não homologação em produção. 2.2 permanece aberto porque V15 não foi reproduzido na fixture anterior à mudança; 3.5 e 3.6 dependem de ambiente isolado autenticado e build publicado equivalente; 3.8 e 4.1 dependem da verificação manual de foco, teclado, dispositivos e sessão autenticada. Não avançar para fase 2 como se a homologação estivesse encerrada.
