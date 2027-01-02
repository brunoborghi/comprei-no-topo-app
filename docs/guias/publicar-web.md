# Publicar a Web

Para quem publica ou configura o Flutter Web no Render. Ao fim, você sabe o que o deploy faz, o que precisa existir fora do repositório e como conferir a versão no ar.

No dia a dia não há passo manual: todo merge na `main` publica.

## O que o deploy faz

O workflow [deploy-web-render.yml](../../.github/workflows/deploy-web-render.yml) roda a cada `push` na `main` e no disparo manual:

1. Confere se a CI do PR já aprovou exatamente este código. Se não, roda a CI inteira.
2. Compila com `API_BASE_URL`, da variável do repositório, e `ANALYTICS=on`.
3. Troca o conteúdo do ramo `deploy/web` pelo de `build/web`. O ramo é órfão: cada publicação substitui a anterior, sem histórico.

O Render serve o ramo `deploy/web`. Se a verificação falha, nada é publicado e uma issue `main-quebrada` é aberta. Ver [esteira](esteira.md#quando-a-main-quebra).

## Configurar pela primeira vez

Pré-requisitos: acesso às configurações dos dois repositórios no GitHub, ao Render e ao Firebase.

1. Em **Settings → Secrets and variables → Actions** de `brunoborghi/comprei-no-topo-app`, crie a variável `API_BASE_URL`, com a URL HTTPS da API no Cloud Run. Sem ela, o deploy falha.
2. Dispare o workflow uma vez, para criar o ramo `deploy/web`:

   ```bash
   gh workflow run deploy-web-render.yml --ref main
   ```

3. No Render, crie um **Static Site** ligado a `brunoborghi/comprei-no-topo-app`:

   | Campo | Valor |
   |---|---|
   | Branch | `deploy/web` |
   | Build Command | vazio |
   | Publish Directory | `.` |

4. Em **Redirects/Rewrites**, crie a regra: Source `/*`, Destination `/index.html`, Action `Rewrite`.
5. Ponha a URL final do site na variável `CORS_ALLOWED_ORIGINS` de `brunoborghi/comprei-no-topo-api` e publique a API de novo. O valor só entra no deploy dela.
6. No console do Firebase, projeto `manifest-camera-vlhpf`, acrescente o domínio do site em **Authentication → Settings → Authorized domains**.
7. Faça o que falta para o login: [Configurar o login na Web](login-na-web.md).

## Publicar de novo sem mudança

```bash
gh workflow run deploy-web-render.yml --ref main
```

## Voltar a uma versão anterior

Reverta o commit num PR. O merge publica a versão sem ele. O ramo `deploy/web` não guarda as anteriores.

## Como conferir

1. A execução terminou verde:

   ```bash
   gh run list --workflow deploy-web-render.yml --limit 3
   ```

2. O último commit de `deploy/web` traz, na mensagem, o commit da `main` que foi publicado:

   ```bash
   git fetch origin deploy/web
   git log -1 --format=%s FETCH_HEAD
   ```

3. O site abre, o login conclui e a carteira carrega. Se a entrada abre e o login falha, confira os passos 5 e 6.

A configuração do Render e a do Firebase não estão no repositório. Foram transcritas do README anterior e não conferidas nos consoles.

Conferido em 2027-01-02.
