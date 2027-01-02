# Configurar o login na Web

Para quem regenera a configuração do Firebase ou troca o domínio do app. Ao fim, o login do Google conclui na Web com o domínio próprio.

A janela do Google mostra o `authDomain` da configuração `web` de [firebase_options.dart](../../lib/firebase_options.dart). Hoje ele é `auth.compreinotopo.borghi.dev.br`, domínio personalizado do Firebase Hosting do projeto `manifest-camera-vlhpf`. Android e iOS não têm esse campo.

## Pré-requisito

Acesso ao console do Firebase e ao do Google Cloud do projeto.

## Depois de gerar a configuração

O `flutterfire configure` regrava o arquivo com `manifest-camera-vlhpf.firebaseapp.com`.

1. Troque o `authDomain` da opção `web` de volta para o domínio próprio.
2. Rode o teste que guarda a troca:

   ```bash
   flutter test test/core/config/firebase_auth_domain_test.dart
   ```

## O que o login exige nos consoles

1. **Firebase Hosting:** o domínio conectado, com `https://auth.compreinotopo.borghi.dev.br/__/auth/handler` respondendo.
2. **Firebase, Authentication → Settings → Authorized domains:** o domínio do login e o do app publicado.
3. **Google Cloud, cliente OAuth da Web, URIs de redirecionamento:** `https://auth.compreinotopo.borghi.dev.br/__/auth/handler`.
4. **No mesmo cliente, origens JavaScript:** `https://auth.compreinotopo.borghi.dev.br`.

Para trocar de domínio, conclua os quatro com o novo antes de publicar o app. Depois, mude o `authDomain` e o valor esperado no teste.

## Como conferir

1. O endereço do item 1 responde `200`:

   ```bash
   curl -s -o /dev/null -w "%{http_code}\n" https://auth.compreinotopo.borghi.dev.br/__/auth/handler
   ```

2. No app publicado, a janela do Google mostra o domínio próprio e o login conclui. Em `localhost` ele não conclui: a API de produção recusa a origem.

Se o Google aceita a conta e o app mostra acesso restrito, o login está certo: a conta é que não está na lista de acesso da API.

Em 02/01/2027 foram conferidos o arquivo, o teste e o endereço do item 1. Os itens 2 a 4 dependem dos consoles e não foram abertos.

Conferido em 2027-01-02.
