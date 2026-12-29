# Change 20 · Evidências técnicas

Execução local em 23/12/2026. Bases de trabalho API 5407c46, Flutter f13e7c0 e Web 99404cd, com outras alterações locais preexistentes. Dados sintéticos e repositórios simulados. Sem credenciais, extratos, gravações na carteira real ou publicação de regras. [Precisão, exemplos e histórico por campo](precisao.md) · [Checklist](tasks.md).

## Dependências e diagnóstico

- [02 · cobertura](../2026-12-29-stage-2-02-portfolio-coverage/evidencias.md) fornece revisão do livro e disponibilidade da projeção. A alteração de metas não avança a revisão de transações.
- [04 · operações](../2026-12-29-stage-2-04-operations/evidencias.md) orienta a precondição de escrita e a recuperação após resposta incerta. O cliente precisa reler o mapa se perder uma confirmação.
- [09 · identidade](../2026-12-29-stage-2-09-market-identity/evidencias.md) orienta a distinção de classes. O Flutter juntava ETFs e Ações BR. Corrigidos o enum, os consumidores e a contagem do filtro. O rascunho inicial da Web usa os mesmos pesos padrão do Flutter. O contrato legado de notas não possui chave temporal.
- Inspeção do fluxo anterior. Duas edições não levavam revisão. A API aceitava soma incoerente e não restringia as chaves às nove classes. Flutter podia gravar via Firestore e carregava notas locais sem comparar outro dispositivo. A Web podia incluir mapas vazios no perfil e sugerir uma nota como se fosse confirmada ao inserir ativo. A tela misturava saúde da API e sucesso de sincronização. Essa linha de base é leitura de código, sem reprodução contra produção.

## Comportamentos verificados

| Caso | Evidência | Observação |
|---|---|---|
| Duas sessões na revisão 7 | API, TargetRevisionTests.StaleSessionAndInvalidAllocationsDoNotOverwrite | Primeiro mapa confirmado na 8. Segundo recebe a versão 8 e o mesmo mapa. Nova soma inválida e chave desconhecida não alteram a versão. Repositório em memória. |
| Limites e empates | TargetRevisionTests.Bounds, test/features/target_precision_test.dart e tools/target-precision.test.mjs | Os três clientes de teste reproduzem os cinco totais, o empate e o caso em que os arredondamentos levam a 99,94%. Rejeição de valores negativos e não finitos. |
| Transporte | Interceptor Dio em target_precision_test.dart | PUT exige revisão 7 entre aspas, dono esperado e bloqueio de repetição automática. Aceita mapa da 8 e rejeita resposta com revisão 7. Não exercita o middleware real. |
| Falha parcial de preferências | auth_bloc_test.dart e account_a11y_menu_test.dart | Login continua ativo. Menu mostra falha de gravação independentemente de leitura pendente ou com erro. Larguras 390 e 1440, dois temas, widgets simulados. |
| Notas em outro dispositivo | risk_journey_test.dart, cenário de segundo dispositivo | Sessão anterior não publica resposta atrasada sobre o novo dono. Falha offline preserva isolamento e impede confirmação. Importação exige ação. |
| Concorrência por símbolo | tools/account-notes.test.mjs | Edição de TEST4 preserva alteração remota de TEST3. Edição concorrente do mesmo ticker falha. Rascunho vazio não apaga o mapa. Chaves que colidem após normalização são rejeitadas. |
| Preferências e alertas | Revisão de auth_remote_datasource.dart, live_market_repository_impl.dart, portfolioSync.ts e firestore.rules | Escala não leva tema. A lista de campos de preferências Web exclui metas e notas. Alertas seguem fluxo independente. Falta medir reconexão e atualização entre clientes reais. |

## Verificação reproduzível

| Camada | Comandos e resultado |
|---|---|
| API | dotnet build CompreiNoTopo.sln -c Release --no-restore -m:1 -p:UseSharedCompilation=false e dotnet test CompreiNoTopo.sln -c Release --no-build. 235 aprovados, zero ignorados. NU1510 e dois NU1903 para Microsoft.OpenApi 2.0.0 permanecem no build. |
| Flutter | flutter analyze --no-pub sem erro ou warning. Dois avisos informativos de estilo em portfolio_api_datasource.dart e investor_history_replay_test.dart. flutter test --no-pub --dart-define=PHASE2_LIMITS=true -r expanded, 1.510 aprovados. A rodada inicial encontrou quatro expectativas de oito classes no Widgetbook, corrigidas para nove. Recorte de conta, risco, precisão e bloc da carteira com 54 aprovados, incluídos na suíte. |
| Web | npm run lint executa tsc --noEmit. node --test tools/*.test.* com 14 aprovados. npm run build concluído, avisos de configuração nativa do Vite e blocos maiores que 500 kB. |
| Contratos | node tool/contracts/check.cjs --check build/stage01-public.json, 75 rotas .NET, 41 operações públicas e 24 rotas Node. node --test tool/contracts/check.test.cjs, 5 aprovados. OpenSpec strict válido. |

Os dois OpenAPI documentam a edição condicional e o contrato Firestore descreve o campo opcional de versão. A cobertura do app inclui o instante da projeção e a versão das metas. Atualizados tools/surface.json, tool/contracts/reference.json, contratos.csv e campos.csv após comparação dos candidatos. A captura contracts.runtime.json permanece equivalente desconsiderando finais de linha. O inventário de rotas não captura a semântica do If-Match lido pelo HttpContext. A rota, o método, a política e o corpo de entrada foram mantidos. A exigência do cabeçalho altera a compatibilidade de escrita. Não houve mudança em índices, em rotas Node ou em fontes externas.

## Custo incremental estimado por operação

| Fluxo | Leituras e escritas de documentos |
|---|---|
| Ler cobertura | 0 adicionais. Reutiliza perfil e resumo já obtidos. |
| Salvar metas | 1 leitura de perfil por tentativa e 1 escrita no sucesso. Conflito de revisão sem escrita. Validação antes do repositório sem operação de dados. |
| Consultar notas Flutter | 1 leitura de perfil no servidor por atualização. Web aproveita perfil na hidratação. |
| Atualizar notas | 1 leitura por tentativa, 1 escrita quando há mudança. Reescreve o mapa consolidado na transação para evitar duplicar grafias antigas. |
| Preferências e alertas | Patch de perfil por gravação. Sem novo listener de alertas. Migração de carteira Web confere existência do perfil antes do lote. |

Estimativa pelo caminho de código. Repetições transacionais, regras, listeners existentes, bytes, latências e faturamento não medidos. Nenhum novo serviço contratado.

## Implantação, reversão e homologação final

1. Em ambiente isolado, conferir regras de criação, atualização parcial e bloqueio de escrita direta de classTargets e targetRevision. A exclusão direta do perfil fica bloqueada para impedir reinicialização da revisão. Validar recuperação e exclusão administrativa antes do deploy.
2. Coordenar API, regras e clientes em janela de manutenção de escrita. Clientes antigos sem precondição recebem 428 e precisam atualizar. Cliente novo com API antiga não consegue garantir a edição condicional. Não permitir versões mistas gravando.
3. Ensaio local de preservação com as fixtures de versão antiga, cache vazio e leitura legada. Manter cópia por proprietário. Em reversão, suspender escrita, manter a proteção da API, voltar a interface em modo de consulta e conferir mapa e revisão. Para restaurar valores anteriores, reenviar o mapa escolhido com a versão corrente, gerando versão maior. Nunca decrementar contador nem restaurar perfil inteiro. Não houve rollback de infraestrutura.
4. Na change 23 verificar duas sessões autenticadas, 390 × 844 e 1200 × 900 em Papel quente e Grafite sóbrio, mais 360 e 1440 para edição e retorno. Conferir foco, máscara, rascunho após 409, reconexão, troca de conta, preferência parcial e alertas. Comparar recálculo com timestamp do resumo. Medir custos e executar testes com regras reais ou emulador. A validação de widgets não substitui esse aceite. As pendências das changes 14 a 19 seguem no escopo final.
