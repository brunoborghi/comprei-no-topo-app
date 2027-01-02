# Tarefas

Quatro ondas. A parte da API está na mudança `esteira-rapida` de `comprei-no-topo-api`. As decisões citadas (D, T) estão em [proposal.md](proposal.md). As seções citadas são de [design.md](design.md).

**Antes de começar qualquer onda:** `git fetch` e conferir a distância até `origin/main`.

**Toda onda termina com** `node --test tool/ci/*.test.cjs`, `flutter analyze` e a CI do próprio PR verde.

## Onda 1. Medir e liberar o merge (sozinha)

- **Arquivos:** `tool/ci/measure.cjs`, `docs/guias/esteira.md`, `.github/workflows/deploy-web-render.yml`.
- **Saída:** linha de base gravada, aviso de `main` quebrada funcionando, ruleset sem a exigência.

- [x] 1.1 `tool/ci/measure.cjs` conforme a seção 7. Rodar para os dois repositórios e gravar a saída em `docs/guias/esteira.md` como linha de base, com a data.
- [x] 1.2 Job `alert` em `deploy-web-render.yml` conforme a seção 2 ("Aviso de `main` quebrada"). Criar o rótulo `main-quebrada`.
- [x] 1.3 Provar o aviso num ramo de teste com `workflow_dispatch`: forçar `verify` a falhar, conferir a issue; rodar de novo passando, conferir o fechamento. Feito em 02/01/2027, com um ramo descartável sem o job de publicação (issue 225).
- [x] 1.4 (feito em 02/01/2027, com a autorização do titular; só esse campo mudou nos dois rulesets, e PRs atrás da main com a CI verde passaram a constar como prontos) **Depois** de 1.2 na `main` e da tarefa 1.2 da API: mudar `strict_required_status_checks_policy` para `false` no ruleset `protect-main` dos dois repositórios. É configuração do GitHub: pedir a autorização do titular antes, mostrar o ruleset antes e depois.
- [x] 1.5 (conferido em 02/01/2027 com os PRs 220, 223 e 229 do app e 172 da API, integrados atrás da `main`: o deploy registrou "o código do merge difere do PR", que é a condição anterior à citada aqui, rodou a verificação inteira e publicou) Conferir com um PR atrás da `main`: o merge é aceito, `reuse` responde "o PR não continha a main atual", `verify` roda inteiro e o deploy publica.

## Onda 2. CI seletiva, grupos balanceados e imagens (uma sessão no app; a API em paralelo)

- **Arquivos:** `tool/ci/changed.cjs`, `tool/ci/changed.test.cjs`, `tool/ci/test-shards.cjs`, `tool/ci/test-shards.test.cjs`, `tool/ci/test-timings.json`, `.github/workflows/ci-pr.yml`, `.github/workflows/update-goldens.yml`, `docs/guias/esteira.md`, `AGENTS.md`, `.agents/rules/05-testing-and-quality.md`.
- **Depende de:** onda 1.
- **Saída:** PR só de documentação termina em 1 min; grupos de teste com 20% ou menos de diferença.

- [x] 2.1 `tool/ci/changed.cjs` e o teste, com as listas e os casos da seção 3.
- [x] 2.2 `ci-pr.yml`: job `changes`; condições em `static`, `unit`, `golden`, `integration` e `android`; o job `web` some e o passo dele entra em `integration`. Acrescentar `changed.test.cjs` ao passo que já roda `reuse-verification.test.cjs`.
- [x] 2.3 Job final `ci`: aceitar `skipped` só no que `changes` dispensou (seção 3). O nome do check não muda.
- [x] 2.4 (PRs 230, 231 e 232, em 02/01/2027) Provar com três PRs de teste: só `docs/`; `docs/` mais um arquivo de `lib/`; um arquivo de `android/`. Anotar os jobs que rodaram em `docs/guias/esteira.md`.
- [x] 2.5 `test-shards.cjs`: divisão por duração e o modo `timings` (seção 4). Testes: mesma entrada dá a mesma divisão; arquivo sem tempo recebe a mediana; a união dos grupos é a lista inteira, sem repetição.
- [x] 2.6 Gerar o primeiro `tool/ci/test-timings.json` com o artefato `flutter-tests-<sha>` de uma execução recente da `main`. (Usado o do último PR integrado: na `main` a verificação é reaproveitada e não gera relatório.)
- [x] 2.7 Diagnóstico das 20 falhas mais recentes de `Reference Images` (seção 5), em `docs/guias/esteira.md`.
- [x] 2.8 (provado em 02/01/2027; o desenho mudou depois da prova, ver a seção 5) `update-goldens.yml` conforme a seção 5. Provar num ramo de teste com uma imagem alterada de propósito.
- [x] 2.9 `AGENTS.md`, invariante 7, e a regra 05: rodar os verificadores Node e `flutter analyze` antes do push; um push por rodada de correção. Hoje 39 de 200 execuções são canceladas por push seguido.
- [x] 2.10 `docs/guias/esteira.md`: como a CI decide o que roda, como atualizar os tempos, como redesenhar as imagens, o que fazer com a issue `main-quebrada`.

## Onda 3. Ensaio de compilação agrupada (sozinha)

- **Arquivos:** `tool/ci/test-shards.cjs`, `tool/ci/unbundled.txt`, `.github/workflows/ci-pr.yml`, `.gitignore`, `docs/guias/esteira.md`.
- **Depende de:** onda 2.
- **Saída:** a compilação agrupada adotada nos quatro grupos, ou o ensaio descartado com os números.

- [x] 3.1 Modo `bundle` e a adaptação do `check` (seção 6).
- [x] 3.2 Rodar o grupo 0 agrupado, cinco vezes, num ramo. Anotar tempo e falhas. (Feito três vezes: 13 execuções do grupo 0 e 3 de cada um dos outros, 22 ao todo, sem falha. Números em `docs/guias/esteira.md`.)
- [x] 3.3 Critério da seção 6. O critério não foi atingido: queda de 31% a 35%, contra 40%, sem nenhuma falha em 22 execuções. O titular decidiu adotar assim mesmo, em 02/01/2027. Aplicado aos quatro grupos; `test-timings.json` refeito com os relatórios agrupados; os quatro grupos ficam, porque nenhum caiu abaixo de 3 min.

## Onda 4. Fecho (sozinha)

- **Depende de:** ondas 2 e 3 na `main` há três dias, e a onda 3 da API.

- [ ] 4.1 (medição preliminar de 02/01/2027 em `docs/guias/esteira.md`; a que fecha é a partir de 05/01/2027) `measure.cjs` nos dois repositórios. Comparar com as metas da seção 1 em `docs/guias/esteira.md`.
- [ ] 4.2 Conferir o critério de D2: se a espera por máquina passou de 60 s no percentil 90, levar a assinatura do GitHub Pro ao titular, com o plano atual da conta, o preço conferido na hora e o ganho esperado. Se não passou, registrar que o Pro não se justifica.
- [x] 4.3 `README.md`: trocar a descrição da esteira pelo link para `docs/guias/esteira.md`. Se `documentacao-do-produto` já reorganizou `docs/`, o arquivo vai para o lugar novo.
- [ ] 4.4 Aplicar o delta em `openspec/specs/repo-governance-and-cicd/spec.md` e arquivar.
