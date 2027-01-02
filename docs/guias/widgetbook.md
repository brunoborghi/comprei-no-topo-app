# Usar o catálogo

Para quem desenha ou altera um componente ou uma tela. Ao fim, você sabe abrir o catálogo, achar uma história e acrescentar a sua.

O catálogo usa o pacote Widgetbook e dados fictícios. Não abre o Firebase, não chama a API e não mede.

## Pré-requisito

`flutter pub get` executado e o Chrome instalado.

## Abrir

```bash
flutter run -d chrome -t widgetbook/main.dart
```

O menu tem fundamentos, componentes por família, gráficos, padrões e telas. Os controles laterais mudam a largura, o tema e as demais condições de exibição.

## Acrescentar um componente

1. Crie o componente em `lib/core/widgets`, com o nome começando por `Cnt`.
2. Escreva a história com `CatalogStory`, no arquivo da família em `lib/widgetbook/stories/`. Escreva o nome, a família e `covers` como literais: o verificador lê o código, não executa.
3. Mostre na mesma prancha as variantes e os estados, inclusive desabilitado, carregando e erro, quando houver.
4. Uma parte que só existe junto de outro componente entra em `covers` da história dele. Uma peça sem desenho próprio entra na lista de exceções de [catalog_check.cjs](../../tool/design/catalog_check.cjs), com o motivo.
5. Gere as imagens: [Atualizar as imagens de referência](imagens-de-referencia.md).

## Acrescentar o estado de uma tela

1. Abra o arquivo da área em `lib/widgetbook/stories/screens/`.
2. Acrescente um `ScreenState` à `ScreenStory` da tela, com a página de verdade e dados de `lib/shared/showcase/` ou de uma fixture do catálogo.
3. Cubra pronto, carregando, vazio, falha e valores ocultos.
4. Área nova: inclua a lista dela em [screens.dart](../../lib/widgetbook/stories/screens/screens.dart), na ordem do menu.

História de tela não tem imagem de referência. Ela serve aos testes de largura e às capturas do PR.

## Como conferir

```bash
node tool/design/catalog_check.cjs
flutter test test/widgetbook
```

O primeiro comando acusa componente sem história ou sem imagem, e imagem sem história. O segundo abre o catálogo e confere as pranchas; leva alguns minutos.

Conferido em 2027-01-02.
