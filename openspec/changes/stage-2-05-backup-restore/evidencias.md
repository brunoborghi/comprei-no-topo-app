# Etapa 2 · 05 · Evidências de implementação local

[Oráculo prévio](oraculo.md) · [Manifesto e matriz](manifesto.md) · [Relatório de restauração](restauracao.md)

## Estado de partida e decisão

Revisões de partida da API 5407c46, Flutter f13e7c0 e Web 99404cd com alterações locais preexistentes nos três diretórios. A 01 registrou a diferença potencial de banco nomeado e padrão. A 02 eliminou o laço destrutivo, mas ainda devolvia a única cópia na resposta. A 03 exige isolamento e minimização. A 04 já protege tentativas individuais e mantém recibos fora do reset. A 05 não reutiliza a janela de sete dias da 04 como autorização de retenção.

A preparação admite escritas concorrentes sem bloqueio prolongado. Se a origem mudar, a publicação falha por versão e token, inclusive para gravações sem incremento de revisão. O último commit relê a carteira, manifesto e partes. O estado anterior nunca é apagado por lotes. Há um único commit de exclusão e um único commit de restauração. A área isolada é a coleção reconstituída em memória pelo servidor.

## Contratos e implementação

- API em FirestorePortfolioBackup.cs, FirestorePortfolioCoverage.cs, ResetPortfolioUseCase e PortfolioEndpoints. As duas novas rotas usam AllowlistedInvestor e respostas private, no-store. O DTO de entrada mantém confirmPhrase. O servidor antigo não interpreta a prévia, portanto publicar primeiro a API em todas as instâncias.
- Flutter em portfolio_snapshot.dart, portfolio_api_datasource.dart, portfolio_repository_impl.dart, portfolio_bloc.dart e smart_import_export_sheet.dart. Prévia associada à sessão, confirmação vinculada ao identificador exibido, sem sucesso fictício em modo local. Depois da confirmação uma nova leitura recupera a cópia elegível pelo restoreId. A prévia fica ausente ou bloqueada se o servidor não oferece suporte. Não há importação de arquivos arbitrários.
- Captura CONTRACT_CAPTURE comparada antes de atualizar contracts.runtime.json. Apenas GET /api/v1/portfolio/reset/{id} e POST /api/v1/portfolio/reset/{id}/restore foram adicionados ao runtime. Os schemas gerados ficaram iguais. O YAML manual explicita também cabeçalhos, coverage e ResetStatus. Atualizados firestore-contract.json, campos.csv, contratos.csv, reference.json, check.cjs e exceção temporária até 31/03/2027. Remover a exceção após publicação e nova captura.
- Web legado sem consumidor de reset da carteira. resetImportState só limpa o modal. Sem alteração do Node, dos aliases, do leitor portátil ou das regras Web. A regra padrão local nega acesso às novas subcoleções, sem regra específica de cliente. Conferir regras efetivas no ambiente de destino antes de ativar.

## Verificação

| Execução | Resultado |
| --- | --- |
| dotnet build CompreiNoTopo.sln -c Release --no-restore -m:1 -p:UseSharedCompilation=false | 0 erros, avisos anteriores NU1510 e NU1903 de Microsoft.OpenApi 2.0.0 |
| dotnet test CompreiNoTopo.sln -c Release --no-build -m:1 | 111/111. Os ensaios condicionais requerem execução adicional |
| Firestore Emulator 1.19.8 com TEST_BACKUP=1 e FIRESTORE_EMULATOR_HOST=127.0.0.1:18585 | 4/4, incluindo HTTP com autenticação sintética e reinício |
| flutter analyze --no-pub | Sem apontamentos |
| flutter test --no-pub --dart-define=PHASE2_LIMITS=true -r expanded | 1.469/1.469 |
| node tool/contracts/check.cjs --workspace build/stage01-public.json | 69 rotas .NET, 41 operações da captura pública da 01, 24 rotas Node |
| node --test tool/contracts/check.test.cjs | 5/5 |
| openspec validate em modo strict para 01 e 05 | Válidas |
| git diff --check | Sem erros nos arquivos rastreados dos três repositórios |

A primeira tentativa na porta 18581 falhou na conexão e não serve de evidência de domínio. A execução isolada em 18585 usou projetos demo, emulador e diretório de saída próprios. O ensaio de quatro casos precedeu a limpeza do aviso de nulabilidade para omitir restoreId sem valor. A suíte geral foi executada após esse ajuste.

## Custo e implantação

Para P partes inéditas, a preparação grava 1 manifesto e P pares de parte e progresso. A publicação acrescenta uma atualização do manifesto ao reset da 02. Além da leitura completa inicial e da conferência final há uma leitura integral de preparação, leituras de controle por parte e leitura das P partes na validação. GET de estado lê um documento. A restauração relê o livro, manifesto e partes e recria os documentos, a revisão e o estado. Repetições, índices, tamanho dos campos, retenção e conflitos afetam o consumo. Não houve medição de fatura ou contratação.

Manter desativado até conferir o banco nomeado, regras privadas, prazo, descarte, custos e limites de commit com índices reais. Publicar a API compatível antes do Flutter. Conferir GET de estado, restauração e rollback em ambiente isolado. Só então habilitar novas exclusões. Sem deploy, uso da carteira real, login real, CI remota ou homologação em aparelho. Validação de interface por testes de widget, não por navegador autenticado. A pendência de homologação continua na 23.
