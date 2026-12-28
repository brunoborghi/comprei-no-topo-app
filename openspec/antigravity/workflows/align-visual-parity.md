---
title: Align Visual, Charts & Screens with the Flutter Design System
description: Confere tema, moldura, gráficos (fl_chart e TradingView local) e o layout das telas contra os tokens, as especificações e o catálogo do Flutter.
---

# Workflow `/align-visual-parity`

Pode ser executado no app inteiro ou em uma tela (ex.: `/align-visual-parity mercado`). A referência é o próprio Flutter.

1. **Ler as fontes:** `openspec/contracts/design-tokens.json`, `.agents/rules/03-responsive-design-tokens.md`, `.agents/rules/06-charts-and-screen-parity.md`, `openspec/antigravity/VISUAL_BLUEPRINT.md`, `openspec/flutter-overrides.md` e a especificação da área.
2. **Abrir o catálogo:** `flutter run -d chrome -t widgetbook/main.dart`.
3. **Tema e moldura:** cor, fonte, raio, espaço e duração vêm de `lib/core/theme`. Ícones em `LucideIcons.*`. Sem componentes genéricos do Material.
4. **Gráficos:** os analíticos usam os componentes `fl_chart` de `lib/core/widgets/`. O Mercado ao Vivo usa o TradingView local de `assets/charts/`. Não acrescentar outra biblioteca.
5. **Telas:** listar seções, KPIs, filtros, gráficos e ações da página atual e conferir que nada foi omitido sem decisão registrada.
6. **Validar:** `flutter analyze`, `flutter test`, `node tool/design/literals_check.cjs` e `flutter build web --release`. Reportar o resultado por tela.
