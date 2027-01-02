# Estrutura de pastas

Para quem procura onde está ou onde deve ficar um arquivo. Ao fim, você sabe a que pasta ir.

O que cada parte do código pode conhecer está em [Limites e dependências](../arquitetura/limites-e-dependencias.md).

## Raiz

| Pasta | O que tem |
|---|---|
| `lib/` | O código do app |
| `test/` | Testes, fixtures sintéticas e imagens de referência |
| `widgetbook/` | Entrada do [catálogo](../guias/widgetbook.md). As histórias ficam em `lib/widgetbook/` |
| `android/`, `ios/`, `web/` | Projeto de cada plataforma. O widget da tela inicial é Kotlin, em `android/app/src/main/kotlin/` |
| `assets/` | Fontes e a página do gráfico do mercado ao vivo |
| `tool/` | [Verificadores](verificadores.md), geradores e a simulação |
| `openspec/` | Especificações, mudanças e [contratos](contratos.md) |
| `docs/` | Esta documentação. Como é organizada: [Como documentamos](../decisoes/0000-como-documentamos.md) |
| `.agents/` | Regras e roteiros dos agentes, junto com o [AGENTS.md](../../AGENTS.md) |
| `.github/` | Workflows, modelo de PR e atualização de dependências |
| `build/` | Saídas. Não é versionada |

`openspec/_web_ref/` e `openspec/antigravity/` guardam material do protótipo retirado. Não são fonte.

## `lib/`

| Pasta | O que tem |
|---|---|
| `lib/main.dart` | Entrada do app publicado |
| `lib/app/` | A montagem: roteador, sessão e as ligações entre funcionalidades |
| `lib/core/` | O que não depende de funcionalidade |
| `lib/shared/` | Partes que mais de uma funcionalidade usa: notícias, leitura da carteira e a carteira fictícia |
| `lib/features/` | As funcionalidades |
| `lib/widgetbook/` | Histórias e dados do catálogo |

### `lib/core/`

| Pasta | O que tem |
|---|---|
| `analytics` | Porta da medição, eventos gerados e, em `data`, o único uso do SDK |
| `config` | Opções de build e configuração que vem da API |
| `contracts` | Interfaces compartilhadas |
| `copy` | Textos, termos de mercado e mensagens de falha |
| `data` | Adaptadores das preferências do aparelho |
| `di` | Injeção de dependência. `injection.config.dart` é gerado |
| `error` | `Result` e os tipos de falha |
| `navigation` | Destinos do menu e caminhos |
| `network` | Cliente HTTP, sessão e conexão |
| `notifications` | Notificações do aparelho |
| `pagination` | Listas paginadas |
| `preferences` | Preferências e arranjo das telas |
| `presentation` | Blocs e Cubits que o app inteiro usa |
| `theme` | Cores, tipografia e medidas |
| `utils` | Formatação, frases de abertura e cálculos dos gráficos |
| `widgets` | Os componentes `Cnt*` |

### `lib/features/`

| Pasta | O que tem |
|---|---|
| `admin` | Administração |
| `ai_import_export` | Análise por IA, importação e exportação |
| `assets` | Meus ativos, Raio-X e registro de movimentações |
| `auth` | Entrada, sessão e Minha conta |
| `dividends` | Proventos e Extrato |
| `explore_fire_tax` | Explorar ativos, Independência financeira e Imposto de Renda |
| `insights` | Bússola |
| `journey` | Travessia |
| `market_news` | Mercado e Panorama de mercado |
| `notices` | Avisos e notificações |
| `portfolio` | Visão geral, Pendências e a leitura da carteira |
| `risk_cerrado` | Risco e metas |
| `street_mode` | Modo rua |

Dentro de cada uma: `domain` (regra, em Dart puro), `data` (API e armazenamento) e `presentation` (telas e estado). `assets` e `portfolio` também têm `application`; `assets` não tem `data`.

## `test/`

Segue as pastas de `lib/`: `test/app`, `test/core`, `test/features`, `test/shared` e `test/widgetbook`. Além delas:

| Pasta | O que tem |
|---|---|
| `test/support` | Montagem de telas e dados de teste |
| `test/fixtures` | Respostas sintéticas |
| `test/golden` | Imagens de referência e o teste que as compara |
| `test/tool` | Teste da paleta |

Conferido em 2027-01-02.
