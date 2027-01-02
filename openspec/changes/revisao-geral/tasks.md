# Tarefas

Seis ondas, da 0 à 5. A parte da API está na mudança `revisao-geral` de `comprei-no-topo-api`. As decisões citadas (D, T) estão em [proposal.md](proposal.md). As seções citadas são de [design.md](design.md).

**Antes de começar qualquer onda:** `git fetch` e conferir a distância até `origin/main`.

**Regra de todas as ondas:** achado de segurança em aberto não entra em arquivo versionado, PR, issue nem mensagem de commit (seção 5).

## Onda 0. Insumos e proteções de configuração

- **Arquivos:** `.gitignore`, `.github/dependabot.yml`, `.github/workflows/scorecard.yml`, `tool/review/metrics.cjs`, `tool/review/strict_analysis_options.yaml`, `docs/revisao/2027-01/insumos.md`.
- **Saída:** os números da seção 6 gravados; proteções de configuração ligadas.

- [x] 0.1 Conferir a versão atual de cada lista e ferramenta da proposta (MASVS, ASVS, API Security Top 10, Scorecard, gitleaks, osv-scanner, `bloc_lint`) e anotar em `insumos.md` a versão usada e o link.
- [x] 0.2 `.gitignore`: `/.revisao/`.
- [x] 0.3 Rodar as ferramentas da seção 6 que valem para o app e gravar os números. Saída bruta de gitleaks e osv-scanner em `.revisao/`.
- [x] 0.4 Se o gitleaks achar segredo: parar, avisar o titular fora do repositório e seguir a seção 5 (trocar o segredo primeiro).
- [x] 0.5 `tool/review/metrics.cjs` (seção 6) e a saída dele em `insumos.md`.
- [x] 0.6 `.github/dependabot.yml` (pub e GitHub Actions; semanal; agrupado por tipo) e `scorecard.yml` (semanal e à mão, fora do PR).
- [x] 0.7 Com a autorização do titular: ligar os alertas e as atualizações de segurança do Dependabot e o relato privado de vulnerabilidade, nos dois repositórios. A varredura de segredos e o bloqueio no push já estão ligados: só conferir. Mostrar a configuração antes e depois.

## Onda 1. Auditoria (quatro sessões no app, só de leitura; a API em paralelo)

- **Arquivos:** `docs/revisao/2027-01/achados/A1.md`, `A2.md`, `A3.md`; `.revisao/A4.md` e `.revisao/C1.md` (fora do git).
- **Depende de:** onda 0.
- **Saída:** os achados de cada frente, no formato da seção 1.

- [ ] 1.1 **A1.** Camadas e dependências (seção 3). Inclui conferir, uma a uma, se cada exceção de `tool/architecture/baseline.json` ainda se justifica.
- [ ] 1.2 **A2.** Os 85 arquivos de estado contra os 14 itens da seção 4. Entregar também a tabela arquivo por item, com passa, falha ou não se aplica.
- [ ] 1.3 **A3.** Código limpo e testes (seção 3), a partir das listas de `metrics.cjs`.
- [ ] 1.4 **A4.** Segurança do app contra o MASVS (seção 3). Uma linha por controle: atende, não atende, não se aplica, com a evidência.
- [ ] 1.5 **C1.** Cadeia de entrega e exposição pública, dos dois repositórios (seção 3), com o levantamento para a decisão D1.
- [ ] 1.6 Nenhuma sessão de auditoria altera código. Conferir com `git status` ao fim de cada uma.

## Onda 2. Relatório e triagem (sozinha, com o titular)

- **Arquivos:** `docs/revisao/2027-01/relatorio.md`, `docs/revisao/2027-01/lotes.md`.
- **Depende de:** onda 1 e a onda 1 da API.

- [ ] 2.1 Juntar os achados dos dois repositórios. Remover repetidos entre frentes. Conferir cada crítico e cada alto abrindo a evidência: o que não se confirmar sai.
- [ ] 2.2 `relatorio.md`: contagem por frente e gravidade, os dez mais graves (os de segurança, só pela contagem), o que os verificadores de hoje deixaram passar e por quê.
- [ ] 2.3 Levar ao titular, em questionário: os achados em que a correção tem mais de um caminho; os candidatos a "não corrigir" (T2); a decisão D1 de visibilidade, com o levantamento da C1; a licença.
- [ ] 2.4 `lotes.md`: os achados agrupados em lotes pelas regras da seção 7, com os arquivos de cada lote, a ordem (T3) e o que pode rodar em paralelo. Os lotes de segurança ficam em `.revisao/lotes-seguranca.md`.
- [ ] 2.5 Estimar o prazo da onda 3 pela soma dos esforços e dizer ao titular.

## Onda 3. Correção (lotes em paralelo)

- **Depende de:** onda 2. Roda melhor depois da onda 2 de `esteira-rapida`.
- **Saída:** todo achado corrigido ou marcado "não corrigir" pelo titular.

- [ ] 3.1 Lotes de segurança, críticos e altos primeiro. Cada um conforme a seção 5.
- [ ] 3.2 Lotes de arquitetura (A1).
- [ ] 3.3 Lotes de Bloc e Cubit (A2), por área de `lib/features/`.
- [ ] 3.4 Lotes de código limpo e testes (A3).
- [ ] 3.5 Lote dos arquivos compartilhados, sozinho (seção 7, item 2).
- [ ] 3.6 Mudança mecânica larga, se houver, em horário combinado (T5).
- [ ] 3.7 Cada PR de lote lista os identificadores dos achados que fecha. `lotes.md` é atualizado no fecho de cada lote, não em cada PR, para não haver dois PRs editando o mesmo arquivo.

**Todo lote termina com** `flutter analyze`, `flutter test --exclude-tags integration`, `flutter test --tags golden test/golden` e os verificadores Node, tudo verde.

## Onda 4. Verificadores permanentes (sozinha)

- **Arquivos:** `analysis_options.yaml`, `pubspec.yaml`, `tool/review/lint-baseline.json`, `tool/review/lint_check.cjs` e o teste, `tool/architecture/check.cjs`, `.github/workflows/*.yml`.
- **Depende de:** onda 3, ao menos os lotes de A1 e A2.

- [ ] 4.1 Escolher, com os números da onda 0 e o que sobrou depois da onda 3, as regras de lint que entram. Critério: a regra pegou achado real na onda 1, ou tem zero ocorrência hoje.
- [ ] 4.2 `lint_check.cjs` e o inventário que só diminui (seção 8). `bloc_lint` no passo de análise.
- [ ] 4.3 Regras novas em `tool/architecture/check.cjs` para as violações de A1 que passavam.
- [ ] 4.4 Actions por hash em todos os workflows, com o comentário da versão.
- [ ] 4.5 Medir o job `static` antes e depois. Se passar de 30 s a mais, mover o verificador mais lento para fora do PR.
- [ ] 4.6 `.agents/rules/02` e `05`: acrescentar o que a revisão mostrou que faltava na regra escrita.

## Onda 5. Fecho (sozinha)

- **Depende de:** ondas 3 e 4 e o fecho da API.

- [ ] 5.1 Rodar de novo as ferramentas da onda 0. `fecho.md`: antes e depois, por ferramenta.
- [ ] 5.2 Passar para o relatório versionado os achados de segurança já corrigidos e em produção.
- [ ] 5.3 `docs/arquitetura/riscos.md` (de `documentacao-do-produto`, se já existir): o que ficou como "não corrigir" e por quê.
- [ ] 5.4 ADR para cada decisão de arquitetura tomada na triagem, inclusive a de visibilidade.
- [ ] 5.5 Arquivar.
