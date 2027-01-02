# Design: Modo rua (app)

## Decisões do responsável

Respondidas em questionário, em 01/01/2027.

| # | Pergunta | Resposta |
|---|---|---|
| P-01 | Contra o que protege | Celular na mão errada. A checagem fica no aparelho |
| P-02 | Fora de uma rede segura | Tela de bloqueio inteira; nada da carteira é carregado antes |
| P-03 | Sinal de rede | Wi-Fi no celular; a Web é sempre rua |
| P-04 | Desbloqueio | Biometria do aparelho, sem aceitar a senha da tela |
| P-05 | Onde ficam a chave e as redes | Na conta, em todos os aparelhos. Redes como hash |
| P-06 | Widget do Android | Sempre a face bloqueada enquanto o modo estiver ligado |
| P-07 | Push | Texto genérico enquanto o modo estiver ligado |
| P-08 | iOS | Fora desta mudança |
| P-09 | Afrouxar na rua | Biometria, espera de 1 hora e biometria de novo |
| P-10 | Validade do desbloqueio | Enquanto o app está na tela e até 1 minuto fora dele |
| P-11 | Sem biometria ou com ela travada | Só abre em rede segura |
| P-12 | Reconhecer a rede | Nome e identificador do ponto de acesso |
| P-13 | Web | Passkey em toda abertura, com a mesma regra de 1 minuto |
| P-14 | Lugar na tela | Aba nova "Segurança" na gaveta Minha conta |
| P-15 | Nome | "Modo rua" |

## Decisões técnicas confirmadas

Propostas no plano e confirmadas pelo responsável em questionário, em 01/01/2027, todas na opção recomendada.

| # | Decisão | Motivo |
|---|---|---|
| T-01 | O apelido da rede é digitado ("Casa", "Trabalho"). O nome real do Wi-Fi nunca vai para o servidor | Senão o hash não serviria de nada |
| T-02 | Até 10 redes, cada uma com até 12 pontos de acesso | Cabe mesh grande; limita o documento |
| T-03 | Na rua e desbloqueado, o Android bloqueia captura de tela e esconde o app no seletor de apps | A miniatura do seletor guardaria a carteira |
| T-04 | Um pedido de afrouxar pendente por vez; pronto depois de 1 hora, vale por 24 horas | Igual ao desenho da Apple; evita pedido esquecido |
| T-05 | A API também bloqueia a rota do widget quando o modo está ligado | Cobre o aparelho em que o app ainda não abriu depois de o modo ser ligado em outro |
| T-06 | Chave do Android Keystore invalidada quando a biometria do aparelho muda; nesse caso o aparelho só abre em rede segura até o responsável confirmar lá | Sem isso, quem sabe a senha da tela cadastra a própria digital |
| T-07 | A passkey da Web é conferida só no navegador (verificação do usuário feita e credencial conhecida) | Quem consegue forjar a resposta também consegue pular o portão; a ameaça é o aparelho na mão errada |
| T-08 | Sem leitura do Wi-Fi em segundo plano | Exigiria localização "o tempo todo" |

## Decisões depois da prova em aparelho

Tomadas pelo responsável em questionário, em 01/01/2027, com o resultado de `prova.md`.

| # | Decisão | Motivo |
|---|---|---|
| V-01 | No Android, só biometria forte (classe 3), pedida por um canal nativo próprio. O pacote `local_auth` sai do plano | O `local_auth` 3.0.4 pede sempre fraca ou forte e não deixa restringir. Em aparelho cujo rosto é de classe fraca, só a digital abre. A chave de T-06 já exigiria o canal |
| V-02 | `permission_handler` fixado na versão 12 | A 13 exige compilar contra o Android 37 e o app compila contra o 36 |
| V-03 | Na Web, a passkey continua sendo o desbloqueio, mesmo aceitando o PIN do aparelho. A aba Segurança diz isso | A prova mostrou que o navegador aceita o PIN e que a página não tem como exigir biometria. Fechar a Web tiraria o app do computador enquanto o modo estivesse ligado |

## D1. Estados

`StreetPolicy` é Dart puro, em `lib/features/street_mode/domain/services/street_policy.dart`. Recebe a configuração da conta, a leitura da rede, o estado da biometria e o relógio, e devolve um estado.

| Estado | Quando | O que o app faz |
|---|---|---|
| `off` | Modo desligado na conta | Abre como hoje |
| `home` | Modo ligado e rede reconhecida | Abre como hoje |
| `locked` | Modo ligado, rede não reconhecida, sem desbloqueio válido | Tela de bloqueio; nada da carteira carrega |
| `unlocked` | `locked` depois da biometria, dentro da validade | Abre, com T-03 ativo |
| `unknown` | Configuração da conta ainda não lida | Tela de espera do portão; nada da carteira carrega |

Motivo do bloqueio, mostrado na tela (`StreetReason`):

| Motivo | Situação | Ação oferecida |
|---|---|---|
| `street` | Dados móveis, sem Wi-Fi (nome e identificador nulos, com permissão e localização em ordem) ou Wi-Fi não cadastrado | Desbloquear com biometria |
| `newPoint` | Nome cadastrado, ponto de acesso não visto | Desbloquear com biometria; depois, incluir o ponto (D5) |
| `noPermission` | Permissão de localização negada | Desbloquear com biometria; abrir a permissão |
| `locationOff` | Localização do aparelho desligada | Desbloquear com biometria; abrir os ajustes |
| `noBiometrics` | Sem biometria forte cadastrada ou sem sensor de classe 3 (V-01) | Abrir os ajustes do sistema. Sem desbloqueio (P-11) |
| `biometricsLocked` | O sistema devolveu bloqueio temporário ou permanente da biometria | Tentar de novo depois. Sem desbloqueio |
| `biometricsChanged` | T-06: a biometria mudou desde a ativação | Sem desbloqueio até abrir em rede segura e confirmar |
| `web` | Plataforma Web | Desbloquear com passkey |

Regras:

- **Na dúvida, é rua.** Qualquer leitura que falhe, demore mais de 3 segundos ou volte vazia dá `locked`. O Android devolve `02:00:00:00:00:00` como identificador quando não há permissão: esse valor conta como vazio. Na prova, ele veio com o nome nulo tanto sem permissão quanto com a localização desligada; quem separa `noPermission` de `locationOff` é o estado da permissão e do serviço de localização, lidos junto.
- **Cancelar não é motivo.** Quando a pessoa fecha a tela de biometria do sistema, o motivo não muda e o botão "Desbloquear" continua. Na prova, depois de cinco erros, o app recebeu só o cancelamento: o motivo `biometricsLocked` aparece apenas se o sistema devolver o bloqueio.
- **A leitura é rápida.** Na prova levou de 1 a 5 ms. O limite de 3 segundos fica como proteção, e o portão não ganha tela de espera própria para a rede.
- **Validade (P-10).** O desbloqueio guarda a hora em memória, nunca em disco. Ao voltar do segundo plano, vale se passou 1 minuto ou menos. Processo encerrado pelo sistema perde o desbloqueio.
- **Rede muda com o app aberto.** De `home` para rede não reconhecida: `locked` na hora. De `locked` ou `unlocked` para rede reconhecida: `home`.
- **A rede é lida** na entrada, na volta ao primeiro plano e a cada mudança de conectividade informada pelo `network_info_plus`/sistema. Sem sondagem por tempo.

## D2. Portão na sessão

O portão é estado de sessão, não só uma tela. Lido em `origin/main` em 01/01/2027:

- `lib/app/app.dart`: o ouvinte com `listenWhen: shouldHydrateAuthenticatedProfile` dispara `PortfolioSubscriptionRequested` e `PriceAlertsSubscriptionRequested` assim que a conta autentica. `AppNotices`, `AppSettingsSync` e `AppHomeWidgetSync` ficam acima do `AuthLoginGate`.
- `lib/features/auth/presentation/widgets/auth_login_gate.dart`: `_inside` decide quando o app abre.
- O roteador não tem `redirect` global; a sessão fica acima do Navigator.

Desenho:

1. `StreetCubit` (`lib/features/street_mode/presentation/bloc/`) é global, fornecido em `app.dart`. Estado: o de D1, mais o motivo e o pedido pendente.
2. Depois de `GET /api/auth/me` aprovar e do perfil lido, o cubit lê `/users/{uid}/safety/street` e `/users/{uid}/trustedNetworks` (no máximo 11 documentos) e a rede atual. Só então sai de `unknown`.
3. **A hidratação espera.** As duas assinaturas do ouvinte de `app.dart` passam a disparar quando a conta está autenticada **e** o estado é `off`, `home` ou `unlocked`. Tema e acessibilidade continuam sendo aplicados na autenticação: a tela de bloqueio precisa deles.
4. **Ao bloquear com o app aberto,** `PortfolioBloc` e `PriceAlertsBloc` recebem os mesmos eventos de assinatura com `isAuthenticated: false` que a saída da conta dispara em `app.dart`, e `SessionAccess.invalidate` cancela as requisições em curso. Ao desbloquear, a hidratação roda de novo.
5. **`StreetGate`** é um widget novo, filho direto de `AuthLoginGate` e pai de `AssetLogoScope`. Em `locked` e `unknown`, constrói só a tela de bloqueio; o Navigator e as rotas não são montados.
6. `AppNotices` e `AppHomeWidgetSync` leem o `StreetCubit`: avisos só assinam em estado aberto; o widget recebe `locked` (D7).
7. **Cópia local para decidir rápido:** `shared_preferences` guarda se o modo está ligado, o sal e os hashes, por titular. Se a leitura da conta falhar e a cópia disser "ligado", o estado é `locked`. Sem cópia e sem leitura, `unknown` com "Tentar de novo". A cópia com o modo ligado decide antes de a conta responder, inclusive abrindo o app em rede segura (decisão do responsável em 01/01/2027). Custo aceito: se uma rede foi removida em outro aparelho, este abre por instantes até a conta responder e então bloqueia.

Arquivos com um dono só por onda: ver `tasks.md`.

## D3. Rede segura

- **Leitura:** `NetworkReader` (interface em `domain/repositories/`), com implementação Android sobre `network_info_plus` e implementação Web que devolve sempre "sem leitura".
- **Impressão da rede:** `SHA-256(sal + "\n" + nome)` para o nome e `SHA-256(sal + "\n" + nome + "\n" + identificador)` para o ponto, em hexadecimal. O identificador é normalizado em minúsculas. O nome perde as aspas do início e do fim, se vierem, antes do hash. O pacote `crypto` já está no projeto.
- **Sal:** 32 caracteres hexadecimais aleatórios, criado na primeira ativação, guardado em `/users/{uid}/safety/street`. É da conta, para que o mesmo Wi-Fi dê o mesmo hash em todos os aparelhos.
- **Reconhecida** quer dizer: o hash do ponto atual está em `points` de alguma rede cadastrada.
- **Nome certo, ponto novo** (`newPoint`): o hash do nome bate com `nameHash` e o do ponto não está na lista. Conta como rua.
- **Faixas com nomes diferentes são redes diferentes.** Na prova, as faixas de 2,4 GHz e 5 GHz do mesmo roteador tinham nomes diferentes. Cada uma é cadastrada à parte e conta no limite de T-02.
- O hash não resiste a quem tem acesso à conta e tenta adivinhar nomes de rede. Serve para o nome do Wi-Fi de casa não ficar legível no banco.

## D4. Dados na conta

Banco nomeado do Firestore. As regras são da API (`tools/firestore/named.rules`); o contrato fica aqui, em `openspec/contracts/firestore-contract.json`.

`/users/{userId}/safety/street` (um documento):

| Campo | Tipo | Regra |
|---|---|---|
| `ownerId` | String | Igual ao titular |
| `enabled` | bool | Modo ligado |
| `salt` | String | 32 hexadecimais; não muda depois de criado |
| `pendingKind` | String? | `disable` ou `network` |
| `pendingNameHash` | String? | Só com `network`: 64 hexadecimais |
| `pendingPointHash` | String? | Só com `network`: 64 hexadecimais |
| `pendingLabel` | String? | Só com `network`: apelido, até 40 caracteres |
| `pendingNetworkId` | String? | Só com `network`: rede existente que ganha o ponto, ou ausente para rede nova |
| `pendingAt` | Timestamp? | Hora do servidor no pedido |
| `updatedAt` | Timestamp | Hora do servidor |

`/users/{userId}/trustedNetworks/{networkId}` (até 10):

| Campo | Tipo | Regra |
|---|---|---|
| `ownerId` | String | Igual ao titular |
| `label` | String | Apelido, de 1 a 40 caracteres |
| `nameHash` | String | 64 hexadecimais |
| `points` | List<String> | De 1 a 12 hashes de 64 hexadecimais |
| `createdAt` | Timestamp | Hora do servidor na criação |
| `updatedAt` | Timestamp | Hora do servidor |

O perfil `/users/{userId}` não ganha campo: a regra dele está perto do limite de 1000 expressões.

## D5. Afrouxar e apertar

| Ação | Em rede segura | Na rua |
|---|---|---|
| Ligar o modo | Biometria, imediato | Biometria, imediato |
| Remover rede ou ponto | Imediato | Imediato |
| Cancelar pedido pendente | Imediato | Imediato |
| Desligar o modo | Biometria, imediato | Biometria, 1 hora, biometria |
| Cadastrar a rede atual | Não se aplica (já é segura) | Biometria, 1 hora, biometria |
| Incluir ponto novo de rede cadastrada | Não se aplica | Biometria, 1 hora, biometria |
| Renomear apelido | Imediato | Imediato |

- **Primeira ativação:** ligar o modo e cadastrar a rede atual na mesma tela é imediato, com uma biometria. O modo não pode ser ligado no Android sem pelo menos uma rede cadastrada, nem sem biometria disponível. Na Web, ligar exige criar a passkey.
- **Pedido pendente:** gravado em `safety/street` com `pendingAt` pela hora do servidor. A contagem usa a hora do servidor lida de volta, não o relógio do aparelho. Fica pronto depois de 1 hora e vale por 24 horas. Um pedido novo substitui o anterior.
- **Confirmar:** quando pronto, a aba Segurança e a tela de bloqueio mostram "Confirmar". A confirmação pede biometria e grava a mudança. Confirmar o cadastro de rede não exige estar de novo na mesma rede.
- **Enquanto espera,** o app continua abrindo com biometria.
- **Na Web** não há rede para cadastrar. Desligar o modo pela Web sempre segue a espera de 1 hora.
- As regras do banco não conseguem saber onde o aparelho está, então a espera é cumprida no app. Ver "Limites".

## D6. Biometria e passkey

`UnlockGate` é a interface em `domain/repositories/`: `availability()` e `unlock(reason)`. Ao lado dela, `PasskeyEnrollment` tem `create()` e `remove()`, só para o portão da Web; as telas chegam a ela por `createPasskey()` e `removePasskey()` do `StreetCubit`.

**Android** (canal nativo `comprei_no_topo/street`, V-01):

- `BiometricPrompt` do `androidx.biometric`, com `BIOMETRIC_STRONG` como único autenticador permitido e botão negativo "Cancelar". Sem senha, PIN nem padrão.
- O canal tem dois métodos. `availability` devolve `ready`, `noneEnrolled` ou `noHardware`, de `canAuthenticate(BIOMETRIC_STRONG)`. `unlock` devolve `ok`, `canceled`, `lockedTemporarily`, `lockedPermanently` ou `failed`.
- `MainActivity` passa a estender `FlutterFragmentActivity`, que o `BiometricPrompt` exige. A prova confirmou o login do Google e o widget com essa base.
- `androidx.biometric:biometric` entra em `android/app/build.gradle.kts`.
- T-06: uma chave no Android Keystore criada na ativação, com `setUserAuthenticationRequired(true)` e `setInvalidatedByBiometricEnrollment(true)`. Se a chave estiver invalidada, o motivo é `biometricsChanged`. Em rede segura, o app oferece "Confirmar nova biometria", que recria a chave. Código em Kotlin, ao lado de `MainActivity.kt`, no mesmo canal `comprei_no_topo/street`; a chave entra no `BiometricPrompt` como `CryptoObject`.

**Web** (WebAuthn direto por `package:web`):

- Criar: `navigator.credentials.create` com autenticador de plataforma, `residentKey: required`, `userVerification: required`, `user.id` derivado do titular. O identificador da credencial vai para `shared_preferences` do navegador.
- Desbloquear: `navigator.credentials.get` com `userVerification: required`. Vale se o sinal de verificação do usuário veio ligado e o `userHandle` é o do titular.
- Navegador sem passkey registrada: a tela de bloqueio oferece "Criar passkey neste navegador". O navegador decide o método de verificação e pode aceitar a senha do aparelho: ver "Limites".
- Navegador sem WebAuthn: motivo `noBiometrics`, sem desbloqueio.
- Toda falha de `create` ou de `get` conta como "não desbloqueou", sem olhar o nome do erro: na prova, cancelar a janela do Windows devolveu um erro sem nome.
- `timeout` de 5 minutos ao criar: o primeiro uso do Windows Hello levou um minuto e meio na prova.

## D7. Widget do Android

- `HomeWidgetChannel` (`android/app/src/main/kotlin/com/compreinotopo/comprei_no_topo_app/widget/`) ganha `locked` no método `look`. `lib/app/home_widget_sync.dart` envia `locked: true` sempre que o modo está ligado na conta, em casa ou na rua (P-06).
- `WidgetStore` guarda `locked`. Ao receber `locked: true`, apaga o retrato guardado (`home_widget.json`).
- `WidgetFace` ganha a face bloqueada: `CntBrandMark` no peso do cabeçalho, o texto "Modo rua" em `label` e "Toque para abrir" em `caption`. Sem número, ticker, data, linha ou hora do dado. Descrição para o leitor de tela: "Comprei no Topo. Modo rua ligado. Toque para abrir."
- `WidgetWorker` com `locked` não chama a rota. Pela T-05, a rota também responde `locked: true` sem dados; o widget que receber isso grava `locked` e desenha a face bloqueada.
- Toque em qualquer ponto abre o app.
- Imagens de referência novas em `android/app/src/test/golden`: bloqueada no claro, no escuro e em alto contraste.

## D8. Telas

Textos e componentes do design system; nada de cor, medida ou duração fora de `lib/core/theme`.

**Tela de bloqueio** (`StreetLockPage`, em `lib/features/street_mode/presentation/pages/`):

- `CntBrandMark`, título em display "Modo rua", e a frase do motivo em `IBM Plex Sans`.
- Frases por motivo, em `lib/features/street_mode/presentation/street_texts.dart`:
  - `street`: "Você está fora de uma rede segura."
  - `newPoint`: "Esta rede tem o nome de uma rede segura, mas o ponto de acesso é novo."
  - `noPermission`: "Sem a permissão de localização, o app não consegue ler o Wi-Fi."
  - `locationOff`: "Com a localização desligada, o app não consegue ler o Wi-Fi."
  - `noBiometrics`: "Este aparelho não tem biometria cadastrada. Fora de uma rede segura, o app fica fechado."
  - `biometricsLocked`: "A biometria está travada pelo sistema. Tente de novo em instantes."
  - `biometricsChanged`: "A biometria deste aparelho mudou. Abra o app em uma rede segura para confirmar." Abaixo: "Lá, toque em "Confirmar nova biometria" em Minha conta, na aba Segurança."
  - `web`: "No navegador, o modo rua pede a passkey em toda abertura."
- Botão primário "Desbloquear" (ou "Usar passkey" na Web). Ações secundárias conforme D1. "Sair da conta" sempre disponível.
- Com pedido pronto: linha "Seu pedido está pronto" e botão "Confirmar".
- Nunca mostra apelido de rede, e-mail, foto ou qualquer dado da carteira.
- Sem tom descontraído e sem animação além da do botão.

**Aba Segurança** (`lib/features/auth/presentation/widgets/auth_account_button.dart` ganha `_AccountTab.security`; o conteúdo fica em `lib/features/street_mode/presentation/widgets/street_settings.dart`):

- `CntPreferenceSwitch` "Modo rua", subtítulo "Fora de uma rede segura, o app só abre com biometria. Vale em todos os seus aparelhos."
- Linha de estado: "Você está em: Casa" ou "Você está fora de uma rede segura".
- Lista "Redes seguras": apelido, número de pontos, ações Renomear e Remover.
- Botão "Cadastrar esta rede" (Android, conectado a um Wi-Fi não cadastrado) ou "Incluir este ponto em Casa" (`newPoint`).
- Abaixo da lista: "Se o seu roteador tem um nome para cada faixa, cadastre as duas."
- Cartão de pedido pendente: o que foi pedido, contagem regressiva, "Cancelar" e, quando pronto, "Confirmar".
- Antes do primeiro pedido de permissão: painel "Por que a localização" com o texto "O Android só informa o nome do Wi-Fi a apps com permissão de localização. O app lê só o Wi-Fi conectado e não guarda onde você está."
- Na Web: sem lista de redes; linha "Passkey deste navegador" com Criar ou Remover, e o texto "No navegador, a passkey pode ser confirmada com a biometria ou com o PIN deste aparelho." (V-03).
- No iOS: a aba mostra "O modo rua ainda não funciona no iPhone." e, se ligado na conta, "Ligado nos seus outros aparelhos".

Catálogo Widgetbook: tela de bloqueio em cada motivo, e a aba em cada estado (desligado, em casa, na rua, pedido em espera, pedido pronto, Web, iOS).

## D9. Camadas

```text
lib/features/street_mode/
├── domain/
│   ├── entities/       street_settings.dart, trusted_network.dart, network_reading.dart, street_state.dart
│   ├── repositories/   street_repository.dart, network_reader.dart, unlock_gate.dart, street_device.dart
│   └── services/       street_policy.dart, network_fingerprint.dart
├── data/
│   ├── models/         street_settings_model.dart, trusted_network_model.dart
│   ├── datasources/    street_remote_datasource.dart, street_local_datasource.dart,
│   │                   wifi_network_reader.dart, biometric_unlock_gate.dart, passkey_unlock_gate.dart (Web),
│   │                   street_device_channel.dart
│   └── repositories/   street_repository_impl.dart
└── presentation/
    ├── bloc/           street_cubit.dart, street_state_view.dart
    ├── pages/          street_lock_page.dart
    └── widgets/        street_gate.dart, street_settings.dart, street_pending_card.dart,
                        street_biometrics_notice.dart
```

`domain/` não importa Flutter, Firebase nem plugin. A ligação das implementações por plataforma fica em `lib/core/di/`.

## Decisões da Onda 3

Tomadas pelo responsável em 02/01/2027, em questionário, depois da Onda 2 na `main`.

| # | Decisão | Efeito |
|---|---|---|
| V-04 | A aba mostra a lista de pontos de cada rede, e cada ponto pode ter um nome dado pelo investidor | Campo novo `pointLabels` em `trustedNetworks`, regra nova na API e nova publicação das regras |
| V-05 | A Onda 3 segue sem medição | Tarefa 3.9 fica para depois do catálogo de eventos |
| V-06 | "Sessão alterada" é corrigida à parte | Tarefa 3.11, fora desta mudança |
| V-07 | Duas frentes em paralelo, 3A e 3B, e o aceite sozinho no fim | Donos por arquivo no `tasks.md` |

### Pontos com nome (V-04)

O ponto continua guardado só como hash. O nome é texto do investidor, como o apelido da rede, e vai para a conta para aparecer nos outros aparelhos.

`/users/{userId}/trustedNetworks/{networkId}` ganha um campo opcional:

| Campo | Tipo | Regra |
|---|---|---|
| `pointLabels` | Map<String, String> | Opcional. Até 12 entradas. Cada chave é um hash presente em `points`; cada valor tem de 1 a 40 caracteres |

- A regra da API confere que é mapa, o tamanho e que as chaves estão em `points`. O tamanho de cada nome é do app, como o formato de cada ponto.
- Documento sem o campo é válido: as redes já cadastradas seguem funcionando, e os pontos delas aparecem como "Ponto N".
- "Ponto N" segue a posição do hash em `points`, que é a ordem de cadastro. Remover um ponto renumera os seguintes.
- Remover um ponto apaga o nome dele na mesma gravação. Um nome cuja chave não está em `points` é ignorado na leitura.
- O nome do ponto nunca vai para log, teste versionado, medição, push nem tela de bloqueio.

Em D5, entram duas linhas: "Renomear ponto", imediato nos dois casos, e "Remover ponto", que já estava lá, passa a ter ação na aba. Nenhuma das duas afrouxa.

Em D8, a aba Segurança muda assim:

- Cada rede da lista abre "Pontos de acesso".
- Cada linha: o nome ou "Ponto N", a marca "Você está neste ponto" quando o hash do ponto conectado é o dela, e as ações Renomear e Remover.
- O último ponto de uma rede não tem Remover. A aba diz "Para tirar o último ponto, remova a rede."
- Ao confirmar um pedido de rede ou de ponto, depois da espera e da biometria, o cartão pede "Nome deste ponto", opcional, com o exemplo "Sala". Em branco, fica "Ponto N".
- Na primeira ativação, em rede segura, o mesmo campo aparece junto do apelido da rede.

O pedido pendente em `safety/street` não muda: o nome é dado na confirmação, e não no pedido.

### Parte nativa

- **Porta nova `StreetDevice`** (`domain/repositories/street_device.dart`): `setSecure(bool)` e `openSettings(StreetSettingsKind)`, com `app`, `location` e `biometrics`. A implementação Android fala com o canal `comprei_no_topo/street`; a da Web e a do iPhone não fazem nada e devolvem sucesso.
- **`FLAG_SECURE`** (T-03): ligado só em `unlocked`. Em `locked` a tela de bloqueio não tem dado a proteger, e em `home` o investidor disse que o lugar é seguro.
- **Chave do Keystore** (T-06): uma chave AES por instalação, com `setUserAuthenticationRequired(true)` e `setInvalidatedByBiometricEnrollment(true)`. O `unlock` passa a usar `CryptoObject`. `KeyPermanentlyInvalidatedException` devolve o resultado `changed`. A chave não cifra nada que o app guarde: serve só para o sistema avisar que a biometria mudou. Aparelho sem a chave, por ter ativado o modo antes da Onda 3, cria a chave no primeiro desbloqueio em rede segura; na rua, segue desbloqueando sem ela até lá.
- **`openSettings`**: `app` abre os detalhes do app nos ajustes; `location` abre os ajustes de localização; `biometrics` abre o cadastro de biometria, e a tela de segurança onde o cadastro direto não existe. Ao voltar, o `AppLifecycleListener` que já existe lê o estado de novo.

### Decidido na implementação da 3A

O desenho não cobria estes casos. Em todos valeu o lado seguro: na dúvida, fora de rede segura, o app fica fechado.

| # | Caso | O que o app faz |
|---|---|---|
| N-01 | Em rede segura não há desbloqueio, então "a chave nasce no primeiro desbloqueio em rede segura" nunca aconteceria | O aparelho sem chave a cria em silêncio ao chegar em rede segura, com a conta já lida. Passa a reconhecer a biometria cadastrada naquele momento. Na rua, até lá, desbloqueia sem ela, como previsto |
| N-02 | Retirar o bloqueio de tela pode apagar a chave, e o aparelho pareceria um que nunca a teve | Um arquivo em `noBackupFilesDir` diz qual chave foi reconhecida. Com o arquivo e sem a chave, o resultado é `changed` |
| N-03 | Aparelho sem biometria cadastrada, com o modo ligado | O arquivo registra "nenhuma". A biometria cadastrada depois conta como mudança e pede confirmação em rede segura. Sem isso, "Abrir os ajustes" seria um caminho para quem só sabe o PIN |
| N-04 | Digital cadastrada com o app desbloqueado na rua | `biometricsChanged` vem antes da validade de 1 minuto: o app fecha na volta |
| N-05 | "Confirmar nova biometria" cancelada | A chave nova só vale depois da biometria aceita. Cancelar, falhar ou fechar o app mantém `changed` |
| N-06 | Desligar o modo em casa com a biometria mudada | Recusado até a confirmação |
| N-07 | Ligar o modo | Sempre recria a chave: ligar só aperta |
| N-08 | Erro do Keystore ao usar a chave | Conta como `changed`. Nada é gravado: a leitura seguinte decide de novo |
| N-09 | Sair de `unlocked` | `FLAG_SECURE` só sai depois do quadro seguinte, com a tela de bloqueio já desenhada |

- **Canal `comprei_no_topo/street`:** além de `setSecure` e `openSettings`, ganha `biometricsChanged` (a situação da chave, lida junto com a rede), `bind` (pede a biometria e reconhece a de agora) e `adopt` (N-01 e N-03). `unlock` e `bind` devolvem também `changed`.
- **Porta `BiometricBinding`**, ao lado de `PasskeyEnrollment`: `changed()`, `bind(reason)` e `adopt()`. `UnlockGate` não muda.
- **Lugar de "Confirmar nova biometria":** aviso no alto da aba Segurança (`presentation/widgets/street_biometrics_notice.dart`), montado em `lib/app/account_tools.dart`. A tela de bloqueio diz onde encontrá-lo.
- **"Abrir os ajustes" em `noBiometrics`** aparece também sem sensor forte, e então abre a tela de segurança: é o caso do aparelho que só tem rosto de classe fraca.

### Ligação entre as frentes

`street_cubit.dart` é da 3A. A 3B entrega a lista de pontos com as ações por callback. Depois da 3A na `main`, a 3B traz a `main` e acrescenta ao cubit um único método, `renamePoint(String networkId, String pointHash, String label)`, no mesmo padrão de `removePoint`.

## Limites

Escritos para não prometer mais do que o desenho entrega.

- **Barreira no aparelho.** Um token válido continua lendo a API e o Firestore em qualquer rede. Quem extrai o token, altera o app ou usa um aparelho com root passa.
- **A espera de 1 hora é cumprida pelo app.** Com o token em mãos, dá para gravar direto no banco.
- **Rede clonada.** Quem conhece o nome e o identificador do ponto de acesso de casa monta um ponto igual.
- **Miniatura feita em casa.** A captura só é recusada na rua. A miniatura do seletor de apps guardada em rede segura continua lá até o app ser aberto de novo.
- **Aparelho ainda sem a chave.** Quem ativou o modo antes da Onda 3 e não passou por uma rede segura depois de atualizar ainda desbloqueia com qualquer biometria forte.
- **Dados em disco.** O cache offline do Firestore e as preferências não são cifrados pelo app.
- **Passkey na Web.** O navegador escolhe como verificar o usuário e aceita o PIN ou a senha do aparelho: na prova, o Windows usou só o PIN do Windows Hello e o Android oferecia o PIN ao lado da digital. A página não tem como exigir biometria. Quem sabe o PIN do aparelho abre o app no navegador e cria uma passkey em navegador novo. A regra "só biometria forte" (V-01) vale no app Android, não na Web.
- **iOS.** Fora desta mudança: o iPhone abre como hoje mesmo com o modo ligado.
- **Aparelho sem abrir o app.** O widget de um aparelho que não abriu o app depois da ativação só bloqueia na próxima atualização em segundo plano, quando a rota responder `locked`.

## Perguntas abertas

| # | Pergunta | Onde se responde |
|---|---|---|
| Q-01 | Respondida: sim, em 1 a 5 ms. Ver `prova.md` | Tarefa 0.1 |
| Q-02 | Respondida: sim. O pedido passa ao canal próprio (V-01); falta testar o aparelho sem biometria cadastrada | Tarefa 0.2 |
| Q-03 | Respondida em parte: widget e login do Google, sim. O toque em notificação não foi testado | Tarefas 0.3 e 1.8 |
| Q-04 | Respondida: sim, nos dois. A verificação aceita o PIN do aparelho (ver "Limites") | Tarefa 0.4 |
