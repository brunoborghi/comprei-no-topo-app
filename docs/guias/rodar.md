# Rodar o app

Para quem quer abrir o app na própria máquina. Ao fim, você sabe qual das formas usar e o que cada uma exige.

## Pré-requisito

O ambiente do [Primeiro dia](../comecar/primeiro-dia.md), com `flutter pub get` já executado.

## Escolha a forma

| Você quer | Use | Conta | API |
|---|---|---|---|
| Ver ou ajustar um componente ou uma tela, com dados fictícios | [Catálogo](widgetbook.md) | não | não |
| Percorrer o app inteiro com dados inventados | [Simulação](#simulação) | não | fictícia, local |
| Conferir a entrada antes do login | [App na Web](#app-na-web) | não | não |
| Usar a carteira de verdade num build seu | [App com outra API](#app-com-outra-api) ou [Android](#android) | sim | sim |

## Simulação

**Não abre em 02/01/2027.** O build compila, mas o app para na tela "Modo rua", com "Não foi possível ler o modo rua da sua conta": a simulação ainda não traz o modo rua fictício. Até o conserto em `tool/ux_sim/`, use o [catálogo](widgetbook.md) para ver as telas. Os passos abaixo são os que valem depois dele.

1. Gere o build. `API_BASE_URL` precisa apontar para `localhost`: a simulação recusa outro endereço.

   ```bash
   flutter build web --release -t tool/ux_sim/main.dart -o build/ux-sim --dart-define=API_BASE_URL=http://localhost:7391
   ```

2. Sirva a pasta:

   ```bash
   node tool/ux_sim/server.cjs 7391 build/ux-sim
   ```

3. Abra `http://localhost:7391/#/visao-geral`.

Tema, tamanho do texto e situações de dados (parcial, vazio, erro, lento) estão em [tool/ux_sim/README.md](../../tool/ux_sim/README.md). Os números são inventados e não servem para conferir cálculo.

## App na Web

```bash
flutter run -d chrome
```

Abre a tela de entrada. O login não conclui: a API de produção só aceita as origens publicadas e recusa `localhost`.

## App com outra API

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
```

Troque o endereço pelo da sua API. Ela precisa aceitar a origem do app e ter a sua conta na lista de acesso. Como rodá-la está no repositório [comprei-no-topo-api](https://github.com/brunoborghi/comprei-no-topo-api). Sem a opção, vale a API de produção.

## Android

1. Ligue um aparelho com depuração USB ou abra um emulador, e confira com `flutter devices`.
2. Rode:

   ```bash
   flutter run -d <aparelho>
   ```

O login do Google no Android só funciona se a SHA-1 da chave que assinou o app estiver no Firebase. Sem `android/key.properties`, o app usa a chave de depuração da sua máquina. Ver [Publicar o APK do Android](publicar-android.md).

O iOS tem projeto em `ios/`, mas nenhum workflow o compila.

## Como conferir

- App na Web: a tela de entrada aparece. No console do navegador, o erro de CORS em `/api/health` é esperado com a API de produção.
- Simulação, depois do conserto: a Visão geral abre com uma carteira, sem pedir login.

As demais opções de build estão em [Variáveis](../referencia/variaveis.md). Não use `ANALYTICS=on` no dia a dia: os eventos vão para a propriedade de produção. Ver [Medição](medicao.md#ligar-num-build-local).

Conferido em 2027-01-02.
