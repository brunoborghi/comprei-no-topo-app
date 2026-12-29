# Aceite técnico local · etapa 2 / 03 · 23/12/2026

[Isolamento e ciclo de vida](matriz-isolamento.md) · [Colisões, oráculos e custos](relatorio-colisoes.md) · [Delta](specs/ai-and-smart-import-export/spec.md)

## Escopo e dependências

Conferidos os contratos da [01](../2026-12-29-stage-2-01-contracts/evidencias.md) e as restrições de leitura da [02](../2026-12-29-stage-2-02-portfolio-coverage/evidencias.md). Nenhuma nova leitura integral, mudança de banco, regra de consolidação ou escrita de carteira foi introduzida para IA. O briefing usa os dados disponíveis na tela. O recorte de símbolos não prova cobertura integral da carteira. Não foi acrescentada consulta à API para enriquecer o parecer Flutter com DRE. Por isso o cliente pode receber o aviso de insuficiência.

O delta substitui o requisito anterior de TTL e amostras de linhas. A especificação base permanece intacta até o arquivamento. Ambos os YAMLs OpenAPI foram atualizados. A referência de contratos e o inventário foram regenerados. Mantidas 65 rotas .NET, 41 operações publicadas na captura 01 e 24 rotas Node. A captura representa o ambiente publicado antes da entrega. Não houve implantação. Os contratos Firestore permanecem sem mudança porque não há persistência nova. forceRefresh é aceito para compatibilidade. cached permanece falso e cacheEntries zero.

Exemplos parciais de respostas de teste, sem dados de usuários.

```json
{"briefing":{"headline":"ACCOUNT_B","cached":false}}
```

```json
{"coverage":{"sheets":1,"sampleRows":0,"schemaOnly":true}}
```

## Implementação e validação

| Fronteira | Evidência |
|---|---|
| GeminiAiService.cs e AiEndpoints.cs | Retirada do armazenamento de respostas, status compatível, filtro HTTP e erros sanitizados. PrivateInsightsTests.cs cobre duas identidades autenticadas no host de testes, aliases, marcador, DRE, importação e indisponibilidade |
| Flutter | AiAnalystBloc, cartões, interceptor Dio, repositório e modelo. A geração anterior é descartada. SmartImportBloc continua produzindo prévia local. Aviso de envio atualizado |
| Web | server.ts, apiClient.ts, App.tsx, NoticiasFocusView, AtivosView e ImportExportModal. A troca de sessão invalida hidratações antigas. Falha ao confirmar a carteira impede exibir dados anteriores e pede novo acesso. Uma conta nova após outra conta identificada não herda automaticamente a carteira em memória |
| Logs | Inspeção dos caminhos modificados. Erros públicos sem corpo bruto e nenhum log novo de prompt, conteúdo de arquivo ou resposta. Os relatórios não incluem credenciais. Não foi feita auditoria de logs de infraestrutura ou do provedor |

### Comandos por repositório

- API — dotnet build CompreiNoTopo.sln -c Release --no-restore e dotnet test CompreiNoTopo.sln -c Release --no-build. 104 aprovados, incluindo cinco novos testes. Sem chave ou tráfego Gemini. Mantidos avisos NU1510 e NU1903 da 01. O teste condicional do emulador da 02 não executa integração sem COVERAGE_REPORT.
- Flutter — flutter test --no-pub --dart-define=PHASE2_LIMITS=true, 1.452 aprovados. Após atualizar o aviso, nova execução de test/features/ai_import_export com 20 aprovados. flutter analyze --no-pub sem problemas.
- Web — npm run lint e node tools/contract-surface.cjs aprovados. node --test tools/private-insights.test.cjs, três aprovados com Firebase e fetch simulados. node --experimental-strip-types --test tools/portfolio-coverage.test.mjs, três aprovados. Os testes usam Node 22.22.2 e o recurso experimental de remoção de tipos. Novo comando de IA incluído na CI Web.
- App — node tool/contracts/check.cjs, node tool/contracts/check.cjs --workspace build/stage01-public.json e node --test tool/contracts/check.test.cjs, comparação integrada aprovada e cinco testes verdes. openspec validate stage-2-03-private-insights --strict aprovado. Revisão dos diffs e git diff --check nos arquivos rastreados envolvidos.

## Ensaio de reversão e limites

O ensaio desabilitou o provedor injetado após a primeira resposta, repetiu o briefing e recebeu 503 sem recuperar texto anterior. O cliente acessou cotações sintéticas independentemente de IA. A geração atrasada foi invalidada ao encerrar a sessão de teste. O mapeamento local permanece disponível. Não reverter para binários com o mapa de respostas pessoais. Em publicação, retirar instâncias antigas de circulação e reiniciá-las para descartar o mapa em memória. A aplicação não possui uma rotina de exclusão remota de dados do provedor.

O ensaio é local. Não houve acesso a conta real, publicação, execução remota da CI, teste visual em aparelho ou medição de cota externa. O servidor Node foi inspecionado e compilado, sem teste ponta a ponta com o SDK Gemini. A autenticação HTTP com duas identidades foi testada na API .NET. O histórico local Web anterior à identificação do titular não recebeu migração de armazenamento nesta change. A troca de usuário depois de uma solicitação pode consumir cota mesmo quando o cliente ignora o resultado.
