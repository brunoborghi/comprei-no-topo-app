# Prova em aparelho: Modo rua (Onda 0)

Estado: **montada, ainda não executada em aparelho.** As respostas de Q-01 a Q-04 ficam em branco até o responsável rodar o roteiro abaixo.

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

Ajuste pedido na tarefa 1.1: ou fixar `permission_handler` na 12, ou subir o `compileSdk` do app para 37 numa entrega própria, antes da Onda 1.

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
| Q-01 | Pendente | |
| Q-02 | Pendente | |
| Q-03 | Pendente | |
| Q-04 | Pendente | |
