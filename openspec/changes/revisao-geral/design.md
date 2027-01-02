# Desenho: Revisão geral

## 1. Formato do achado

Um achado por bloco, em `achados/<frente>.md`:

```markdown
### A2-014 · Cubit emite depois de fechado
- **Gravidade:** médio
- **Evidência:** `lib/features/<area>/presentation/bloc/<arquivo>.dart:88`
- **Regra:** bloclibrary.dev, "emit depois de close"; `.agents/rules/02`
- **O que acontece:** uma frase, com o caso que dispara.
- **Correção proposta:** uma ou duas frases.
- **Esforço:** P (até 1 h), M (até meio dia) ou G (mais que isso)
- **Vira verificador?** sim, qual; ou não, por quê
- **Ocorrências iguais:** lista de `arquivo:linha`, se o mesmo problema se repete
```

Regras:

- Sem evidência em `arquivo:linha`, não é achado.
- O mesmo problema em vários lugares é um achado só, com a lista de ocorrências.
- Gosto não é achado. Todo achado cita um item de lista pública, uma regra de `AGENTS.md` ou de `.agents/rules/`, ou um defeito que se reproduz.
- Quem audita não corrige. Nada de código muda nas ondas 0 e 1, fora a configuração das ferramentas.

## 2. Gravidade

| Gravidade | Critério |
|---|---|
| Crítico | Expõe dado de uma pessoa a outra, permite agir sem autorização, vaza segredo, ou dá número financeiro errado em produção |
| Alto | Falha de segurança que pede outra condição para ser explorada; perda ou corrupção de dado em caso plausível; violação de camada que já causou defeito |
| Médio | Violação de regra de arquitetura ou de Bloc sem efeito visível hoje; tratamento de erro que esconde falha; teste que não testa o que diz |
| Baixo | Clareza, nome, duplicação pequena, arquivo longo, comentário errado |

## 3. Frentes

Oito frentes, cada uma numa sessão só de leitura.

### App

| Frente | Olha | Contra |
|---|---|---|
| **A1. Camadas e dependências** | `lib/` inteiro: imports entre camadas e entre áreas, `domain/` sem Flutter, Firebase ou Dio, o que `lib/shared` e `lib/core` carregam, `lib/app` como único lugar de ligação, cada exceção de `tool/architecture/baseline.json` | `.agents/rules/01`; `AGENTS.md`, seção 3 |
| **A2. Bloc e Cubit** | Os 85 arquivos de estado | Lista da seção 4 |
| **A3. Código limpo e testes** | Os 40 maiores arquivos de `lib/`, as 40 funções mais longas, lógica ou cálculo dentro de `build()`, `dynamic`, `// ignore`, código morto; nos testes: o que cada camada tem, teste sem asserção, teste que depende de ordem ou de relógio | `AGENTS.md`, invariante 7; `.agents/rules/05` |
| **A4. Segurança do app** | Armazenamento local, sessão e token, rede e `dio_client.dart`, logs, `web/index.html` e cabeçalhos, links de entrada e rotas, WebView do TradingView e a ponte, o módulo Kotlin do widget e a sessão nativa, `AndroidManifest.xml`, `Info.plist`, o que a medição envia | OWASP MASVS, os sete grupos |

### API

| Frente | Olha | Contra |
|---|---|---|
| **B1. Arquitetura e código .NET** | Referências entre os quatro projetos, endpoint com consulta ou cálculo, uso de `await`, cancelamento, tempo de vida na injeção, opções validadas, tratamento de exceção, clientes HTTP e resiliência, nulabilidade, avisos do compilador | `AGENTS.md` da API; analisadores do SDK no nível recomendado |
| **B2. Segurança da API** | Autenticação e allowlist, a matriz de acesso contra cada rota, autorização por titular em toda leitura e escrita, o fluxo OAuth com PKCE e o token HS256, validação de entrada, limite de requisições, CORS, o proxy de logos (destino e conteúdo), o que a IA recebe e devolve, mensagens de erro, logs | OWASP ASVS; OWASP API Security Top 10 |
| **B3. Dados e infraestrutura** | Regras do Firestore contra `firestore-contract.json`, índices, identidades e papéis no Google Cloud, segredos, configuração do Cloud Run (`--allow-unauthenticated`, entrada, limites), as rotinas agendadas e o segredo delas | `docs/E02.md`; documentação de segurança do Cloud Run e do Firestore |

### Transversal

| Frente | Olha | Contra |
|---|---|---|
| **C1. Cadeia de entrega e exposição pública** | Todos os workflows dos dois repositórios: permissões, actions por tag, uso de segredos, o que um PR de fora consegue disparar; o histórico inteiro do git em busca de segredo e de dado pessoal; o que os arquivos públicos revelam (identificadores de projeto, e-mails, amostras, capturas); dependências com falha conhecida | OpenSSF Scorecard; gitleaks; osv-scanner |

A frente C1 entrega também o levantamento para a decisão D1: o que está exposto hoje, o que tornar privado resolveria e o que custaria (minutos de CI, CodeQL, Scorecard, site de documentação).

## 4. Lista da frente A2 (Bloc e Cubit)

Para cada arquivo de estado:

1. `Bloc` onde há eventos concorrentes ou assíncronos; `Cubit` onde o estado é simples. O contrário é achado.
2. Estado imutável, com igualdade por valor (`Equatable` ou `freezed`), e selado quando tem variantes.
3. Nenhum `BuildContext`, widget ou navegação dentro do Bloc.
4. Nenhum Bloc recebe outro Bloc no construtor. A ligação entre eles passa pela apresentação ou por um repositório.
5. Toda assinatura de `Stream` é cancelada em `close()`.
6. Nenhum `emit` depois de `close()`: o retorno de operação assíncrona confere `isClosed` ou usa `emit.forEach`.
7. Evento que pode chegar em rajada (busca, atualização, rolagem) tem transformador explícito (`droppable`, `restartable` ou `sequential`).
8. Resposta atrasada não sobrescreve uma mais nova.
9. Erro vira estado, com `Failure`. Nenhuma exceção engolida, nenhuma mensagem crua na tela.
10. Nenhum `dynamic` sem justificativa.
11. Nenhum cálculo financeiro no Bloc: ele chama caso de uso ou serviço de domínio.
12. Na tela: `BlocSelector` ou `buildWhen` onde o estado é grande; nenhum Bloc criado dentro de `build()`.
13. Tem `bloc_test` cobrindo sucesso, falha e o caso de corrida, se houver.
14. Consta em `tool/analytics/coverage.json` com decisão de medição.

## 5. Sigilo dos achados de segurança

Os dois repositórios são públicos. Regras:

- Os achados das frentes A4, B2, B3 e C1 são gravados em `.revisao/`, pasta local ignorada pelo git nos dois repositórios (a onda 0 acrescenta ao `.gitignore`). Não entram em PR, em issue nem em mensagem de commit.
- O relatório versionado (`docs/revisao/2027-01/relatorio.md`) traz, para essas frentes, só a contagem por gravidade, enquanto houver achado aberto.
- A onda 0 liga o relato privado de vulnerabilidade nos dois repositórios. Achado crítico ou alto cuja correção revele a falha antes do deploy é tratado por um aviso de segurança em rascunho do GitHub, com o ramo privado que ele oferece.
- O PR de correção descreve o que muda, não como explorar.
- Segredo encontrado no histórico: primeiro trocar o segredo, depois tratar o histórico. Reescrever histórico é decisão do titular.
- Depois que a correção está em produção, o achado passa para o relatório versionado.

## 6. Insumos automáticos (onda 0)

Cada ferramenta roda uma vez, e o número fica em `docs/revisao/2027-01/insumos.md`. A saída bruta de ferramenta de segurança fica em `.revisao/`.

| Ferramenta | Onde | O que registra |
|---|---|---|
| gitleaks, histórico inteiro | os dois | quantidade de ocorrências, por regra |
| osv-scanner em `pubspec.lock` | app | pacotes com falha conhecida, por gravidade |
| `dotnet list package --vulnerable --include-transitive` | API | idem |
| OpenSSF Scorecard | os dois | nota por item |
| `flutter pub outdated` e `dotnet list package --outdated` | os dois | pacotes atrás de uma versão maior |
| `bloc_lint` | app | ocorrências por regra |
| `flutter analyze` com um conjunto de lints mais rígido, num arquivo de opções à parte | app | ocorrências por regra |
| Build da API com os analisadores no nível recomendado, sem tratar aviso como erro | API | avisos por regra |
| `tool/review/metrics.cjs` | app | os 40 maiores arquivos, as 40 funções mais longas, total de `// ignore`, de `dynamic` e de `TODO` |
| Os inventários que já existem | os dois | tamanho de `tool/architecture/baseline.json`, do inventário de literais, de `tool/contracts/exceptions.json` e do equivalente da API |

O conjunto mais rígido de lints da onda 0 só mede. A escolha das regras que entram de vez é da onda 4, com os números na mão.

Na mesma onda, por serem configuração e não código: `.github/dependabot.yml` (pub, NuGet e GitHub Actions, agrupado, semanal), `scorecard.yml`, CodeQL na API e nos workflows, e, com a autorização do titular, os alertas do Dependabot. A varredura de segredos do GitHub e o bloqueio no push já estão ligados.

## 7. Correção sem parar as entregas

Funcionalidade continua em paralelo (D3). Para não colidir:

1. **PR pequeno e por área.** Um PR de correção toca uma área de `lib/features/` ou um projeto da API, e tem até cerca de 400 linhas alteradas.
2. **Dono por arquivo.** A triagem agrupa os achados em lotes, e nenhum arquivo aparece em dois lotes abertos ao mesmo tempo. Os arquivos compartilhados (`lib/core/di/**`, `lib/app/**`, `pubspec.yaml`, `analysis_options.yaml`, os inventários, os workflows) têm um lote só, que roda sozinho.
3. **Antes de abrir um lote,** conferir as mudanças OpenSpec abertas que tocam a mesma área. Se houver uma em execução, o lote espera ou é combinado com quem a executa.
4. **Mudança mecânica larga** num PR só, em horário combinado (T5).
5. **Cada correção:** reproduzir com um teste que falha, corrigir, e acrescentar o verificador quando o achado disser que dá.
6. **Correção que muda comportamento, contrato ou regra do banco** sai desta mudança e abre a sua, com delta e, no app, com a seção de medição.

## 8. Verificadores permanentes (onda 4)

O que a revisão deixa ligado para o problema não voltar:

- **Lints novos no app**, com inventário que só diminui (T4): `tool/review/lint-baseline.json` e um verificador que falha se a contagem de alguma regra subir.
- **`bloc_lint`** no passo de análise da CI, nas regras que a onda 0 mostrou viáveis.
- **Regras novas em `tool/architecture/check.cjs`** para as violações de camada que a frente A1 achar e que hoje passam.
- **Actions por hash** nos workflows, com o Dependabot atualizando.
- **Scorecard e CodeQL** agendados, fora do PR, para não pesar na fila.
- **Na API:** analisadores no nível escolhido, com aviso como erro quando a contagem zerar; testes de fronteira novos para o que a frente B1 achar.

Nenhum verificador novo entra no caminho do PR sem medir o tempo que acrescenta. O limite é 30 s no job `static`.

## 9. Saídas

```text
docs/revisao/2027-01/
├── insumos.md          # onda 0: números das ferramentas
├── achados/            # onda 1: A1, A2, A3 e B1 (as de segurança ficam em .revisao/)
├── relatorio.md        # onda 2: contagem, os dez mais graves, lotes, decisões do titular
├── lotes.md            # onda 2: achados por lote, arquivos de cada lote, ordem
└── fecho.md            # onda 5: antes e depois
```

Os achados de B1 ficam no repositório da API, em `docs/revisao/2027-01/achados/`.

## 10. Paralelo

- Onda 0: uma sessão por repositório.
- Onda 1: oito sessões, só de leitura. Sem conflito.
- Onda 2: sozinha, com o titular.
- Onda 3: lotes em paralelo, pelas regras da seção 7. No máximo quatro lotes abertos por repositório, para não encher a fila de CI.
- Onda 4: sozinha em cada repositório.
- Onda 5: sozinha.
