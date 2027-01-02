# Primeiro dia

Para quem acabou de chegar ao código do app. Ao fim, você tem o catálogo e a entrada do app rodando na sua máquina, os verificadores passando e um PR aberto com a CI verde.

Este roteiro não pede conta no produto. O que depende de conta está em [O que pede acesso](#o-que-pede-acesso).

## Antes de começar

| Ferramenta | Versão | Para quê |
|---|---|---|
| Git | qualquer uma recente | Baixar e entregar |
| Flutter | 3.50.3, canal estável | Compilar, analisar e testar. É a versão da CI |
| Node | 22 | Verificadores de `tool/` |
| Chrome | atual | Rodar o app e o catálogo |
| GitHub CLI (`gh`) | atual, autenticada | Abrir o PR e acompanhar a CI |
| OpenSpec (`openspec`) | 2.4.1 foi a conferida | Só para quem cria ou altera uma mudança em `openspec/changes/` |

Para compilar para Android, você também precisa do Android SDK e de um JDK. A CI usa o JDK 21. Não é preciso para este roteiro.

Confira as versões:

```bash
flutter --version
node --version
gh auth status
```

No Windows, ligue os caminhos longos do Git antes de clonar:

```bash
git config --global core.longpaths true
```

## 1. Baixe o código

```bash
git clone https://github.com/brunoborghi/comprei-no-topo-app.git
cd comprei-no-topo-app
flutter pub get
```

O aviso de que há pacotes com versões mais novas é esperado: as versões são fixadas em `pubspec.lock`.

## 2. Veja os componentes

```bash
flutter run -d chrome -t widgetbook/main.dart
```

Abre o catálogo, com componentes, gráficos e telas em dados fictícios. Não usa conta, Firebase nem API. Como navegar e acrescentar páginas está em [Usar o catálogo](../guias/widgetbook.md).

## 3. Abra o app

```bash
flutter run -d chrome
```

Você deve ver a tela de entrada, com "Todo mundo já comprou no topo". Role a página: a história funciona sem conta. O login não conclui daqui, porque a API de produção não aceita pedidos vindos de `localhost`. As telas de dentro, com dados fictícios, estão no catálogo, no grupo Telas. As outras formas de abrir estão em [Rodar o app](../guias/rodar.md).

## 4. Rode os verificadores

Dois deles precisam da biblioteca `js-yaml`, que não vem com o repositório. Instale em `build/`, que o Git ignora:

```bash
npm install --prefix build/contracts --ignore-scripts --no-audit --no-fund js-yaml@5.6.1
```

Aponte o `NODE_PATH` para ela, em cada terminal novo. No PowerShell:

```powershell
$env:NODE_PATH = "$PWD\build\contracts\node_modules"
```

No Bash do Linux e do macOS:

```bash
export NODE_PATH="$PWD/build/contracts/node_modules"
```

No Git Bash do Windows, o Node precisa do caminho no formato do Windows:

```bash
export NODE_PATH="$(cygpath -w "$PWD/build/contracts/node_modules")"
```

Agora rode:

```bash
node tool/architecture/check.cjs
node tool/contracts/check.cjs
node tool/design/literals_check.cjs
node tool/docs/links_check.cjs
flutter analyze
```

Se o primeiro terminar com `Cannot find module 'js-yaml'`, o `NODE_PATH` não chegou ao Node. `flutter clean` apaga `build/`: depois dele, instale de novo. A lista completa está em [Verificadores](../referencia/verificadores.md).

## 5. Rode os testes

Comece por um arquivo, que responde em segundos:

```bash
flutter test test/core/config/firebase_auth_domain_test.dart
```

A suíte inteira leva vários minutos:

```bash
flutter test --exclude-tags "integration || golden"
```

Não use `flutter test` puro no Windows nem no macOS. Ele compara as imagens de referência, que são as do Linux da CI, e falha sem que nada esteja errado. Ver [Testar](../guias/testar.md).

## 6. Abra o primeiro PR

Comece por uma correção de texto em `docs/`: nesse caso a CI roda só os verificadores.

```bash
git switch -c docs/meu-primeiro-pr
```

Edite a página, confira e envie:

```bash
node tool/docs/links_check.cjs
git add docs
git commit -m "docs: corrige o texto da página X"
git push -u origin docs/meu-primeiro-pr
gh pr create --base main
gh pr checks --watch
```

Preencha o [modelo de PR](../../.github/pull_request_template.md). Em Medição, escreva "Sem medição nova" e o motivo. O check obrigatório é `CI (Flutter Analyze & Test)`. Quem não tem permissão de escrita no repositório envia o ramo para um fork e abre o PR de lá. O merge é do titular.

Para uma mudança de código, siga [Entregar uma mudança](../guias/entregar.md).

## O que pede acesso

| O quê | O que é preciso | Quem dá |
|---|---|---|
| Entrar no app publicado | Conta do Google na lista de acesso da API. Fora dela, aparece a tela de acesso restrito | Titular |
| Entrar pela Web local | Uma API que aceite a origem local. A de produção não aceita | Você, rodando a API na sua máquina |
| Entrar num APK gerado por você | A impressão SHA-1 da sua chave cadastrada no Firebase | Titular |
| Enviar ramos ao repositório | Permissão de escrita no GitHub | Titular |

Estes quatro itens não foram executados na conferência desta página. A recusa da API à origem `localhost` foi.

## Para onde ir agora

- [Estrutura de pastas](../referencia/estrutura-de-pastas.md), para achar cada coisa.
- [Limites e dependências](../arquitetura/limites-e-dependencias.md), para saber o que cada parte pode conhecer.
- [Mudança OpenSpec](../guias/mudanca-openspec.md), antes de mudar um comportamento.

Conferido em 2027-01-02.
