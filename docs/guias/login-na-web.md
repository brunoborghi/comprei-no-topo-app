# Configurar o login na Web

Para quem regenera a configuração do Firebase ou troca o domínio do app. Ao fim, você sabe o que o login do Google exige dentro e fora do código.

## Domínio do login
A janela do Google mostra o `authDomain` da configuração `web` em `lib/firebase_options.dart`: `auth.compreinotopo.borghi.dev.br`, domínio personalizado do Firebase Hosting de `manifest-camera-vlhpf`.

O `flutterfire configure` regrava esse arquivo com `manifest-camera-vlhpf.firebaseapp.com`. Depois de gerar, refaça a troca. O teste `test/core/config/firebase_auth_domain_test.dart` falha enquanto ela não for feita.

O login depende de quatro itens fora do código:
- domínio conectado no Firebase Hosting, com `https://auth.compreinotopo.borghi.dev.br/__/auth/handler` respondendo;
- domínio na lista **Authorized domains** do Firebase Auth;
- `https://auth.compreinotopo.borghi.dev.br/__/auth/handler` nos URIs de redirecionamento do cliente OAuth da Web;
- `https://auth.compreinotopo.borghi.dev.br` nas origens JavaScript do mesmo cliente.

Conferido em 2027-01-02.
