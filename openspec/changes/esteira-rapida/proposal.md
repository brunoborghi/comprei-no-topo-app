# Proposta: Esteira rápida (CI/CD)

## Por quê

A CI de PR ficou lenta para o ritmo atual: 195 PRs integrados no app e 164 na API em 14 dias. Medição de 01/01/2027, pela API do GitHub:

| Medida | App | API |
|---|---|---|
| Duração de uma CI de PR aprovada | 8 a 12 min | 5 a 12 min |
| Espera de um job por máquina | até 625 s | não medida |
| Jobs por PR | 10 (9 de trabalho e o final) | 6 |
| Execuções de CI de PR | 200 em 38 h | 200 |
| Canceladas no meio | 39 de 200 | 27 de 200 |
| Falhas | 21 de 200 | 6 de 200 |

As causas, em ordem de peso:

1. **O ruleset `protect-main` exige o ramo atualizado com a `main`** (`strict_required_status_checks_policy: true`, nos dois repositórios). Cada merge obriga os outros PRs abertos a atualizar e rodar a CI inteira de novo.
2. **A fila de máquinas estoura.** Os jobs de todos os PRs abertos, dos dois repositórios, disputam o limite de jobs simultâneos da conta.
3. **Nada é seletivo.** Um PR só de `docs/` ou `openspec/changes/` roda os testes Dart, o build Web e os testes Kotlin.
4. **Os quatro grupos de teste do app estão desbalanceados:** de 290 s a 630 s na mesma execução. A divisão é pela posição do arquivo na lista (`i % 4`), não pela duração. O grupo mais lento define o tempo do PR.
5. **14 das últimas 15 falhas do app incluem o job `Reference Images`.** Cada uma custa uma volta inteira de CI.
6. **Na API, a cobertura roda a suíte de unidade uma segunda vez** no mesmo job (165 a 217 s depois dos 109 a 139 s da primeira).

O deploy não é o problema: 2 min no app e 3 min na API, porque reaproveita a verificação do PR.

## O que muda

1. **O merge deixa de exigir o ramo atualizado.** O PR entra com a CI verde mesmo atrás da `main`. A `main` roda a verificação completa antes de publicar, pelo caminho que já existe (`reuse-verification.cjs` responde "não" e o deploy chama `ci-pr.yml`).
2. **Aviso de `main` quebrada.** Se a verificação da `main` falha, a esteira abre uma issue `main-quebrada` e a fecha quando a `main` volta a passar.
3. **CI seletiva por caminho.** PR só de documentação roda só os verificadores Node. Os testes Kotlin rodam só quando o módulo Android ou o que ele consome muda. Na dúvida, roda tudo.
4. **Grupos de teste balanceados por duração**, com um arquivo de tempos versionado.
5. **Menos jobs por PR de código no app:** o build Web entra no job de integração. De 10 para 8 (9 quando o Android muda).
6. **Imagens de referência:** diagnóstico das falhas e um workflow manual que redesenha as imagens no Linux e grava o commit no ramo do PR.
7. **Cobertura da API fora do PR**, num workflow diário.
8. **Ensaio de compilação agrupada dos testes do app**, com critério de aceite. Entra só se passar.
9. **Um medidor** (`tool/ci/measure.cjs`) que repete a tabela acima, para comparar antes e depois.

## O que não muda

- Dois repositórios. A divisão em mais repositórios, em pacotes e a junção num só foram avaliadas e recusadas (D3 em [design.md](design.md)).
- O check obrigatório continua com o mesmo nome nos dois repositórios: `CI (Flutter Analyze & Test)` e `CI (.NET 10 Build & Test)`.
- Nenhum teste é removido. O verificador que exige todo arquivo de teste em algum relatório continua.
- O deploy só publica código verificado.
- Plano do GitHub e máquinas: sem custo novo. A decisão de pagar é revista no fecho, com os números novos (D2).
- Nenhuma tela, rota ou contrato muda.

## Medição

Sem medição nova: a mudança é de esteira e não cria tela, camada, ação da pessoa nem Bloc.

## Impacto

- **Configuração do GitHub (titular autoriza):** ruleset `protect-main` dos dois repositórios.
- **App, código alterado:** `.github/workflows/ci-pr.yml`, `.github/workflows/deploy-web-render.yml`, `tool/ci/test-shards.cjs` e o teste dele.
- **App, código novo:** `tool/ci/changed.cjs`, `tool/ci/measure.cjs`, `tool/ci/test-timings.json`, `.github/workflows/update-goldens.yml`, `docs/esteira.md`.
- **API:** a mudança `esteira-rapida` de `comprei-no-topo-api`.
- **Specs:** delta em `repo-governance-and-cicd`.
- **Regras:** `AGENTS.md` (uma linha sobre rodar os verificadores antes do push) e `.agents/rules/05-testing-and-quality.md`.

## Decisões do titular (01/01/2027)

- **D1. Merge:** tirar a exigência de ramo atualizado. Recusadas: fila de merge numa organização; manter.
- **D2. Capacidade:** cortar trabalho primeiro e medir de novo antes de pagar. Recusadas: subir o plano já; máquina própria.
- **D3. Repositórios:** manter dois, com CI seletiva. Recusadas: pacotes dentro do app; terceiro repositório de docs; um repositório só.

## Decisões técnicas, confirmadas pelo titular em 02/01/2027

Revistas em questionário. As seis foram mantidas.

- **T1.** O build Web passa para o job de integração (um job e uma instalação do Flutter a menos).
- **T2.** Os jobs de integração da API continuam recompilando. Compilar uma vez e repassar o binário poria os quatro atrás do job de unidade, e a recompilação custa 30 a 45 s em paralelo.
- **T3.** A cobertura da API roda uma vez por dia, não por PR. O relatório `coverage.cobertura.xml` deixa de sair no artefato do PR.
- **T4.** As imagens de referência continuam com tolerância zero. O workflow novo só poupa baixar o artefato e versionar à mão; a revisão das imagens continua no diff do PR.
- **T5.** A compilação agrupada é um ensaio com critério, não uma entrega garantida.
- **T6.** O arquivo de tempos é atualizado à mão quando o medidor acusar desbalanceamento, não a cada execução.

O desenho está em [design.md](design.md). A ordem de execução está em [tasks.md](tasks.md).
