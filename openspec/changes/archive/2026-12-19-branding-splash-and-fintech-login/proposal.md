# Proposal

## Why

A primeira impressão do **Comprei no Topo** no Android e na Web ainda utiliza o ícone padrão do Flutter, splash vazia sem identidade visual e uma tela de login com texto técnico e layout genérico. Alinhar o ícone nativo, a splash/carregamento e uma tela de login inspirada em fintechs premium (além da foto do perfil Google do usuário) eleva a percepção de qualidade sem quebrar a invariante de segurança de Zero Acesso Visitante.

## What Changes

- **Ícone Android da marca**: substituir o ícone padrão por *Adaptive Icon* (`mipmap-anydpi-v26` com background gradiente violeta `#8B5CF6` -> `#5B21B6`, foreground com a silhueta do pico na *safe zone* e versão `monochrome` para Android 13+) além dos PNGs legados (`mipmap-mdpi` a `mipmap-xxxhdpi`).
- **Splash & Boot Contínuo (Obsidian Dark `#120E20` fixo)**:
  - Splash nativa Android (`values-v31/styles.xml` para Android 12+ SplashScreen API + `drawable/launch_background.xml` / `drawable-v21` para versões anteriores) com fundo `#120E20` e logo centralizado.
  - Preloader inline na Web (`web/index.html`) com fundo `#120E20`, SVG oficial da marca, shimmer sutil e fade-out automático no evento `flutter-first-frame`.
  - Tela de carregamento Flutter (`_CheckingGateScreen`) redesenhada com logo 64px, aura violeta sutil, barra de progresso fina e cópia amigável (*"Preparando sua carteira..."*), com transição `AnimatedSwitcher` (280ms).
- **Tela de Login Fintech Showcase (Estilo B) + Acesso Restrito coerente**:
  - Layout responsivo: 2 colunas editoriais no Desktop/Web (`>= 1024px`) e composição vertical fluida no Mobile (`< 768px`), suportando Obsidian Dark e Editorial Light.
  - Showcase ilustrativo em `CustomPaint` + `RepaintBoundary` (curva patrimonial violeta com ponto luminoso no pico e pílulas de capacidades reais do app).
  - Botão oficial **"Entrar com Google"** construído com `CntPressable` + `CntHaptics.medium()` e logo oficial "G" em SVG.
  - `_ForbiddenGateScreen` alinhado à mesma linguagem visual, mantendo bloqueio total a contas fora da allowlist.
- **Avatar com Foto Google do Usuário**:
  - Expor `photoUrl` (proveniente de `FirebaseAuth.currentUser?.photoURL`) no `UserProfileEntity` / sessão e criar `CntUserAvatar` reutilizável (header, sidebar e menu de conta) com fallback gracioso para iniciais.

## Capabilities

### New Capabilities
- `app-branding-and-splash`: Identidade nativa de lançamento (ícone adaptativo Android + monochrome, splash nativa Android 12+ e legada, preloader Web em `web/index.html` e tela de boot Flutter contínua).

### Modified Capabilities
- `auth-and-security`: Evolução visual do Login Gate (Fintech Showcase responsivo com botão Google customizado), `_CheckingGateScreen`, `_ForbiddenGateScreen` e exibição da foto de perfil Google do usuário autenticado, mantendo 100% da regra de Zero Acesso Visitante e allowlist.

## Impact

- **Android**: `android/app/src/main/res/mipmap-anydpi-v26/`, `mipmap-*/ic_launcher.png`, `drawable/ic_launcher_*.xml`, `drawable/launch_background.xml`, `drawable-v21/launch_background.xml`, `values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`.
- **Web**: `web/index.html`.
- **Flutter Auth & Core**: `lib/features/auth/domain/entities/user_profile_entity.dart`, `lib/features/auth/data/`, `lib/features/auth/presentation/widgets/auth_login_gate.dart`, `lib/features/auth/presentation/widgets/auth_account_button.dart`, `lib/core/widgets/cnt_primitives.dart`, `lib/core/widgets/app_shell.dart`.
- **Testes**: testes de widget para `AuthLoginGate` (checking, signIn, forbidden) e `CntUserAvatar`.
