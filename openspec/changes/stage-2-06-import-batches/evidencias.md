# Etapa 2 · 06 · Evidências locais

[Oráculo](oraculo.md) · [Contrato e manifesto](manifesto.md) · [Recibos e conflitos](recibos.md)

## Dependências e diferenças

Revisões de partida API 5407c46, Flutter f13e7c0, Web 99404cd, com alterações locais anteriores preservadas. A 01 orientou a captura do contrato e a comparação de consumo. A 02 já tinha eliminado o intervalo entre movimentos e projeção em cada POST. A 03 orientou a minimização do manifesto e o isolamento por conta. A 04 trouxe a confirmação recuperável individual. A 06 conserva seus recibos, separa o progresso por arquivo e evita envio durante lançamento pendente ou incerto na interface. A 05 conserva os manifestos, distingue os ciclos após reset e restaura o ciclo anterior junto com a carteira. O reset continua desativado por padrão.

A implementação substitui a dependência dos contadores locais no SmartImportBloc. O arquivo é escolhido novamente para retomar. A API não mantém o conteúdo dos lotes ainda não enviados. A revisão local da análise não grava no Firestore. Conferir o mesmo mapeamento de abas e colunas ao retomar, sobretudo quando a proposta foi produzida por IA. A versão e a quantidade total são conferidas. Alterações na interpretação das linhas futuras com o mesmo total não são certificadas pelo hash dos bytes.

## Verificação reproduzível

| Comando ou cenário | Resultado |
| --- | --- |
| dotnet build CompreiNoTopo.sln -c Release --no-restore -m:1 -p:UseSharedCompilation=false | 0 erros. Permanecem NU1510 e NU1903 para o grafo anterior com Microsoft.OpenApi 2.0.0 |
| dotnet test CompreiNoTopo.sln -c Release --no-build -m:1 | 113/113. Os testes de emulador exigem ativação adicional |
| Ensaio conjunto abaixo | 5/5 em 9 s, incluindo 3 casos da 05. Duração local sem inferência de produção |
| flutter analyze --no-pub | Sem apontamentos |
| flutter test --no-pub --dart-define=PHASE2_LIMITS=true -r expanded | 1.474/1.474 |
| node tool/contracts/check.cjs e --workspace build/stage01-public.json | 71 rotas .NET, 41 operações da captura pública anterior e 24 rotas Node |
| node --test tool/contracts/check.test.cjs | 5/5 |
| git diff --check | Código 0 nos três repositórios para os arquivos rastreados |
| openspec validate --strict por change | 01, 05 e 06 válidas |

Iniciar Firestore Emulator 1.19.8 em 127.0.0.1 na porta 18586 e executar na API, em sessão isolada

```powershell
$env:FIRESTORE_EMULATOR_HOST='127.0.0.1:18586'
$env:TEST_IMPORT='1'
$env:TEST_BACKUP='1'
dotnet test tests/CompreiNoTopo.Tests -c Release --no-restore -m:1 -p:UseSharedCompilation=false --filter "FullyQualifiedName~ImportDecisionsAndInvalidLines|FullyQualifiedName~ImportRecoveryHttp|FullyQualifiedName~PortfolioBackupTests"
```

PortfolioOperationTests usa host HTTP .NET e identidades sintéticas. Anônimo 401 e segunda conta 404. PortfolioBackupTests confere importEpoch no reset e restauração. universal_batch_import_test.dart cobre interrupção, retomada e parada. import_export_services_test.dart cobre separadores, datas, moedas, taxas, cabeçalhos duplicados, dados incompletos, exportação e perda de resposta Dio. Os cenários são complementares. Não houve interrupção física, conta de produção, deploy, CI remota ou homologação visual autenticada dos novos controles. O item 3.4 continua aberto para navegador autenticado com massa isolada em 390 × 844 e 1200 × 900 nos dois temas. Não importar na carteira do usuário para esse ensaio.

## Contratos e publicação

CONTRACT_CAPTURE antes da atualização de contracts.runtime.json mostrou apenas GET e POST /api/v1/portfolio/imports/{id} e os schemas ImportBatch e ImportLine. OpenAPI do app descreve também as respostas e importEpoch. O contrato Firestore registra imports, importEpoch e previousImportEpoch. Inventário, campos, referência e exceção de publicação foram atualizados. A comparação limita a exceção aos dois métodos e dois schemas locais com revisão até 31/03/2027. A referência pública é a da 01. Atualizar captura após publicação e remover exceção.

A rota singular POST /api/v1/portfolio/import continua com a deduplicação anterior, sem recibo. Flutter usa somente o novo protocolo para importação autenticada em lote. Não fazer fallback automático para o legado. Nenhum consumidor direto dessa rota nova foi encontrado no Web Node, que preserva seu fluxo e seus contratos. Sem alteração de aliases, modelos gerados ou regras de cliente. A biblioteca crypto 3.0.8 já constava do lock e passou a dependência direta.

## Consumo, reversão e limites

Cada tentativa inédita realiza uma leitura do manifesto antes da validação e outra no commit, mais uma escrita de manifesto junto das escritas da carteira. A 02 continua realizando leitura completa inicial e conferência integral no commit. Para três lotes inéditos são seis leituras pontuais e três gravações adicionais de manifesto, além de consultas de seleção e recuperação. Repetição exata já confirmada usa uma leitura sem reconsolidar. A consulta GET lê um documento cumulativo. A contagem é estrutural, sem medição de faturamento ou garantia de latência. Os recibos crescem com o número de arquivos, sem expurgo automático. Não foi contratada infraestrutura.

Publicar primeiro a API em todas as instâncias. Conferir banco nomeado, regras privadas, tamanho das projeções e limites reais de transação. Validar leitura e suspensão antes do Flutter. No ensaio, Portfolio__PauseImports=true suspendeu o terceiro POST com 503 e GET manteve 800 confirmações. A retomada com a pausa removida concluiu apenas o saldo. A chave também protege a rota singular. A pausa atua na entrada e não interrompe commits em andamento. Nunca usar reset para reverter uma importação. Não apagar recibos durante rollback.
