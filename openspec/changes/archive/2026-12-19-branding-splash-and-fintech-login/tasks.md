# Tasks

## 1. Android Adaptive Icon & Native Splash

- [x] 1.1 Criar vector drawables nativos (`drawable/ic_launcher_background.xml`, `drawable/ic_launcher_foreground.xml`, `drawable/ic_launcher_monochrome.xml`) e `mipmap-anydpi-v26/ic_launcher.xml` com o logo oficial do Comprei no Topo na safe zone, além de regenerar os PNGs fallback em `mipmap-mdpi`..`xxxhdpi`, verificando a presença de todos os recursos e build Android sem erros.
- [x] 1.2 Configurar splash nativa Android em `#120E20` fixo (`drawable/ic_splash_brand.xml`, `drawable/launch_background.xml`, `drawable-v21/launch_background.xml`, `values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`) e validar que o APK compila e abre sem flash branco no emulador Android.

## 2. Web Preloader

- [x] 2.1 Adicionar preloader inline Obsidian Dark (`#120E20`) com o SVG oficial da marca e shimmer sutil em `web/index.html`, com remoção suave no evento `flutter-first-frame`, verificando no carregamento da Web que não há tela branca inicial.

## 3. Avatar com Foto Google

- [x] 3.1 Adicionar `photoUrl` opcional em `UserProfileEntity` e popular a partir de `FirebaseAuth.currentUser?.photoURL` na camada de dados de autenticação, mantendo testes unitários de auth passando (`flutter test`).
- [x] 3.2 Criar widget `CntUserAvatar` (foto Google com fallback para iniciais) em `lib/core/widgets/cnt_primitives.dart`, integrá-lo no menu de conta (`auth_account_button.dart`) e no shell (`app_shell.dart`), e adicionar teste de widget validando ambos os estados (com foto e fallback).

## 4. Tela de Carregamento Flutter & Login Fintech Showcase

- [x] 4.1 Redesenhar `_CheckingGateScreen` com `CntBrandMark(size: 64)`, glow violeta sutil respeitando `disableAnimationsOf`, barra de progresso fina e cópia *"Preparando sua carteira..."*, envolvendo transições de `AuthLoginGate` em `AnimatedSwitcher` (280ms).
- [x] 4.2 Implementar `_SignInGateScreen` no estilo Fintech Showcase (Estilo B) responsivo (2 colunas no Desktop/Web e empilhado no Mobile), com `CustomPaint` da curva patrimonial violeta em `RepaintBoundary`, botão Google com SVG oficial via `CntPressable` + `CntHaptics.medium()`, e atualizar `_ForbiddenGateScreen` para a mesma linguagem editorial; adicionar testes de widget cobrindo `checking`, `signIn` (mobile/desktop) e `forbidden` e rodar `flutter analyze` + `flutter test`.
