# Publicar o APK do Android

Para quem gera uma versão do app para Android. Ao fim, você tem um APK assinado e sabe onde baixá-lo.

O workflow é o [build-android-apk.yml](../../.github/workflows/build-android-apk.yml). Como o da Web, ele só compila depois de uma CI aprovada para o mesmo código, e com a medição ligada.

## Pré-requisito

A variável e os segredos da assinatura cadastrados no repositório. Os nomes estão em [Variáveis](../referencia/variaveis.md#no-github); o passo a passo, em [Configurar a assinatura](#configurar-a-assinatura-uma-única-vez).

## Gerar uma versão

1. Aumente `version` em [pubspec.yaml](../../pubspec.yaml), por PR. É ela que o Android mostra e compara. A tag não a altera.
2. Crie e envie a tag a partir da `main`:

   ```bash
   git fetch origin
   git tag v1.0.1 origin/main
   git push origin v1.0.1
   ```

3. Baixe o APK da **GitHub Release** da tag, `comprei-no-topo-v1.0.1.apk`.

## Gerar um APK para teste

```bash
gh workflow run build-android-apk.yml --ref main -f publish_release=false
```

O arquivo sai como artefato da execução, com o nome `comprei-no-topo-dev-<commit>.apk`, e fica disponível por 30 dias. Com `publish_release=true`, ele também vai para a pré-versão `latest`.

## Configurar a assinatura (uma única vez)

1. Gere a chave. Guarde o arquivo e as senhas fora do repositório: sem eles não há como atualizar um app já instalado.

   ```bash
   keytool -genkey -v -keystore release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias comprei-no-topo
   ```

2. Veja as impressões SHA-1 e SHA-256 e cadastre as duas no app Android do console do Firebase. Sem a SHA-1, o login do Google falha no aparelho.

   ```bash
   keytool -list -v -keystore release.jks -alias comprei-no-topo
   ```

3. Copie a chave em Base64, no PowerShell:

   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\release.jks")) | Set-Clipboard
   ```

4. Cadastre em **Settings → Secrets and variables → Actions** de `brunoborghi/comprei-no-topo-app`:

   | Tipo | Nome | Conteúdo |
   |---|---|---|
   | Variable | `API_BASE_URL` | URL HTTPS da API |
   | Secret | `ANDROID_KEYSTORE_BASE64` | O texto do passo 3 |
   | Secret | `ANDROID_KEYSTORE_PASSWORD` | Senha da keystore |
   | Secret | `ANDROID_KEY_ALIAS` | Nome da chave, `comprei-no-topo` no comando acima |
   | Secret | `ANDROID_KEY_PASSWORD` | Senha da chave |

Para assinar na sua máquina, crie `android/key.properties` com `storeFile`, `storePassword`, `keyAlias` e `keyPassword`. O caminho de `storeFile` parte da pasta `android/`.

Nunca versione `*.jks`, `*.keystore` nem `android/key.properties`. O `.gitignore` já os recusa.

**Sem a chave, o build não falha:** ele usa a de depuração. Na CI, aparece o aviso `ANDROID_KEYSTORE_BASE64 não configurada`. Esse APK não atualiza um instalado com a chave de verdade, e o login não funciona nele.

## Como conferir

1. A execução terminou verde e sem o aviso da keystore.
2. O certificado do APK é o da sua chave. O `apksigner` vem nas ferramentas do Android SDK:

   ```bash
   apksigner verify --print-certs comprei-no-topo-v1.0.1.apk
   ```

3. O APK instala por cima da versão anterior e o login conclui.

Conferido em 2027-01-02.
