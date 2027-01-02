# Proposta: Documentação do produto (tecnologia e negócio)

## Por quê

A documentação cresceu por entrega, não por leitor. Situação em 02/01/2027:

- **App:** `README.md` com 155 linhas, quase todas sobre configurar Render, keystore e domínio de login. `docs/` tem seis arquivos soltos (`arquitetura-e-design.md`, `e05-autoridade.md`, `e06-leituras.md`, `e10.md`, `hardening-ciclo-de-vida.md`, `arquivamento-openspec-2026-12-29.md`) e `design-system/`.
- **API:** `README.md` com cerca de 200 linhas, que abre com a lista de endpoints. `docs/` tem `E01.md` a `E10.md` e três documentos de tema. Na raiz, `ARCHITECTURE_STUDY_DOTNET10.md` e `RELEASE-24.md`.
- **Negócio:** não há documento que diga o que é o produto, para quem, o que ele faz e para onde vai. O que existe está espalhado em 18 especificações do app, 10 da API e nas propostas.
- **Quem usa o app** não tem ajuda fora da tela.
- **Decisões** estão em propostas arquivadas e em `AGENTS.md`, sem registro próprio.
- Os nomes dos arquivos (`E05`, `E06`, `E10`) dizem a etapa em que foram escritos, não o assunto.

## Referências de mercado

Estruturas adotadas, sem inventar formato:

| Referência | O que é | Onde entra |
|---|---|---|
| [Diátaxis](https://diataxis.fr) | Quatro tipos de documento: tutorial, guia, referência e explicação | Organização de `docs/` para quem desenvolve |
| [arc42](https://arc42.org) | Roteiro de 12 seções para documentar arquitetura | Seções escolhidas em `arquitetura/` |
| [Modelo C4](https://c4model.com) | Diagramas em quatro níveis: contexto, contêiner, componente, código | Os três primeiros níveis, em Mermaid |
| [MADR](https://adr.github.io/madr/) | Formato curto de registro de decisão de arquitetura (ADR) | `decisoes/` |
| [Standard Readme](https://github.com/RichardLitt/standard-readme) | Ordem e conteúdo mínimo de um README | Os dois `README.md` |

Produtos para comparar, a conferir na onda 1 (tarefa 1.1):

- **Bitwarden, documentação de contribuição:** servidor .NET e clientes móveis, com arquitetura, ADRs e guias num site só. É o caso mais parecido com o nosso.
- **Ghostfolio e Actual Budget:** produtos de finanças pessoais com README curto e ajuda pública separada da documentação de desenvolvimento.
- **Immich:** app Flutter com servidor, site único para quem usa e para quem desenvolve.

## O que muda

1. **`docs/` reorganizado por leitor e por tipo**, nos dois repositórios, com o histórico preservado numa pasta própria.
2. **Documentação de negócio** (`docs/produto/`): visão, público, mapa de capacidades, glossário, métricas e rumo.
3. **Ajuda de quem usa** (`docs/ajuda/`): primeiros passos, uma página por área do app e "como calculamos".
4. **Arquitetura** com diagramas C4 em Mermaid e registros de decisão (ADR) das decisões já tomadas.
5. **Guias e referência** para quem chega: primeiro dia, rodar, testar, entregar, criar tela, criar evento de medição.
6. **Os dois `README.md` reescritos**, curtos, com o mapa da documentação.
7. **Um site publicado**, com busca, que junta app e API, no GitHub Pages.
8. **Verificador de links** na CI, para a documentação não apodrecer.
9. **Item "Ajuda" no app**, em Minha conta e no menu Mais, que abre o site.

## O que não muda

- As especificações em `openspec/specs/` continuam sendo a regra. A documentação explica e aponta; não copia requisito.
- `AGENTS.md` e `.agents/rules/` continuam sendo as instruções dos agentes. Ganham links, não perdem regra.
- `docs/design-system/` fica onde está.
- Nenhum saldo, quantidade, extrato ou identificador do titular entra na documentação: os repositórios e o site são públicos.
- Nenhuma tela muda de desenho, fora o item "Ajuda" (T3).

## Medição

Um evento novo, pela onda 7:

| Evento | Quando | Parâmetros |
|---|---|---|
| `help_open` | A pessoa toca em "Ajuda" | `source`: `account`, `more_menu` |

Sem outro parâmetro: nenhuma URL sai (regra 10). Entra em `openspec/contracts/analytics-events.json` na mesma onda, e o Dart é gerado dele. As demais ondas não criam tela, camada, ação nem Bloc. O site é externo e não usa o Google Analytics do produto.

## Impacto

- **App, alterado:** `README.md`, `docs/**` (movidos), `AGENTS.md` (links), `.github/workflows/ci-pr.yml` (verificador de links, depois da onda 2 de `esteira-rapida`).
- **App, novo:** `docs/index.md`, `docs/produto/**`, `docs/ajuda/**`, `docs/comecar/**`, `docs/guias/**`, `docs/referencia/**`, `docs/arquitetura/**`, `docs/decisoes/**`, `docs/historico/**`, `docs/site/**` (configuração do site), `.github/workflows/docs-site.yml`.
- **API:** a mudança `documentacao-do-produto` de `comprei-no-topo-api`.
- **App, alterado pela onda 7:** `lib/core/config/env_config.dart`, o menu de Minha conta (`lib/features/auth/presentation/widgets/`), o menu Mais do shell (`lib/core/widgets/`), o arquivo de textos, `openspec/contracts/analytics-events.json`, o Widgetbook e `test/golden/`.
- **Specs:** deltas em `repo-governance-and-cicd` e `shell-and-design-system`.
- **Fora do repositório:** o titular liga o GitHub Pages no repositório do app; a onda 1 apaga `C:\Users\bruno\AGENTS.md` (T6).
- **Relação com as outras mudanças:** a onda 7 depende da onda 1 de `medicao-de-produto` (o catálogo de eventos ainda não está na `main`). O resto não depende de `esteira-rapida`, mas os PRs daqui ficam baratos depois da onda 2 dela. A onda de arquitetura usa o relatório de `revisao-geral` se ele já existir.

## Decisões do titular (01/01/2027)

- **D1. Leitores:** o titular e os agentes, dev que chega depois, sócio ou investidor, e quem usa o app. Os quatro.
- **D2. Formato:** Markdown nos repositórios e um site publicado.

## Decisões técnicas, revistas pelo titular em 02/01/2027

Revistas em questionário. Seis foram mantidas e duas mudaram: T3 e T6.

- **T1. Um site só, montado no app**, que puxa `docs/` da API. Em vez de um site por repositório.
- **T2. Gerador do site escolhido na tarefa 1.2**, entre MkDocs com o tema Material e o sucessor dele. Não confirmei o estado de manutenção dos dois em 2027. O conteúdo é Markdown comum e não depende da escolha.
- **T3. O app ganha o item "Ajuda" nesta mudança** (mudou: eu tinha deixado de fora). Um item em Minha conta e no menu Mais abre o site. Recusado: um link por tela. É a onda 7.
- **T4. As capturas da ajuda vêm das imagens de referência** (`test/golden/`), que já existem nos dois temas. Nenhuma captura nova.
- **T5. Tudo em português do Brasil**, inclusive o site.
- **T6. `C:\Users\bruno\AGENTS.md` está desatualizado e contradiz o do repositório** (cita Syncfusion, `google_fonts`, paleta Obsidian Violet e modo visitante). Ele é carregado em toda sessão de agente. O titular mandou apagar (mudou: era só um aviso). Entra na onda 1, mostrando o arquivo antes.
- **T7. Doze ADRs retroativos**, só de decisões que continuam valendo. A lista está em [design.md](design.md), seção 6.
- **T8. O repositório não tem arquivo de licença.** O README novo diz "todos os direitos reservados" até o titular decidir, junto com a decisão de visibilidade que sai de `revisao-geral`.

O desenho está em [design.md](design.md). A ordem de execução está em [tasks.md](tasks.md).
