# E05 · Validação da carteira no Flutter

A API autenticada fornece o livro e recebe os comandos. Preferências, alertas e notas mantêm seus fluxos complementares. O [desenho da mudança](../../openspec/changes/archive/2026-12-29-e05-autoridade/design.md) registra as condições para aceitar cada resposta.

## Como reproduzir

Execute na raiz do app, com o Flutter do projeto e Chrome para a prova Web. O executor Dart usa diretamente a API de travas do navegador. O pacote `test` já constava no arquivo de versões e passou a ser uma dependência explícita de desenvolvimento.

```powershell
node tool/architecture/check.cjs
flutter analyze --no-pub
flutter test --no-pub --exclude-tags integration --file-reporter json:build/unit05.json
flutter test --no-pub --tags integration --file-reporter json:build/integration05.json test/features/e01_contract_test.dart test/features/stage23_acceptance_test.dart
node tool/contracts/check-reports.cjs build/unit05.json build/integration05.json
dart test -p chrome -r expanded test/features/portfolio/data/portfolio_lock_test.dart
flutter build web --release --no-pub --output build/web-e05
```

## Evidências e limites

| Cenário | Prova local |
|---|---|
| Produto criado no painel ou no próprio lançamento | `portfolio_authority_test.dart` usa o BLoC, o repositório e Dio com respostas sintéticas. O cadastro envia revisão 7, a compra envia 8 e o livro final chega na 9. |
| Outro dispositivo e perda de resposta | Uma segunda instância lê o produto pela API. Uma resposta perdida deixa o recibo pendente. O cliente rejeita outro ID e uma revisão sem o produto, sem repetir o envio. |
| Separação de contas e comandos | `transaction_integrity_test.dart` cobre resposta tardia, desfazer, reconciliação e mudança de prévia durante a avaliação. `portfolio_command_coordinator_test.dart` verifica ordem e liberação após erro. |
| Abas | `portfolio_lock_test.dart` executa duas filas independentes no Chrome. Uma segunda intenção do mesmo titular só começa depois da primeira. Outra conta pode avançar no intervalo. |
| Importação | `universal_batch_import_test.dart` conserva a fila durante os lotes de 400, 400 e 50 linhas, inclusive em falha, interrupção e retomada. |
| Ajustes e metas | O backup JSON preserva ajustes e revisão das metas. `target_precision_test.dart` confere `If-Match` e a resposta condicional. |

A prova no Chrome cobre a trava com duas filas na mesma origem. O executor Flutter para Chrome não iniciou o iframe dos testes no ambiente local, tanto em JavaScript quanto em Wasm. A prova direta com Dart no Chrome passou. A versão Web de produção compilou em JavaScript. A verificação opcional de Wasm apontou duas incompatibilidades no pacote `image` 4.3.0.

## Antes da ativação

1. Confirmar que a API expõe o cadastro com recibo e aceita os cabeçalhos de revisão nas demais escritas.
2. Conferir a reconciliação dos dados dos dois bancos e a negativa de acesso financeiro direto pelo SDK.
3. Abrir duas abas com o mesmo titular. Criar o produto em uma, atualizar a outra e registrar a compra. Verificar o ID do produto, um único lançamento e a sequência de revisões.
4. Interromper a resposta de um comando. Reabrir a carteira e conferir que a chave anterior foi consultada antes de outra tentativa. Validar que outra conta não vê a operação.
5. Conferir exportação, reset e restauração com os mesmos produtos, ajustes, metas e alertas.

A validação local usa dados sintéticos. Nenhum comando deste guia publica o app.
