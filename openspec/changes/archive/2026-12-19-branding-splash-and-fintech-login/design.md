# Design

## Context

Veja `proposal.md` para a motivação. Atualmente:
- `android/app/src/main/res/mipmap-*/ic_launcher.png` usa o ícone padrão do Flutter sem *Adaptive Icon* (`mipmap-anydpi-v26`).
- `launch_background.xml` está vazio e não há `values-v31/styles.xml` para a Splash Screen API do Android 12+.
- `web/index.html` carrega `flutter_bootstrap.js` sem preloader visual.
- `AuthLoginGate` (`lib/features/auth/presentation/widgets/auth_login_gate.dart`) exibe telas básicas de `checking`, `signIn` e `forbidden`, enquanto `UserProfileEntity` não carrega `photoUrl` do `FirebaseAuth.currentUser`.

## Goals / Non-Goals

**Goals:**
- Continuidade visual sem flash branco/preto desde o ícone Android e splash nativa / preloader Web até a tela de carregamento Flutter e o Login Showcase.
- Zero dependências externas novas para ícones ou gráficos de showcase (Android Vector Drawables nativos + `CustomPaint` com `RepaintBoundary` no Flutter).
- Preservar 100% da invariante de Zero Acesso Visitante e allowlist (`openspec/specs/auth-and-security/spec.md`).

**Non-Goals:**
- Não adicionar login por e-mail/senha nem modo visitante.
- Não alterar o contrato de escrita do Firestore `/users/{uid}` para `photoUrl` (a foto é lida dinamicamente do `FirebaseAuth.currentUser?.photoURL` na sessão, com fallback para iniciais).

## Decisions

1. **Android Adaptive Icon via Vector Drawables nativos + PNGs fallback**
   - *Escolha*: `mipmap-anydpi-v26/ic_launcher.xml` apontando para `drawable/ic_launcher_background.xml` (gradiente `#8B5CF6` -> `#5B21B6`), `drawable/ic_launcher_foreground.xml` (pico branco + ponto `#E9D5FF` centralizados na *safe zone* de 66dp dentro do viewport 108dp) e `drawable/ic_launcher_monochrome.xml` (Android 13+ Material You), complementados por PNGs legados em `mipmap-mdpi`..`xxxhdpi`.
   - *Alternativa descartada*: `flutter_launcher_icons` adicionaria dependência de dev para rasterizar um logo que já é 100% vetorial.

2. **Obsidian Dark (`#120E20`) fixo na Splash Nativa Android e Preloader Web**
   - *Escolha*: manter `#120E20` fixo em `values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`, `launch_background.xml` e no preloader inline de `web/index.html`.
   - *Rationale*: evita clarão branco à noite e destaca o gradiente violeta do logo; assim que o Flutter monta, o tema escolhido pelo usuário (`ThemeCubit`) assume normalmente.
   - *Handoff Web*: remover/esmaecer o `#cnt-preloader` no evento `flutter-first-frame` (com fallback de segurança) para entrega contínua ao `_CheckingGateScreen`.

3. **Login Fintech Showcase (Estilo B) em `CustomPaint` + Layout Responsivo**
   - *Escolha*: no Desktop/Web (`>= 1024px`), layout editorial em 2 colunas (Esquerda 55%: marca + headline + Showcase Card com curva patrimonial violeta em `CustomPaint` dentro de `RepaintBoundary` e pílulas de capacidades; Direita 45%: card de autenticação com botão Google SVG oficial usando `CntPressable` + `CntHaptics.medium()`). No Mobile (`< 768px`), composição vertical com glow sutil no topo, showcase compacto e CTA Google ancorado na base.
   - *Acessibilidade & Performance*: respeitar `MediaQuery.disableAnimationsOf(context)`, usar exclusivamente `context.cnt` / `context.cntText` (`IBM Plex Sans` tabular) e `AnimatedSwitcher` (280ms) em `AuthLoginGate`.

4. **Avatar Google via `CntUserAvatar` + `photoUrl` na sessão**
   - *Escolha*: adicionar `photoUrl` opcional em `UserProfileEntity` populado a partir de `FirebaseAuth.currentUser?.photoURL` no `AuthRemoteDataSource` / `AuthRepositoryImpl`, renderizado por `CntUserAvatar` (círculo com borda sutil, `Image.network` com `errorBuilder` caindo para iniciais `profile.initials`).

## Risks / Trade-offs

- [URL de foto Google expirar ou falhar offline] → `CntUserAvatar` usa `errorBuilder` e `loadingBuilder` com fallback imediato para as iniciais do usuário, sem quebrar o layout.
- [Splash Android 12+ recortar o logo em círculo] → O drawable `ic_splash_brand` respeita a *safe zone* central de 288dp da SplashScreen API.
