# Contêineres

Para quem precisa saber o que roda, onde roda e quem publica. Ao fim, você sabe que parte atende cada pedido e qual workflow a coloca no ar.

"Contêiner", no [modelo C4](https://c4model.com/), é uma parte que roda ou guarda dados por conta própria. Não é imagem Docker.

## Diagrama

```mermaid
flowchart TB
  pessoa(["Pessoa"])
  render["<b>Render</b><br/>site estático"]

  subgraph cliente["App, este repositório"]
    subgraph telas["Flutter, um código"]
      web["<b>Web</b><br/>no navegador"]
      android["<b>Android</b><br/>APK"]
      ios["<b>iOS</b><br/>sem publicação"]
    end
    widget["<b>Widget Android</b><br/>Kotlin"]
  end

  subgraph servidor["API, outro repositório"]
    rotinas["<b>Rotinas</b><br/>GitHub Actions"]
    api["<b>API .NET 10</b><br/>Cloud Run"]
    livro[("<b>Banco da API</b><br/>livro, metas,<br/>textos da IA, mercado")]
  end

  subgraph fb["Firebase, projeto do app"]
    auth["<b>Auth</b>"]
    nomeado[("<b>Firestore nomeado</b><br/>perfil, alertas,<br/>avisos, modo rua")]
    fcm["<b>Cloud Messaging</b>"]
  end

  pessoa --> telas
  pessoa --> widget
  render -->|"arquivos"| web
  android -->|"aparência, máscara"| widget
  telas -->|"HTTPS com token"| api
  widget -->|"retrato da carteira"| api
  telas -->|"login"| auth
  telas -->|"SDK, regras por titular"| nomeado
  widget -->|"sessão"| auth
  rotinas -->|"HTTPS com OIDC"| api
  api --> livro
  api -->|"alertas, avisos,<br/>lista de acesso"| nomeado
  api -->|"envia aviso"| fcm
```

O Cloud Messaging entrega o aviso à Web e ao Android; o iOS não recebe.

Fontes de mercado, Gemini e Google Analytics estão no [diagrama de contexto](visao-geral.md#contexto).

## As partes do app

| Parte | O que tem de próprio | Publicação |
|---|---|---|
| Flutter Web | Login por janela do Google; trava entre abas com Web Locks | [deploy-web-render.yml](../../.github/workflows/deploy-web-render.yml): confere a verificação do PR ou roda a CI, gera o build e envia ao ramo `deploy/web`, que o Render serve. Ver [Publicar a Web](../guias/publicar-web.md) |
| Flutter Android | Widget, biometria e leitura do Wi-Fi por canais próprios | [build-android-apk.yml](../../.github/workflows/build-android-apk.yml), por tag `v*` ou à mão. Ver [Publicar o Android](../guias/publicar-android.md) |
| Flutter iOS | Mesmo código. Sem push: o serviço responde que a plataforma não é atendida | **Nenhum workflow gera ou distribui a versão de iOS** |
| Widget Android | Lê a API com o app fechado, com a sessão nativa do Firebase | Vai dentro do APK. Código em [widget/](../../android/app/src/main/kotlin/com/compreinotopo/comprei_no_topo_app/widget/) e ponte em [home_widget_sync.dart](../../lib/app/home_widget_sync.dart) |

## Os dois bancos

Há dois Firestore, em projetos diferentes, e a diferença importa:

- **Banco da API.** Guarda o livro financeiro, as metas, os textos da IA e os dados de mercado. O app não tem acesso: tudo passa por rota.
- **Banco nomeado.** Guarda o que a pessoa ajusta no app. O app lê e grava pelo SDK, e as regras do banco limitam cada conta aos próprios documentos. As regras ficam no repositório da API.

Os campos de cada um estão no [contrato do Firestore](../../openspec/contracts/firestore-contract.json). O motivo está no [ADR 0003](../decisoes/0003-firestore-nomeado-e-sessao-por-titular.md).

## Rotinas

Ficam no repositório da API e chamam rotas próprias dela com identidade OIDC, fora da sessão de qualquer pessoa.

| Rotina | Situação em 02/01/2027 |
|---|---|
| Dados oficiais de mercado, fluxo de investidores e fundamentos da carteira | Agendadas |
| Avaliação de alertas | Agenda desligada; só à mão. Sem ela, nenhum alerta é avaliado sozinho |

Conferido em 2027-01-02.
