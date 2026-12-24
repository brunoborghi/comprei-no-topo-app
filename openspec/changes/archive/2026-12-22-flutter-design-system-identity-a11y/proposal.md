# Proposal: Identidade visual Flutter, catálogo Widgetbook e acessibilidade

## Why

A plataforma já tem tokens, primitivos e dois temas, mas a navegação ainda lê como um dashboard genérico: superfícies ameixa, hierarquia tipográfica comprimida, mobile com texto miúdo e quase nenhum controle de acessibilidade no menu do usuário. O Flutter passa a liderar a identidade visual; o catálogo Widgetbook precisa nascer já no look novo, não como museu do visual atual.

## What Changes

- **BREAKING (visual):** substituir `Obsidian Violet` / `Editorial Light` lavanda pela identidade nova. Dark grafite sóbrio; light em papel quente; roxo permanece só como marca, CTA, seleção e série principal.
- Chrome do tema claro (sidebar, header e bottom bar) em grafite `#16141A`, com tokens próprios de texto, muted, acento e borda. Conteúdo, drawers e sheets continuam em papel.
- Escala tipográfica editorial: desktop `22 / 16 / 15 / 13 / 12`, KPI `28`; mobile com piso maior (`corpo 16`, `KPI 24`, `bottom bar 13`, header `20`). `11px` fica exclusivo de eixo de gráfico.
- Menu `Conta, Nuvem & Preferências` ganha tamanho de texto (`100/115/130/150/200`), alto contraste, reduzir movimento e densidade. O piso WCAG AA vale com o menu desligado.
- Preferências novas sincronizam como `theme`: local imediato, perfil autenticado na nuvem, defaults seguros em documento antigo.
- Catálogo Widgetbook 3 no mesmo repositório, primeira leva completa (foundations, primitivos, patterns, charts, shell, overlays, 9 seções, login e admin) já na identidade nova.
- `design-tokens.json` passa a ser publicado a partir do Flutter. Splash, preloader e `theme-color` acompanham o canvas novo.
- Fora desta change: extrair o Design System como package/microapp publicado, Widgetbook Cloud e redesenho funcional das 9 seções.

## Capabilities

### New Capabilities

*(Nenhuma. Catálogo, identidade e acessibilidade entram em capabilities já existentes.)*

### Modified Capabilities

- `shell-and-design-system`: Flutter lidera a identidade; temas grafite/papel; chrome grafite no claro; escala tipográfica desktop/mobile; piso de acessibilidade; menu completo de preferências; catálogo Widgetbook na identidade nova.
- `app-branding-and-splash`: splash, preloader e boot deixam `#120E20` e passam a usar o canvas da identidade nova, respeitando reduzir movimento.
- `auth-and-sync`: o perfil hidrata e persiste `textScale`, `highContrast` e `reduceMotion`, além de `theme`, `density` e `startMasked`.

## Impact

- **`comprei-no-topo-app`:** `openspec/contracts/design-tokens.json`, `firestore-contract.json`, `lib/core/theme/`, shell, primitivos, menu da conta, splash/web, Widgetbook, testes de widget e analyze.
- **API:** nenhuma rota nova. Se o perfil for lido/escrito via Firestore pelo cliente, o contrato de campos opcionais basta; documentos antigos hidratam com default.
- **Web protótipo:** deixa de ser fonte visual. Qualquer alinhamento posterior segue os tokens publicados pelo Flutter.
- **Changes paralelas:** `admin-dividend-source-reconciliation` pode acrescentar `Recalcular carteira` no mesmo menu; esta change preserva essa ação e só acrescenta o bloco de acessibilidade.
