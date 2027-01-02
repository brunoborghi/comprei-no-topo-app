# Testar

Para quem mudou código e quer saber se algo quebrou. Ao fim, você sabe que teste rodar, onde escrever o novo e o que só a CI confere.

## Pré-requisito

`flutter pub get` executado. Para os verificadores Node, o `js-yaml` do [Primeiro dia](../comecar/primeiro-dia.md#4-rode-os-verificadores).

## Rodar

1. O teste da parte que você mudou:

   ```bash
   flutter test test/features/<área>
   ```

2. A suíte de unidade e de widget:

   ```bash
   flutter test --exclude-tags "integration || golden"
   ```

3. O contrato com a API, com respostas sintéticas versionadas:

   ```bash
   flutter test --tags integration test/features/e01_contract_test.dart test/features/stage23_acceptance_test.dart
   ```

4. O que só existe no navegador:

   ```bash
   flutter test --platform chrome --no-pub test/tradingview_web_lifecycle_test.dart test/file_drop_web_test.dart test/web_slow_reply_test.dart test/street_passkey_web_test.dart
   ```

   No Windows, rode um arquivo por vez pelo roteiro, que contorna um erro de caminho do Flutter 3.50.3:

   ```powershell
   ./test/support/run_tradingview_chrome.ps1 -Test test/file_drop_web_test.dart
   ```

5. O widget da tela inicial do Android, se você mexeu nele. O `flutter test` não o alcança:

   ```bash
   flutter build apk --config-only --no-pub
   cd android
   ./gradlew :app:testDebugUnitTest
   ```

   O primeiro comando gera o `gradlew`, que não é versionado.

As imagens de referência têm etiqueta própria, `golden`, e só valem no Linux. Ver [Atualizar as imagens de referência](imagens-de-referencia.md).

## Escrever

| O que mudou | Onde fica o teste | O que provar |
|---|---|---|
| Cálculo ou regra | `test/features/<área>/domain/` | Casos fixos, com ausência, moeda e período |
| Resposta da API ou documento do Firestore | `test/features/<área>/data/` | Leitura do contrato, campo opcional ausente e erro |
| Bloc ou Cubit | `test/features/<área>/presentation/` | Início, sucesso, falha e troca de conta |
| Tela | `test/features/<área>/` | As seis larguras, com `testCume`, de [cume_widths.dart](../../test/support/cume_widths.dart) |
| Composição do app | `test/app/` | A ligação entre as áreas |
| Medição | `test/features/<área>/presentation/analytics/` | O evento que sai, com `RecordingAnalytics` |

- Números e nomes são sintéticos: o repositório é público.
- A CI roda vários arquivos no mesmo processo. Limpe com `tearDown` ou `addTearDown` o estado global que o teste alterar.
- Teste pulado não passa: a CI exige que todo teste registrado rode.
- Cor, tamanho e espaço se comparam com o token, não com o número.

A pirâmide e os critérios completos estão na [regra 05](../../.agents/rules/05-testing-and-quality.md).

## Reproduzir um grupo da CI

Se um teste passa sozinho e falha na CI, pode depender do que rodou antes dele. Gere o mesmo grupo:

```bash
node tool/ci/test-shards.cjs bundle 0 4 4
```

Passe ao `flutter test` os arquivos que o comando listar. O primeiro número é o grupo, de 0 a 3. Como os grupos são divididos está em [esteira](esteira.md#grupos-de-teste).

## Como conferir

O comando termina com `All tests passed!`. Na CI, o check `CI (Flutter Analyze & Test)` só fica verde se cada arquivo de teste constar num relatório.

Conferido em 2027-01-02.
