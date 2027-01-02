# Comprei no Topo

> Acompanhe sua carteira de investimentos: o que você tem, quanto rendeu, quanto recebeu e onde está o risco.

[![Deploy da Web](https://github.com/brunoborghi/comprei-no-topo-app/actions/workflows/deploy-web-render.yml/badge.svg?branch=main)](https://github.com/brunoborghi/comprei-no-topo-app/actions/workflows/deploy-web-render.yml)
[![Site da documentação](https://github.com/brunoborghi/comprei-no-topo-app/actions/workflows/docs-site.yml/badge.svg?branch=main)](https://github.com/brunoborghi/comprei-no-topo-app/actions/workflows/docs-site.yml)

## O que é

O Comprei no Topo é um app de acompanhamento de carteira para quem investe por conta própria no Brasil. Ele reúne ações, fundos imobiliários, renda fixa, ativos do exterior e cripto numa visão só, calcula preço médio, rentabilidade, proventos e imposto, e mostra onde a carteira está concentrada. Não recomenda compra nem venda.

Este repositório é o app: um código Flutter único para Web, Android e iOS. Os números vêm da [API .NET](https://github.com/brunoborghi/comprei-no-topo-api), que é a única porta para dados de mercado e para a IA. O login é pelo Google, e só entra quem está na lista de acesso.

## Como rodar

Você precisa do Flutter 3.50.3 (canal estável) e de uma conta na lista de acesso.

```bash
flutter pub get
flutter run -d chrome
```

O app fala com a API de produção por padrão. Para apontar para outra:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://sua-api.example.com
```

O catálogo de componentes abre com `flutter run -d chrome -t widgetbook/main.dart`.

## Como validar

Antes de qualquer push:

```bash
flutter analyze
flutter test
node tool/architecture/check.cjs
node tool/docs/links_check.cjs
```

A lista completa de verificadores, com o que cada um exige, está em [tool/contracts/README.md](tool/contracts/README.md#verificação-local). O que a CI roda em cada PR está em [docs/guias/esteira.md](docs/guias/esteira.md).

## Documentação

A porta de entrada é [docs/index.md](docs/index.md). Um caminho por leitor:

| Você é | Comece por |
|---|---|
| Sócio ou investidor | [Visão](docs/produto/visao.md) e [capacidades](docs/produto/capacidades.md) |
| Quem usa o app | [Primeiros passos](docs/ajuda/primeiros-passos.md) |
| Dev que chega | [Primeiro dia](docs/comecar/primeiro-dia.md), a [arquitetura](docs/arquitetura/visao-geral.md) e os [guias](docs/guias/entregar.md) |
| Titular e agentes | [AGENTS.md](AGENTS.md), [openspec/](openspec/project.md) e as [decisões](docs/decisoes/0000-como-documentamos.md) |

Guias de operação:

- [Publicar a Web](docs/guias/publicar-web.md) e [configurar o login na Web](docs/guias/login-na-web.md)
- [Publicar o APK do Android](docs/guias/publicar-android.md)
- [Proteger a main](docs/guias/proteger-a-main.md)
- [Medição de produto](docs/guias/medicao.md)

## Como entregar

Toda mudança entra por pull request, com a CI verde. O caminho do pedido ao teste e o que o aceite exige estão em [Entregar uma mudança](docs/guias/entregar.md). Requisitos e contratos moram em `openspec/`: mude a especificação antes do código.

## Licença

Todos os direitos reservados. O repositório é público para leitura; não há licença de uso, cópia ou distribuição.
