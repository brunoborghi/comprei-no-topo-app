# Publicar a Web

Para quem configura ou confere a publicação do Flutter Web no Render. Ao fim, você sabe o que o deploy faz e o que precisa existir fora do repositório.

## Flutter Web → Render Static Site (`.github/workflows/deploy-web-render.yml`)
- **Gatilhos**: `push` na branch `main` ou disparo manual (`workflow_dispatch`).
- **Pipeline**: confere se a CI do PR já aprovou exatamente este código; se não, roda a CI inteira → `flutter build web --release --dart-define=API_BASE_URL=...` → publica `build/web` na branch órfã `deploy/web`. Se a verificação falha, nada é publicado e uma issue `main-quebrada` é aberta.
- **Configuração no Render (uma única vez após o primeiro run criar `deploy/web`)**:
  1. Crie um **Static Site** conectado ao repositório `brunoborghi/comprei-no-topo-app`.
  2. **Branch**: `deploy/web`
  3. **Build Command**: *(deixar vazio)*
  4. **Publish Directory**: `.`
  5. Em **Redirects/Rewrites**, adicione a regra SPA:
     - **Source**: `/*`
     - **Destination**: `/index.html`
     - **Action**: `Rewrite`
- **Pós-configuração obrigatória (CORS & Login Google)**:
  - Adicione a URL final do Render (ex.: `https://comprei-no-topo.onrender.com`) na Variable `CORS_ALLOWED_ORIGINS` do repositório `comprei-no-topo-api`.
  - Adicione o domínio do Render em **Firebase Console (`manifest-camera-vlhpf`) → Authentication → Settings → Authorized domains**.

## Variável no GitHub

Em **Settings → Secrets and variables → Actions** de `brunoborghi/comprei-no-topo-app`:

| Tipo | Nome | Descrição |
| :--- | :--- | :--- |
| **Variable** | `API_BASE_URL` | URL HTTPS da API `.NET 10` no Cloud Run (ex.: `https://comprei-no-topo-api-dotnet10-xxxx.run.app`) |

O login na Web tem passos próprios: [Configurar o login na Web](login-na-web.md). Como a CI e o deploy decidem o que roda: [esteira](esteira.md).

Conferido em 2027-01-02.
