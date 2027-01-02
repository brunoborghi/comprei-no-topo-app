# O app por dentro

Para quem vai escrever código em `lib/`. Ao fim, você sabe em que pasta cada coisa mora, quem pode importar quem e o que o verificador recusa.

## Componentes

```mermaid
flowchart TB
  main["<b>main.dart</b><br/>inicia o app"]
  app["<b>app</b><br/>rotas, moldura e composição"]
  di["<b>core/di</b><br/>registro das dependências"]

  subgraph features["features"]
    consumidoras["<b>Leem a carteira</b><br/>assets, dividends, risk_cerrado,<br/>market_news, explore_fire_tax,<br/>ai_import_export, journey, insights"]
    auth["<b>auth</b>"]
    isoladas["<b>Só usam core</b><br/>admin, notices,<br/>street_mode"]
    portfolio["<b>portfolio</b><br/>livro, posições, cotações"]
  end

  shared["<b>shared</b><br/>peças de tela comuns"]
  core["<b>core</b><br/>tema, widgets, rede, medição"]

  main --> app
  main --> di
  app --> features
  di --> features
  consumidoras --> portfolio
  auth --> portfolio
  features <--> shared
  features --> core
  shared --> core
```

As setas são os imports de `lib/` em 02/01/2027, sem o catálogo Widgetbook. Para não cruzar linhas, ficaram fora do desenho as de `app` para `shared` e `core`. `shared` lê `portfolio`, `market_news` e `journey`, e as áreas que mostram carteira ou notícia usam `shared`. `core/di` é a única parte de `core` que conhece as funcionalidades.

| Pasta | Guarda | Não guarda |
|---|---|---|
| [app](../../lib/app/) | `MaterialApp`, GoRouter, moldura e a composição: o que liga uma funcionalidade a outra | Regra de negócio |
| [core](../../lib/core/) | O que qualquer funcionalidade usa | Conhecimento de uma funcionalidade, salvo em `core/di` |
| [shared](../../lib/shared/) | Peças que mostram carteira ou notícia em mais de uma área | Regra de domínio |
| [features](../../lib/features/) | Uma pasta por funcionalidade, com as camadas abaixo | Import da tela de outra funcionalidade |

## As três camadas

```mermaid
flowchart LR
  presentation["<b>presentation</b><br/>páginas, widgets, Bloc e Cubit"] --> domain["<b>domain</b><br/>entidades, regras, contratos<br/>de repositório, casos de uso"]
  data["<b>data</b><br/>modelos, rede, banco,<br/>repositórios concretos"] --> domain
```

- `domain` é Dart puro: não conhece Flutter, Firebase nem Dio. Repositório devolve `Future<Result<T>>`, e a falha é um valor.
- `data` converte o formato de fora na borda.
- `presentation` recebe tudo por construtor ou por um criador tipado do contexto. Não chama o `get_it`.
- `assets` e `portfolio` têm também `application`, com a coordenação entre casos de uso. `assets` não tem `data`: lê pela carteira e pelo mercado.

## Quem lê quem

| Funcionalidade | Depende, além de `core` e `shared`, de |
|---|---|
| `admin`, `notices`, `street_mode`, `portfolio` | nenhuma |
| `auth`, `dividends`, `risk_cerrado`, `market_news` | `portfolio` |
| `assets`, `ai_import_export` | `portfolio`, `market_news` |
| `explore_fire_tax` | `portfolio`, `market_news`, `assets`, `dividends` |
| `insights` | `portfolio`, `market_news`, `assets`, `dividends`, `risk_cerrado` |
| `journey` | `portfolio`, `market_news`, `assets`, `dividends`, `explore_fire_tax` |

Para mostrar a tela de uma área dentro de outra, a ligação fica em `lib/app`. É assim que a Travessia e a Bússola recebem as fontes delas.

## O que o verificador recusa

[tool/architecture/check.cjs](../../tool/architecture/check.cjs) lê os imports, inclusive os indiretos, e falha no PR. O inventário de exceções está vazio.

| Recusa | Por quê |
|---|---|
| `domain` importar `data`, `presentation` ou SDK de terceiros | A regra de cálculo roda e é testada sem app |
| `presentation` importar `data`, SDK de rede ou de banco | A tela não conhece a origem do dado |
| `core` importar funcionalidade, fora de `core/di` | `core` serve a todas |
| Funcionalidade importar `app` ou a tela de outra funcionalidade | A composição tem um lugar só |
| Ciclo entre funcionalidades, direto ou indireto | Uma área pode ser lida e testada sozinha |
| `get_it` em `presentation` | A dependência fica à vista no construtor |
| Firestore padrão, ou coleção do livro pelo SDK | [ADR 0003](../decisoes/0003-firestore-nomeado-e-sessao-por-titular.md) |
| SDK de medição fora de `lib/core/analytics/data/` | [ADR 0011](../decisoes/0011-medicao-sem-valor-nem-texto.md) |
| Widget genérico do Material ou cor escrita à mão em controle de `core` | [ADR 0008](../decisoes/0008-contrato-visual-gerado-do-tema.md) |

As regras de cada funcionalidade estão em [Limites e dependências](limites-e-dependencias.md). Os motivos da divisão estão no [ADR 0005](../decisoes/0005-bloc-e-clean-architecture.md).

## Injeção de dependências

`configureDependencies()`, em [injection.dart](../../lib/core/di/injection.dart), roda uma vez, antes da primeira tela. [register_module.dart](../../lib/core/di/register_module.dart) cria o que vem de fora: preferências, Firebase Auth, o banco nomeado, o cliente HTTP, a medição e o push. `injection.config.dart` é gerado; não o edite.

Conferido em 2027-01-02.
