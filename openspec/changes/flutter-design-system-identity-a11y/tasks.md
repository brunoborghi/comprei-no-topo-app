# Tasks: Identidade visual Flutter, catálogo Widgetbook e acessibilidade

## 1. Tokens, temas e tipografia

- [x] 1.1 Publicar em `openspec/contracts/design-tokens.json` os temas grafite sóbrio e papel quente, o grupo de chrome, a escala editorial desktop/mobile e os modificadores de alto contraste; verificar que o JSON valida e que canvas dark é `#101114` e canvas light é `#F4F1EA`.
- [x] 1.2 Atualizar `CntColors` / `CntTheme` para os novos tokens, incluindo chrome no tema claro; verificar com teste de tema que light chrome é `#16141A` e que `textPrimary` de conteúdo não é usado como texto da sidebar clara.
- [x] 1.3 Aplicar os perfis tipográficos desktop (`pageTitle >= 22`, `kpi >= 28`) e mobile (`body >= 16`, `kpi >= 24`, header `>= 20`, bottom bar `>= 13`); verificar com teste de `CntTextStyles` nos dois perfis.
- [x] 1.4 Fazer header, bottom bar e cards de KPI lerem os tokens, removendo `fontSize` hardcoded menor e o `FittedBox(scaleDown)` como regra do valor; verificar com widget test em 390px de que o título do header e o rótulo da barra respeitam o piso mobile.

## 2. Chrome, splash e governança visual

- [x] 2.1 Pintar sidebar, header e bottom bar com tokens de chrome nos dois temas; verificar com widget test do shell em 1200px e 390px no tema claro de que o chrome é grafite e o conteúdo permanece em papel.
- [x] 2.2 Atualizar splash Android, preloader web, `theme-color` e boot screen para o canvas da identidade, respeitando reduzir movimento; verificar que `#120E20` não permanece em `web/index.html`, `web/manifest.json` e no boot.
- [x] 2.3 Atualizar `AGENTS.md` e a regra de tokens para Flutter como fonte visual, sem paridade 1:1 obrigatória com o protótipo web; verificar que a regra cita `design-tokens.json` publicado pelo Flutter.

## 3. Acessibilidade de piso e menu

- [x] 3.1 Honrar `textScaler`, `highContrast` e `disableAnimations` do sistema e aplicar `max(sistema, preferência)` na escala de texto; verificar com widget test em 200% de que header, bottom bar e um KPI continuam visíveis.
- [x] 3.2 Expor Semantics nos controles do shell, pager e menu da conta; verificar com teste de semantics de que busca, privacidade e abas têm nome acessível.
- [x] 3.3 Acrescentar ao menu `Conta, Nuvem & Preferências` tamanho de texto, alto contraste, reduzir movimento e densidade, com controles do DS; verificar com widget test desktop e mobile de que as quatro opções aparecem e alteram o tema/layout.
- [x] 3.4 Aplicar densidade `confortavel`/`compacta` em padding e linhas sem reduzir alvo abaixo de `44x44dp`; verificar com widget test do pager e de uma lista nos dois modos.
- [x] 3.5 Persistir `textScale`, `highContrast` e `reduceMotion` no dispositivo e no perfil autenticado, com defaults para documento antigo; verificar com teste de hidratação de perfil sem os campos novos e com `firestore-contract.json` atualizado.
- [x] 3.6 Aceitar `textScale`, `highContrast` e `reduceMotion` nas regras publicadas do Firestore e preservar a preferência local quando a gravação na nuvem falhar; verificar com teste de que um erro de preferência não reaplica o perfil anterior.

## 4. Catálogo Widgetbook

- [x] 4.1 Adicionar Widgetbook 3 estável como entrypoint isolado, com addons de tema, viewport, text scale e semantics; verificar que o catálogo sobe sem login, Firebase ou Cloud Run.
- [x] 4.2 Catalogar foundations, primitivos (incluindo pager), patterns, gráficos, shell, overlays, 9 seções, login e admin com fixtures na identidade nova; verificar que cada seção tem story populada e que logos usam monograma sem rede.
- [x] 4.3 Incluir stories de alto contraste, densidade, 200% de texto e chrome claro; verificar no viewport 390 e 1200 que o look novo é o default do catálogo.

## 5. Integração

- [x] 5.1 Rodar `flutter analyze --no-pub` e `flutter test --no-pub` com 0 issues e 100% verde.
- [x] 5.2 Validar `openspec validate --change flutter-design-system-identity-a11y` sem erro.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Depois do archive, o protótipo web só deve seguir os tokens publicados pelo Flutter.
