# Tarefas: Modo rua (app)

Ler `proposal.md` e `design.md` desta pasta antes de começar. As tarefas A.x são da API e estão na mudança de mesmo nome em `comprei-no-topo-api`. Nenhum nome de rede, identificador de ponto de acesso, ticker ou valor do titular entra em arquivo versionado, teste ou log.

Aceite comum do app: `flutter analyze` com 0 problemas, `flutter test` verde, `node tool/contracts/check.cjs`, `node tool/architecture/check.cjs` e `node tool/design/literals_check.cjs` sem aumento.

Ordem: a Onda 0 e a Onda 1 rodam sozinhas. As quatro frentes da Onda 2 rodam em paralelo, cada uma com os seus arquivos. A Onda 3 roda sozinha, no fim.

## 0. Onda 0 · Prova em aparelho

Não depende da API. Nada desta onda vai para a `main` além de `prova.md`. Se 0.1, 0.2 ou 0.3 falhar, a mudança para e vira pergunta.

- [x] 0.1 Q-01: app de prova com `network_info_plus` e `permission_handler` no aparelho do responsável. Registrar o que volta com a permissão "durante o uso" concedida, negada, e com a localização desligada; em Wi-Fi, em dados móveis e trocando de faixa do roteador. Medir o tempo da leitura na entrada a frio.
- [x] 0.2 Q-02: `local_auth` com `biometricOnly: true`. Confirmar que a tela do sistema não oferece senha, PIN nem padrão, e o que volta sem biometria cadastrada e depois de cinco tentativas erradas. Feito, menos o aparelho sem biometria cadastrada, que passa à tarefa 1.8.
- [x] 0.3 Q-03: `MainActivity` como `FlutterFragmentActivity` num branch de prova. Conferir o canal `comprei_no_topo/home_widget`, o toque em push e o login do Google. Feito, menos o toque em push, que passa à tarefa 1.8.
- [x] 0.4 Q-04: página de prova com `navigator.credentials.create` e `get` (D6) no domínio de produção, no Chrome do computador e do Android. Registrar se a verificação do usuário volta ligada e se o navegador aceita a senha do aparelho.
- [x] 0.5 Escrever `prova.md` com as quatro respostas e os ajustes que elas pedem no `design.md`.

## 1. Onda 1 · Base

Depende da Onda 0 aprovada e da tarefa A.1.3 da API (regras publicadas). Dono único de `pubspec.yaml`, `AGENTS.md`, `android/app/src/main/AndroidManifest.xml`, `MainActivity.kt`, `lib/core/di/` e `openspec/contracts/firestore-contract.json`.

- [x] 1.1 Pacotes `network_info_plus` 8 e `permission_handler` 12 (V-02), e `androidx.biometric:biometric` em `android/app/build.gradle.kts` (V-01); tabela de stack de `AGENTS.md`. Permissões `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_WIFI_STATE` e `USE_BIOMETRIC` no manifesto. `MainActivity` como `FlutterFragmentActivity`.
- [x] 1.2 Contrato: `safety` e `trustedNetworks` em `firestore-contract.json`, com os campos de D4, iguais às regras publicadas pela API (D1 de lá). `node tool/contracts/check.cjs` verde.
- [x] 1.3 Testes e D1: entidades e `StreetPolicy`. Uma linha de teste por estado e por motivo; a validade de 1 minuto com `clock`; rede que muda com o app aberto; leitura vazia, lenta e com `02:00:00:00:00:00`.
- [x] 1.4 Testes e D3: `NetworkFingerprint`. Mesmo sal e mesma rede dão o mesmo hash; nome com e sem aspas dá o mesmo hash; identificador em maiúsculas e minúsculas dá o mesmo hash; nome certo com ponto novo é `newPoint`.
- [x] 1.5 Testes e D4, D5: `StreetRepository` sobre o Firestore nomeado, com a cópia local por titular. Pedido pendente com a hora do servidor; pronto depois de 1 hora; vencido depois de 24 horas; pedido novo substitui o anterior.
- [x] 1.6 D6: interface `UnlockGate` e `NetworkReader`; implementação Android: `network_info_plus` para a rede e o canal nativo `comprei_no_topo/street` para a biometria, com `availability` e `unlock` em Kotlin (`BiometricPrompt`, só `BIOMETRIC_STRONG`) e teste unitário do módulo Android para cada resultado; implementação Web de `NetworkReader` que devolve "sem leitura"; `passkey_unlock_gate.dart` criado devolvendo "indisponível" (a frente 2D preenche). Registro por plataforma em `lib/core/di/`.
- [x] 1.7 Testes (`bloc_test`) e D2: `StreetCubit` completo, com leitura da conta, leitura da rede, desbloqueio, volta do segundo plano, pedido, confirmação e cancelamento. Fornecido em `lib/app/app.dart` sem mudar o comportamento ainda: com o modo desligado, nada muda.
- [ ] 1.8 Aceite comum do app. Em aparelho, com o APK do CI: toque em notificação abre o app com a atividade nova; aparelho sem biometria forte cadastrada devolve `noneEnrolled`; cinco erros seguidos, sem cancelar, devolvem o bloqueio. Feita a parte da máquina; falta a parte em aparelho, do responsável.

## 2. Onda 2 · Quatro frentes em paralelo

Dependem da Onda 1 na `main`. Nenhuma frente edita arquivo de outra.

### 2A. Portão e tela de bloqueio

Dona de `lib/app/app.dart`, `lib/app/notices.dart`, `presentation/widgets/street_gate.dart`, `presentation/pages/street_lock_page.dart` e `presentation/street_texts.dart`.

- [x] 2A.1 Testes de widget e D2: `StreetGate` entre `AuthLoginGate` e `AssetLogoScope`. Em `locked` e `unknown`, nenhuma rota é montada.
- [x] 2A.2 Testes e D2, itens 3 e 4: a hidratação de `app.dart` só dispara em `off`, `home` ou `unlocked`. Ao bloquear com o app aberto, carteira e alertas são limpos e as requisições em curso canceladas; ao desbloquear, recarregam. Teste que prova que nenhuma chamada a `/api/*` de carteira nem assinatura de alertas acontece em `locked`.
- [x] 2A.3 D2, item 6: `AppNotices` só assina em estado aberto.
- [x] 2A.4 Testes de widget e D8: `StreetLockPage` com cada motivo, as ações de cada um, "Sair da conta" e o pedido pronto. Teste que a tela não contém e-mail, apelido de rede nem valor. Botão de abrir os ajustes pendente, Onda 3: por ora a tela diz onde ligar.
- [x] 2A.5 Leitor de tela, teclado na Web e os três breakpoints.

### 2B. Aba Segurança

Dona de `lib/features/auth/presentation/widgets/auth_account_button.dart`, `presentation/widgets/street_settings.dart` e `presentation/widgets/street_pending_card.dart`.

- [x] 2B.1 `_AccountTab.security` com o rótulo "Segurança", entre "Preferências" e "Carteira".
- [x] 2B.2 Testes de widget e D8: chave, linha de estado, lista de redes com Renomear e Remover.
- [x] 2B.3 Testes e D5: primeira ativação (painel da localização, permissão, apelido, biometria); "Cadastrar esta rede" e "Incluir este ponto" com o cartão de pedido, a contagem, Cancelar e Confirmar.
- [x] 2B.4 Variações da Web (passkey deste navegador) e do iOS (texto informativo), de D8.

### 2C. Widget do Android

Dona de `android/app/src/main/kotlin/com/compreinotopo/comprei_no_topo_app/widget/`, `android/app/src/test/` e `lib/app/home_widget_sync.dart`.

- [x] 2C.1 Testes em Kotlin e D7: `locked` no canal e no `WidgetStore`; retrato apagado ao bloquear; `WidgetWorker` sem chamada de rede quando bloqueado.
- [x] 2C.2 Testes e D7: resposta `locked: true` da rota (tarefa A.2.3 da API) grava o bloqueio. Até a rota existir, o teste usa a resposta combinada em D3 da API.
- [x] 2C.3 Face bloqueada em `WidgetFace`, com as três imagens de referência e a descrição para o leitor de tela.
- [x] 2C.4 `home_widget_sync.dart` envia `locked` a cada mudança do modo na conta.

### 2D. Passkey na Web

Dona de `data/datasources/passkey_unlock_gate.dart` e dos testes dele.

- [x] 2D.1 Testes e D6: criar e usar a passkey por `package:web`, conforme a prova 0.4. Verificação do usuário obrigatória; `userHandle` do titular; navegador sem suporte devolve `noBiometrics`; erro sem nome conta como "não desbloqueou"; `timeout` de 5 minutos ao criar.
- [x] 2D.2 Remover a passkey deste navegador apaga só o identificador local.

### 2E. Fechamento da Onda 2

Feito depois das quatro frentes, num PR só de contrato e documentos.

- [x] 2E.1 Contrato da rota do widget (tarefa A.2.4 da API): em `openapi.yaml`, o `200` aceita `PortfolioWidgetView`, com `locked: false`, ou `PortfolioWidgetLock`, com `locked: true` e a hora. Captura da API `4799ca2` copiada para `tool/contracts/contracts.runtime.json`, com `runtime.sha256` e `reference.json`. `node tool/contracts/check.cjs` verde, também com `--api` contra a `main` da API.
- [x] 2E.2 Falha de leitura do modo na API: o widget recebe `503` e mantém o retrato anterior; o push sai genérico. Decisão do responsável em 02/01/2027, registrada em D3 da API. Nada muda no Kotlin: `WidgetRefresh` só grava o bloqueio numa resposta `200` com `locked: true`.
- [x] 2E.3 Toque no push com o modo ligado: a mensagem chega sem `ticker`. Conferido no código: `PushService.taps` é `Stream<void>` e `AppNotices` só abre os avisos, sem ler os dados da mensagem.
- [x] 2E.4 Donos que faltaram na lista das frentes. 2A criou `lib/app/open_session.dart`. 2B ficou com `lib/app/account_tools.dart`, que liga a aba à gaveta da conta. 2D acrescentou `PasskeyEnrollment` a `domain/repositories/unlock_gate.dart`, `createPasskey` e `removePasskey` a `presentation/bloc/street_cubit.dart`, e o teste da passkey ao passo do Chrome em `.github/workflows/ci-pr.yml`.

Publicado em 02/01/2027: regras do Firestore, pelo responsável; Onda 2 da API na `main` (PR 172 de lá). PRs do app: 219 (2C), 223 (2D), 222 (2A) e 220 (2B).

## 3. Onda 3 · Endurecimento, pontos com nome e aceite

Depende das quatro frentes na `main` e da Onda 2 da API publicada. As duas condições valem desde 02/01/2027. Ler "Decisões da Onda 3" no `design.md` antes de começar.

Ordem: as frentes 3A e 3B rodam em paralelo, cada uma numa sessão e num PR, sem arquivo de `lib/` em comum. A frente 3B só é mesclada depois da tarefa A.3.3 da API (regras com `pointLabels` publicadas pelo responsável) e depois da 3A. A frente 3C roda sozinha, no fim.

### 3A. Parte nativa

Dona de `android/app/src/main/kotlin/com/compreinotopo/comprei_no_topo_app/StreetChannel.kt`, `StreetBiometrics.kt`, dos arquivos Kotlin novos que criar fora de `widget/` e dos testes deles; de `data/datasources/biometric_unlock_gate.dart`, `domain/repositories/unlock_gate.dart`, `domain/services/street_policy.dart`, `presentation/bloc/street_cubit.dart`, `presentation/pages/street_lock_page.dart`, `presentation/street_texts.dart` e `lib/app/app.dart`. Cria `domain/repositories/street_device.dart` e `data/datasources/street_device_channel.dart`, com o registro em `lib/core/di/`.

- [x] 3.1 T-03: em `unlocked`, `FLAG_SECURE` ligado pelo canal `comprei_no_topo/street` (método `setSecure`); desligado em `off` e `home`. A porta é `StreetDevice.setSecure(bool)`; quem chama é um ouvinte do `StreetCubit` em `lib/app/app.dart`. Na Web e no iPhone a porta não faz nada. Teste em Kotlin e teste do ouvinte.
- [x] 3.2 T-06: chave do Android Keystore criada na primeira ativação, com `setInvalidatedByBiometricEnrollment(true)`, e usada no `BiometricPrompt` por `CryptoObject`. Chave invalidada devolve `changed` no canal, que vira o motivo `biometricsChanged`. "Confirmar nova biometria" só aparece em rede segura, recria a chave e pede a biometria. Testes em Kotlin e de `StreetPolicy` e `StreetCubit`.
- [x] 3.8 Botão "Abrir os ajustes" na tela de bloqueio: `noPermission` abre os ajustes do app, `locationOff` os de localização e `noBiometrics` o cadastro de biometria do sistema (com a tela de segurança como reserva). Método `openSettings(kind)` no canal, `StreetDevice.openSettings`, método no `StreetCubit` e a ação em `street_lock_page.dart`. Ao voltar ao app, o estado é lido de novo. Testes em Kotlin e de widget.
- [x] 3.12 Aceite comum do app e os testes do módulo Android. PR próprio, sem mesclar.

### 3B. Aba, pontos com nome, catálogo e ajuda

Dona de `domain/entities/trusted_network.dart`, `domain/repositories/street_repository.dart`, `data/models/trusted_network_model.dart`, `data/datasources/street_remote_datasource.dart`, `street_local_datasource.dart`, `data/repositories/street_repository_impl.dart`, `presentation/widgets/street_settings.dart`, `street_pending_card.dart`, do arquivo novo `presentation/widgets/street_points.dart`, de `openspec/contracts/firestore-contract.json`, `tool/contracts/README.md` e `reference.json`, das histórias novas em `lib/widgetbook/` e dos arquivos de ajuda e busca. Não edita `street_cubit.dart` antes de a 3A estar na `main`.

- [x] 3.10 Decisão do responsável em 02/01/2027 (V-04): lista de pontos com nome. Entidade e modelo com `pointLabels`; `StreetRepository.renamePoint`; `removePoint` apaga também o nome. Testes de modelo e de repositório: nome ausente, nome de ponto que não existe mais, limite de 40 caracteres.
- [x] 3.13 Contrato: `pointLabels` em `trustedNetworks`, contrato Firestore 1.13.0 (a 1.12.0 ficou com `medicao-de-produto`), igual à regra da API (D1 de lá, tarefa A.3.1). `node tool/contracts/check.cjs` verde.
- [x] 3.14 Testes de widget e D8: cada rede abre a lista "Pontos de acesso". Cada linha mostra o nome, ou "Ponto N" na ordem de cadastro, a marca "Você está neste ponto" e as ações Renomear e Remover. O último ponto não tem Remover: a aba oferece remover a rede. Ao confirmar um pedido de rede ou de ponto, o cartão pede o nome do ponto, opcional. As ações chegam por callback até a 3A entrar na `main`; depois disso, a 3B traz a `main` e acrescenta ao `StreetCubit` só o método `renamePoint`. Ligada ao `StreetCubit.renamePoint` em 02/01/2027, com a 3A na `main`.
- [x] 3.3 Catálogo Widgetbook: tela de bloqueio em cada motivo, a aba em cada estado de D8 e a lista de pontos com e sem nome. Dados sintéticos e data fixa, sem `DateTime.now()`.
- [x] 3.4 Ajuda e busca: "modo rua", "bloqueio", "biometria", "rede segura" e "ponto de acesso" levam à aba Segurança.
- [x] 3.15 Aceite comum do app. PR próprio, sem mesclar. Feito no PR 239: CI verde com a 3A e a `main` dentro, em 02/01/2027.

Desvios da 3B, registrados aqui porque não pedem mudança de código agora:

- O contrato Firestore ficou na 1.13.0, porque a `medicao-de-produto` já tinha usado a 1.12.0.
- Arquivos fora da lista da frente: `lib/app/account_tools.dart` e `auth_account_button.dart` (a busca abre a conta na aba Segurança), `lib/core/copy/cnt_terms.dart` (ajuda "Rede segura") e `campos.csv`, exigido pelo verificador de contratos.
- A cópia local não guarda os nomes dos pontos, como já não guardava os apelidos das redes.
- O ponto atual é descoberto na aba pelo leitor de Wi-Fi, porque o estado do cubit só informa a rede.
- `StreetCubit.renamePoint` segue o padrão de `removePoint` e não recusa o pedido com o app bloqueado. A aba não abre nesse estado, então a pessoa não chega lá.

### 3C. Aceite final

Sozinha, depois de 3A e 3B na `main` e de A.3.3.

- [ ] 3.5 Aceite comum do app com tudo junto.
- [ ] 3.6 Passo a passo em `roteiro-aparelho.md`, que também cobre as pendências de aparelho das tarefas 1.8 e A.2.6. No aparelho do responsável: ligar em casa; sair para dados móveis com o app aberto; abrir na rua; 1 minuto fora do app; pedir para desligar na rua e confirmar depois de 1 hora; trocar de faixa do roteador e dar nome ao ponto novo; renomear e remover um ponto; negar a permissão e usar "Abrir os ajustes"; desligar a localização; cadastrar uma digital nova e confirmar a biometria em casa; captura de tela recusada na rua; widget bloqueado; push genérico; Chrome do computador e do celular.
- [ ] 3.7 `validacao.md` com o que foi observado em 3.6 e uma semana de uso. Arquivar a mudança.

### Fora da Onda 3

- [ ] 3.9 Medição (regra 8 de `AGENTS.md`). Decisão do responsável em 02/01/2027: a Onda 3 segue sem medição. Os eventos da seção "Medição" de `proposal.md` entram em `openspec/contracts/analytics-events.json` numa entrega curta, depois que o catálogo estiver na `main` (mudança `medicao-de-produto`). Nenhum parâmetro leva rede, ponto, apelido, nome de ponto nem motivo com dado do aparelho.
- [x] 3.11 "Sessão alterada". Decisão do responsável em 02/01/2027: correção à parte, em sessão e PR próprios, fora desta mudança. Ao sair da conta, ou ao bloquear durante a leitura da carteira, `PortfolioRepositoryImpl.watchPortfolio` solta o erro sem tratamento. A carteira é limpa nos dois casos. O defeito é anterior ao modo rua.
  - Corrigido no PR 241, em 02/01/2027, só em `portfolio_repository_impl.dart`: o cancelamento por troca de sessão sai pelo stream, e só chega a quem ainda ouve. Os demais erros seguem para o registro.
