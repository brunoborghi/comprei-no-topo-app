# E07 · Ativos e ordens

Isolar consulta de perfil, preparação do valuation e cálculo da ordem. A prévia e a confirmação preservam valores, moeda, conta e revisão do livro. Usar a transação confirmada pela API para desfazer. Sem negociação em corretora, alterações de contrato, de regras fiscais ou novas funcionalidades.

Validar cotação fracionária, total informado em BRL, USD, taxas, duplo toque, conflito de revisão, venda parcial, retirada pelo bruto e reversão. Conferir respostas tardias e a ausência de dados no Raio-X. Exercitar o fluxo com dados sintéticos e registrar a regressão dos dois projetos.

## Entrega local em 27/12/2026

As [regras de precisão, confirmação e revisão](../../../../docs/arquitetura-e-design.md#ativos-e-ordens) regem o formulário e a montagem do comando. O teste de interface reproduzia três problemas na versão anterior. A cotação de 12,346 era encurtada para 12,35, o produto de 2,5 por 12,346 chegava a 30,87 com taxa de 0,125 e a venda podia sair após alteração do livro. A prévia e a confirmação agora preservam 12,346, bruto de 30,86 e taxa de 0,12. Uma confirmação antiga não passa a valer para a nova revisão.

## Como repetir

```powershell
flutter test --no-pub test/features/assets/domain/services/order_amounts_test.dart test/features/assets/security_profile_bloc_test.dart test/features/assets/asset_order_journey_test.dart test/features/ux_phase_1_surfaces_test.dart
dart test -p chrome test/features/assets/domain/services/order_amounts_test.dart
```

O [teste integrado](../../../../test/features/assets/asset_order_journey_test.dart) percorre o caso de uso, BLoC, repositório e transporte com as [respostas HTTP sintéticas](../../../../test/fixtures/e07/orders.json). Na API, executar o ensaio de Ativos de `docs/E07.md`. Copiar a captura nova para `build/e0710-orders.json` no app e executar o comando abaixo. Os horários e IDs do servidor mudam a cada rodada. A correlação de `operationId` usa a chave da tentativa atual.

```powershell
flutter test --no-pub --dart-define=ASSET_ORDER_REPLAY=true test/features/assets/asset_order_journey_test.dart
```

Conferir conflito na revisão 18, venda parcial após releitura, reversão por ID, nova venda, retirada e reversão na revisão 24. O teste HTTP valida a repetição da mesma chave. Os testes do cliente conferem toque duplo, preservação do corpo e bloqueio de uma revisão antiga. O registro é local à carteira. Não há envio a corretora.

## Resultado

Passaram os 186 testes focados, incluídos nos 1.465 testes Flutter, e as oito integrações com as entradas versionadas e com as capturas locais. A jornada também passou com uma nova captura das ordens. Análise estática limpa e geração da injeção estável. Compilação Web em JavaScript aprovada. A verificação opcional de WebAssembly do app apontou os dois avisos já conhecidos de `image 4.3.0`.

Os dois testes decimais passaram diretamente em Chrome com o Dart. No Windows, o executor Flutter instalado devolveu 404 para CanvasKit e perdeu as barras no seletor dos testes aninhados. Em uma cópia temporária de `flutter_tools`, só os caminhos dos métodos `_localCanvasKitHandler` e `_wrapperHandler` de `flutter_web_platform.dart` passaram a usar `request.url.path` em vez do caminho nativo. Os cinco testes de perfil e decimais passaram em JavaScript e WebAssembly com essa cópia. SDK instalado preservado. O teste de ordens lê o arquivo local e roda na VM.
