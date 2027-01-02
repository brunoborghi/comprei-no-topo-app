# Proposta: Revisão geral (arquitetura, código, segurança, Bloc e boas práticas)

## Por quê

Foram cerca de 360 PRs em 14 dias nos dois repositórios, quase todos escritos por agentes, cada um olhando a própria entrega. Ninguém olhou o conjunto. Tamanho em 02/01/2027, na `main`:

| | App (Flutter) | API (.NET 10) |
|---|---|---|
| Arquivos de código | 965 em `lib/`, cerca de 208 mil linhas | 291 em `src/` |
| Arquivos de teste | 559 | 210 |
| Unidades de estado | 85 arquivos com `Bloc` ou `Cubit` | |
| Áreas | 13 em `lib/features/` | Domain, Application, Infrastructure, Api |

O que já existe e fica: o verificador de arquitetura com inventário (`tool/architecture/check.cjs`), os inventários de literais e de contratos, os testes de fronteira da API (`DomainBoundaryTests`, `EndpointBoundaryTests`, `ReleaseBoundaryTests`), a matriz de acesso e o documento de segurança `E02`. A revisão não refaz nada disso: confere se continuam dizendo a verdade e olha o que eles não cobrem.

O que falta, conferido:

- **Nenhuma varredura de dependência nem de workflow** nos dois repositórios: alertas e atualizações do Dependabot desligados, sem CodeQL, sem Scorecard.
- **A varredura de segredos do GitHub e o bloqueio no push já estão ligados** nos dois. Ela cobre os padrões de provedores conhecidos; segredo de formato próprio e dado pessoal no histórico ninguém procurou.
- **As actions são fixadas por tag** (`@v4`), não por hash.
- **O `analysis_options.yaml` do app usa só `flutter_lints`**, com três ajustes. Não há lint de Bloc.
- **Os repositórios são públicos**, e ninguém levantou o que isso expõe. A decisão de visibilidade ficou para depois do relatório (D1).
- **Nenhum repositório tem arquivo de licença.**

## Como, sem reinventar

A revisão confere o código contra listas públicas e mantidas, e usa ferramentas prontas:

| Frente | Lista ou ferramenta |
|---|---|
| Segurança do app | OWASP MASVS, com o guia de testes MASTG |
| Segurança da API | OWASP ASVS e OWASP API Security Top 10 |
| Cadeia de entrega | OpenSSF Scorecard, Dependabot, CodeQL (C# e workflows), gitleaks, osv-scanner, `dotnet list package --vulnerable` |
| Bloc e Cubit | As práticas de arquitetura de bloclibrary.dev e o `bloc_lint` |
| Clean Architecture no Flutter | As regras de `.agents/rules/01` e `02`, e o verificador que já existe |
| .NET | As regras de `AGENTS.md` da API, os analisadores do SDK no nível recomendado e os testes de fronteira |
| Código limpo | Medidas simples por arquivo (tamanho, funções longas, duplicação) e leitura dos piores casos |

A versão de cada lista e de cada ferramenta é conferida na onda 0 e anotada.

## O que muda

1. **Insumos automáticos** (onda 0): as ferramentas rodam e os números ficam registrados.
2. **Auditoria em oito frentes**, só de leitura, em paralelo. Cada achado tem gravidade, evidência em `arquivo:linha`, item da lista violado, correção proposta e esforço.
3. **Relatório único** com a triagem do titular, inclusive a decisão de visibilidade e de licença.
4. **Correção de todos os achados** (D2), do crítico ao baixo, em PRs pequenos por área.
5. **Verificador para o que puder voltar:** cada achado corrigido vira lint, teste de fronteira ou regra de CI, quando der.
6. **Fecho:** as ferramentas rodam de novo, e o resultado entra na documentação de arquitetura.

## O que não muda

- As entregas de funcionalidade continuam em paralelo (D3). A seção 7 de [design.md](design.md) diz como evitar conflito.
- Nenhum comportamento visível muda por esta proposta. Correção que mude comportamento, contrato ou regra do banco abre mudança própria, com delta. Por isso `skip_specs: true` aqui.
- Achado de segurança em aberto não entra no git (seção 5 de `design.md`).
- Desempenho não é uma frente desta revisão. As regras de `.agents/rules/07` continuam valendo.

## Medição

Sem medição nova: a mudança não cria tela, camada, ação da pessoa nem Bloc.

## Impacto

- **Configuração do GitHub (titular autoriza):** alertas e atualizações do Dependabot e relato privado de vulnerabilidade, nos dois repositórios.
- **App, novo:** `docs/revisao/2027-01/**`, `.github/dependabot.yml`, `.github/workflows/scorecard.yml`, `tool/review/**`.
- **App, alterado:** `analysis_options.yaml`, `pubspec.yaml` (dependências de desenvolvimento), `.github/workflows/*.yml` (actions por hash), `.gitignore`, e o código que cada achado pedir.
- **API:** a mudança `revisao-geral` de `comprei-no-topo-api`.
- **Relação com as outras mudanças:** a onda 0 pode começar já. As correções rodam melhor depois da onda 2 de `esteira-rapida`. O fecho alimenta `docs/arquitetura/riscos.md` de `documentacao-do-produto`.

## Decisões do titular (01/01/2027)

- **D1. Visibilidade dos repositórios:** decidir depois do relatório, com o levantamento do que está exposto.
- **D2. Correção:** tudo neste plano, do crítico ao baixo.
- **D3. Pausa:** sem pausa. Funcionalidade e revisão em paralelo.

## Decisões técnicas, confirmadas pelo titular em 02/01/2027

Revistas em questionário. As sete foram mantidas. Recusadas: guardar os achados de segurança num repositório privado; proibir "não corrigir"; corrigir só por gravidade ou por área; lint como erro de uma vez; avaliar ferramenta paga; frente própria de desempenho.

- **T1. Achado de segurança fica fora do git até a correção estar em produção.** Os repositórios são públicos. O relatório público traz só a contagem enquanto houver achado aberto.
- **T2. "Tudo" tem uma saída:** na triagem, o titular pode marcar um achado como "não corrigir", com o motivo escrito. Sem isso, uma divergência de gosto vira obrigação.
- **T3. Ordem de correção:** segurança, depois arquitetura, depois Bloc, depois código limpo. Dentro de cada uma, por gravidade.
- **T4. Regra nova de lint entra com inventário que só diminui**, como os literais, e vira erro quando o inventário zerar. Ligar tudo como erro de uma vez travaria as entregas em paralelo.
- **T5. Mudança mecânica em muitos arquivos** (correção automática de lint, renomeação) entra num PR só, em horário combinado com o titular, com merge no mesmo dia.
- **T6. Sem ferramenta paga.** Análise de código paga para Dart ficou fora.
- **T7. Desempenho fora do escopo.** Se a auditoria esbarrar num problema de desempenho, ele é anotado como achado de código limpo.

O desenho está em [design.md](design.md). A ordem de execução está em [tasks.md](tasks.md).
