# Prova em aparelho: Modo rua (Onda 0)

Estado: **0.1 a 0.3 executadas pelo responsável em 01/01/2027, num aparelho Android, com o APK de assinatura de produção.** A passkey (0.4) foi executada no mesmo dia, no Chrome 159 do Windows e do Android, no domínio de produção. Ficam pendentes o toque em notificação (parte de 0.3) e o aparelho sem biometria cadastrada (parte de 0.2), que passaram à tarefa 1.8.

Nenhum nome de rede, identificador de ponto de acesso, ticker ou valor entra neste arquivo. O registro que a tela de prova copia já sai sem eles: no lugar do nome e do identificador vai uma marca de seis caracteres, que só serve para comparar duas leituras da mesma sessão.

## O que foi montado

No branch `prova/modo-rua`, que não vai para a `main`:

- `lib/prova/street_probe.dart`: tela de prova que abre antes do app. Lê a rede, pede a permissão, pede a biometria e tem um botão que sobe o app normal.
- `lib/main.dart`: abre a tela de prova primeiro.
- `MainActivity` passa a ser `FlutterFragmentActivity`.
- Manifesto com `ACCESS_WIFI_STATE`, `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION` e `USE_BIOMETRIC`.
- `web/prova-passkey.html`: página estática que cria e pede uma passkey com verificação obrigatória.

## Achado antes do aparelho

`permission_handler` 13.1.1 (a estável corrente) não compila no app: o `permission_handler_android` 14.2.1 exige compilar contra o Android 37 e o app compila contra o 36. A prova usa `permission_handler` 12.0.0, que compila.

Decidido (V-02 do design): `permission_handler` fica na versão 12.

## Roteiro

Copiar o registro da tela ao fim de cada bloco.

### 0.1 Rede (Q-01)

1. Abrir o app de prova com ele fechado, no Wi-Fi de casa. A primeira linha do registro é a leitura da entrada a frio.
2. Tocar em "Pedir permissão" e escolher "durante o uso". Tocar em "Ler a rede".
3. Nos ajustes do app, negar a localização. Voltar e tocar em "Ler a rede".
4. Conceder de novo, desligar a localização do aparelho e tocar em "Ler a rede".
5. Ligar a localização, desligar o Wi-Fi (dados móveis) e tocar em "Ler a rede".
6. Voltar ao Wi-Fi, trocar de faixa do roteador (2,4 GHz e 5 GHz) e tocar em "Ler a rede" em cada uma. Comparar as marcas do nome e do ponto.

### 0.2 Biometria (Q-02)

1. Tocar em "Estado".
2. Tocar em "Pedir só biometria" e olhar se a tela do sistema oferece senha, PIN ou padrão. Confirmar com a digital ou o rosto.
3. Repetir e errar cinco vezes.
4. Se puder, remover a biometria do aparelho, tocar em "Estado" e em "Pedir só biometria", e cadastrar de novo depois.
5. Tocar em "Pedir com senha (comparação)" para ver a diferença.

### 0.3 App normal (Q-03)

1. Tocar em "Abrir o Comprei no Topo".
2. Sair da conta e entrar de novo com o Google.
3. Conferir se o widget da tela inicial atualiza e se o toque nele abre a Visão geral.
4. Disparar um aviso e tocar na notificação.

### 0.4 Passkey (Q-04)

Abrir `prova-passkey.html` no Chrome do computador e no Chrome do Android. Tocar em "1. Criar a passkey" e em "2. Pedir a passkey". Anotar se a verificação volta ligada e se o navegador aceita a senha do aparelho no lugar da biometria.

## Respostas

| Pergunta | Resposta | Ajuste no `design.md` |
|---|---|---|
| Q-01 | Sim. Com a permissão "durante o uso" e a localização ligada, nome e identificador chegam em 2 a 5 ms. A leitura na entrada a frio saiu 54 ms depois do início do processo. | Ver "O que o registro mostra" |
| Q-02 | Sim. A tela do sistema não ofereceu senha, PIN nem padrão. Confirmação em 1,3 s. | Ver "Biometria" |
| Q-03 | Parcial. Com `FlutterFragmentActivity`, o login do Google e o widget funcionaram. O toque em notificação não foi testado. | Nenhum até aqui |
| Q-04 | Sim, com ressalva. Criar e pedir funcionam nos dois navegadores e a verificação volta ligada. Mas a verificação aceita o PIN: no Windows foi o PIN do Windows Hello, e no Android a tela oferecia o PIN ao lado da digital. | Ver "Passkey" |

## O que o registro mostra

### Rede

| Situação | Nome | Identificador | Leitura |
|---|---|---|---|
| Permissão negada (entrada a frio) | nulo | `02:00:00:00:00:00` | 1 ms |
| Permissão concedida, localização ligada, Wi-Fi | presente | presente | 2 a 5 ms |
| Permissão concedida, localização desligada | nulo | `02:00:00:00:00:00` | 3 ms |
| Dados móveis, Wi-Fi desligado | nulo | nulo | 2 a 3 ms |

- A mesma rede lida duas vezes, com sete minutos e uma troca de rede no meio, deu as mesmas marcas de nome e de identificador.
- As duas faixas do roteador do responsável têm nomes diferentes e identificadores diferentes. Para o app são duas redes.

Ajustes pedidos:

1. **Duas faixas, duas redes.** O caso de D3 "nome certo com ponto novo" (`newPoint`) não apareceu nesta prova, porque as faixas não dividem o nome. Quem tem as faixas com nomes separados marca as duas, e isso gasta 2 das 10 redes de T-02. O texto da aba Segurança deve dizer isso.
2. **Distinguir os motivos pela leitura.** `02:00:00:00:00:00` com nome nulo é permissão negada ou localização desligada; o estado da permissão e do serviço de localização separa os dois. Nome e identificador nulos, com tudo concedido, é "sem Wi-Fi". D1 já tem `noPermission` e `locationOff`; o caso sem Wi-Fi cai em `street`.
3. **Tempo.** A leitura não atrasa a entrada: cabe antes de o portão sair de `unknown`, sem tela de espera própria.
4. **Aspas no nome.** Não confirmado nesta prova: no Android o nome costuma vir entre aspas. `NetworkFingerprint` deve tirar as aspas antes do hash, com teste (tarefa 1.4).

### Biometria

- O aparelho aceita pedido de biometria de classe fraca e de classe forte (`weak`, `strong`). Isso não diz quantas biometrias estão cadastradas: uma digital de classe forte atende aos dois.
- `biometricOnly: true` confirmou em 1,3 s e não ofereceu senha, PIN nem padrão.
- Depois de cinco erros o sistema bloqueou a biometria. O que o app recebeu foi `userCanceled`, do cancelamento feito pelo responsável. O pacote tem códigos de bloqueio temporário e permanente, que não chegaram neste teste.
- Com senha permitida (comparação), a confirmação levou 7,4 s.

Ajustes pedidos:

1. **Classe da biometria.** Conferido no código do `local_auth_android` 2.4.0: o pedido sai sempre com classe fraca ou forte, sem como restringir. Decidido (V-01 do design): só classe forte, por canal nativo próprio, e o `local_auth` sai do plano.
2. **Bloqueio por erros.** Cancelar não muda o motivo; `biometricsLocked` só aparece se o sistema devolver o bloqueio (regra nova em D1).
3. **Sem biometria cadastrada** (`noBiometrics`): não testado.

### Passkey

A página foi servida no domínio de produção por um commit só com ela no branch `deploy/web`, retirado depois do teste.

| Navegador | Criar | Pedir | Verificação | O que o sistema usou |
|---|---|---|---|---|
| Chrome 159, Windows | 91 s | 7,7 s | ligada | PIN do Windows Hello, sem biometria |
| Chrome 159, Android | 5,5 s | 1,2 s | ligada | Digital, com a opção de PIN na tela |

- O autenticador do aparelho com verificação estava disponível nos dois.
- Cancelar a janela do Windows devolveu um erro sem nome e sem mensagem, em vez de `NotAllowedError`.

Ajustes pedidos:

1. **A passkey não é biometria.** O sinal de verificação volta ligado também com o PIN do aparelho, e a página não tem como exigir biometria. Na Web, quem sabe o PIN do aparelho abre o app. O limite já estava previsto no `design.md`; a prova o confirmou nos dois navegadores. A tela não pode chamar a passkey de biometria. Decidido (V-03 do design): a passkey fica, e a aba Segurança avisa que o PIN também confirma.
2. **Qualquer recusa é cancelamento.** `PasskeyUnlockGate` trata toda falha de `create` e de `get` como "não desbloqueou", sem depender do nome do erro.
3. **Tempo do primeiro uso.** Criar a passkey no Windows levou um minuto e meio, com o primeiro uso do Windows Hello. A tela de criação não deve ter limite de tempo curto: usar 5 minutos.
