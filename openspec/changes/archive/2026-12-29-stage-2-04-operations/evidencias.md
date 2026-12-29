# Aceite local · etapa 2 / 04 · 23/12/2026

[Contrato de operação](contrato-operacao.md) · [Diagrama de estados](diagrama-estados.md) · [Especificação](specs/portfolio-api-and-persistence/spec.md)

## Ponto de partida e oráculo

A [01](../2026-12-29-stage-2-01-contracts/evidencias.md) identificou o custo de leitura integral e a diferença possível de banco. A [02](../2026-12-29-stage-2-02-portfolio-coverage/evidencias.md) já reuniu livro, posições, revisão e resumo na mesma transação. A descrição inicial desta proposta sobre gravações separadas ficou superada. A [03](../2026-12-29-stage-2-03-private-insights/evidencias.md) orientou o isolamento por titular, o descarte de conteúdo livre e a validação de respostas atrasadas.

Antes da 04, cada execução de AddTransactionUseCase criava um ID financeiro independente com hora e GUID. Não existia recibo consultável. A proteção local contra reenvio não sobrevivia à recriação do cliente. Uma segunda exclusão procurava um documento que já não existia.

O oráculo sintético parte de zero, com uma unidade de SYN3 por R$ 10. op-A duas vezes deve produzir uma compra. op-B igual deve produzir outra. Excluir a segunda duas vezes deve deixar uma. Duas vendas concorrentes dessa unidade devem terminar sem posição, com dois movimentos no livro e revisão 4. Não há tolerância de quantidade ou de revisão.

## Resultados observados

| Ensaio | Resultado |
|---|---|
| POSTs simultâneos com op-A e revisão zero | Dois retornos com o mesmo recibo serializado, uma identidade financeira. A consulta após recriar o host HTTP e o repositório encontrou o mesmo recibo no emulador |
| op-B com compra igual e revisão 1 | Outro ID e revisão 2 |
| DELETE repetido com mesma chave | Mesmo recibo da revisão 3 |
| Duas vendas simultâneas sobre a revisão 3 | Uma resposta 201, uma 409. Livro final com dois movimentos, zero posições e revisão 4. Nova venda acima do saldo recusada |
| Carga alterada, revisão divergente, chave inválida | 409, 409 e 400. Rota sem credencial retornou 401 |
| Outro titular | GET não revelou recibo de A e retornou 404. A mesma chave pôde registrar compra independente na conta B |
| Cancelamento antes e depois do commit | Marcador anterior impediu gravação. Cancelamento posterior devolveu o recibo sem apagar o lançamento |
| Expiração | Horário do recibo sintético recuado em oito dias. GET e repetição receberam 410 e o livro permaneceu na revisão 4 |
| Perda de resposta no Flutter | Transporte simulado falhou após o envio. Outra instância consultou a referência salva, ignorou conta diferente, bloqueou reenvio, recusou revisão 17 e aceitou 18 |
| Confirmação seguida de falha de GET | Referência com ID do lançamento preservada, conferida na leitura seguinte e removida. Um envio financeiro |
| Cancelamento na recuperação | GET 404 tipado seguido de encerramento da tentativa, sem segundo lançamento |
| Exclusão e leitura atrasada | Referência mantida até a revisão de confirmação |
| Primeiro lançamento | A matriz de widgets existente cobre 360, 390, 1200 e 1440 nos dois temas. O Raio-X fica fechado enquanto pendente e abre após posição confirmada. A troca de conta e o atraso foram testados separadamente na camada de dados |

A resposta perdida foi simulada no Flutter. A concorrência, o recibo, a exclusão, a venda e o isolamento utilizaram o host HTTP de teste .NET e o Firestore Emulator. Não se interrompeu uma conexão real de produção. O reinício recriou o host e o repositório com o banco preservado. No Flutter recriou-se a fonte de dados com preferências simuladas, sem reiniciar um aparelho físico.

## Artefatos e verificações

- API em PortfolioEndpoints, PortfolioOperations, PortfolioUseCases, FirestorePortfolioOperations e FirestorePortfolioCoverage. Os cabeçalhos foram liberados no CORS. PortfolioOperationTests.cs exercita o protocolo pelo HTTP. O golden contracts.runtime.json mudou somente nos dois métodos e no caminho de operação. O primeiro teste de referência detectou a diferença antes da atualização.
- Flutter em portfolio_operations.dart, portfolio_api_datasource.dart, portfolio_repository_impl.dart, portfolio_snapshot.dart e portfolio_bloc.dart. transaction_write_integrity_test.dart contém nove casos, quatro deles novos. O quick composer já conferia origem, tentativa e estado de leitura.
- Os contratos [HTTP](../../../contracts/openapi.yaml) e [Firestore](../../../contracts/firestore-contract.json) foram atualizados. O [inventário](../2026-12-29-stage-2-01-contracts/contratos.csv) contém 67 operações .NET locais, 41 operações da captura pública e 24 rotas Node. O inventário ativo tem 789 linhas de campos. A exceção datada de 31/03/2027 permite apenas a ausência do novo caminho na captura publicada. As demais rotas e esquemas continuam comparados. Revogar essa exceção ao publicar.
- O Web legado usa escrita direta, sem consumidor dessas rotas. O servidor Node, o contrato Web, importação em lotes, reset e fluxos de convidado não foram migrados. Não estender a garantia por chave a esses caminhos. O recibo fica fora das coleções de reset para que uma resposta tardia não recrie um movimento apagado.
- Build Release sem restore com zero erros. Permanecem os avisos NU1510 e NU1903 da 01. Suíte .NET com 107 aprovados. O cenário de emulador é condicional e foi executado também na seleção explícita de três testes, todos aprovados. Não somar os totais.
- Flutter com 1.456 testes aprovados usando PHASE2_LIMITS=true e análise estática sem problemas. Web com TypeScript, superfície de contrato e seis testes das changes 02 e 03 aprovados. App com cinco testes do comparador e verificações offline e integrada aprovados. Diffs rastreados revisados sem erros de whitespace. Validação strict da 04 concluída.

## Reprodução

Em terminal separado na API, iniciar o JAR local descrito na 02. O teste usa EmulatorOnly, endereço de loopback e projeto demo-ops aleatório. A execução não requer credenciais da nuvem.

```powershell
java -jar ../comprei-no-topo-app/build/firestore-emulator-1.19.8.jar --host 127.0.0.1 --port 18581
```

```powershell
dotnet build CompreiNoTopo.sln -c Release --no-restore
dotnet test CompreiNoTopo.sln -c Release --no-build
$env:FIRESTORE_EMULATOR_HOST = '127.0.0.1:18581'
$env:TEST_OPERATIONS = '1'
try {
  dotnet test CompreiNoTopo.sln -c Release --no-build --filter FullyQualifiedName~PortfolioOperationTests
} finally {
  Remove-Item Env:TEST_OPERATIONS,Env:FIRESTORE_EMULATOR_HOST
}
```

No app com os repositórios irmãos e a captura local da 01 disponíveis.

```powershell
flutter test --no-pub --dart-define=PHASE2_LIMITS=true
flutter analyze --no-pub
node tool/contracts/check.cjs
node tool/contracts/check.cjs --workspace build/stage01-public.json
node --test tool/contracts/check.test.cjs
openspec validate stage-2-04-operations --strict
```

## Custo, publicação e reversão

Uma gravação inédita com chave soma até três leituras pontuais da operação no caminho normal e uma criação de documento às varreduras da 02. Uma repetição já confirmada ou uma consulta de estado usa uma leitura pontual. Encerrar uma tentativa ausente requer leitura e criação condicional. Conflitos do banco podem repetir a transação. A atualização de tela ainda utiliza GET integral. Não houve cobrança observada, nova infraestrutura, medição de fatura ou estimativa de custo mensal. A retenção de referências cresce com o uso. Antes de compactar ou apagar registros, definir como continuar rejeitando chaves vencidas.

1. Confirmar o banco nomeado efetivo por ambiente. Publicar a API com leitura, cancelamento, escrita atômica e CORS antes do cliente. Verificar que todas as instâncias respondem ao GET de operação com o código tipado. Não habilitar novos clientes sobre versões mistas.
2. Atualizar a captura pública e remover a exceção temporária. Liberar o Flutter somente depois de verificar situações de conflito, identidade e resposta perdida.
3. Em reversão, manter a API com recibos e configurar Portfolio__PauseTransactions=true. O teste de rollback simulou a pausa via configuração, recebeu 503 nas duas gravações e recuperou o recibo já confirmado por GET. A pausa abrange lançamentos individuais, não bloqueia outros endpoints. Não apagar o histórico de chaves nem reimplantar gravadores sem a proteção.
4. Não houve publicação, homologação com conta real, CI remota, interrupção física de aparelho ou alteração de infraestrutura. O emulador foi encerrado ao final. A entrega cobre a implementação e o aceite técnico local.
