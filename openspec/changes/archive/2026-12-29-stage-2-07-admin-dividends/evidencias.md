# Etapa 2 · 07 · Evidências locais

Implementação local sobre API 5407c46, Flutter f13e7c0 e Web 99404cd com alterações anteriores preservadas. [Oráculo](oraculo.md) e [resultados por origem, diferenças e recibo](diagnostico.md). Sem implantação ou escrita em produção.

## Dependências e escopo

| Change | Aplicação na 07 |
|---|---|
| 01 contratos | Inventário, referência, OpenAPI e contrato Firestore atualizados. Mesmas rotas e corpos de entrada. |
| 02 cobertura | Quantidade total separada da lista apresentada. Corte, divergência e falha de leitura não autorizam substituição. |
| 03 dados privados | Autorização AdminInvestor em cada chamada. Vínculo por hash do e-mail normalizado. Erros externos sanitizados. |
| 04 operações | Chave de tentativa validada no servidor e repetição sem republicação. |
| 05 restauração | Base anterior preservada e reversão condicional da janela. |
| 06 lotes | Prévia versionada, validade, conferência da revisão e bloqueio de publicação parcial. |

A 01 é a dependência formal. Nenhuma pendência de homologação anterior foi encerrada por estes ensaios. O projeto Node não chama estas operações, por isso não houve alteração ou execução de sua suíte de produto. O verificador cobre 71 rotas .NET, 41 operações públicas e 24 rotas Node. A comparação de workspace usa a captura stage01-public.json local, sem recaptura remota. O OpenAPI manual documenta os cabeçalhos que o endpoint lê do contexto HTTP. Leitores mantêm os campos anteriores. O cliente antigo precisa ser atualizado para publicar, pois sem versão e chave recebe 409. acceptEventCap continua aceito no corpo sem poder liberar cortes.

## Controles

O serviço limita a seis as consultas concorrentes por instância singleton. Orçamentos de 8 s por origem e 15 s no diagnóstico contra 45 s no cliente. Não são garantia de duração da gravação ou do transporte. Cancelamento encerra a espera e resultados tardios não alteram o diagnóstico. A janela inclusiva começa três dias antes do primeiro evento financeiro da origem e termina hoje em UTC. Outros tipos e datas externas permanecem. A verificação de reposição considera tipo e mês, com no máximo uma reposição por evento novo distinto. Essa aproximação não prova identidade econômica nem detecta omissão invisível em todas as fontes.

O painel exibe duração e cobertura. A confirmação não tem repetição automática. O servidor valida autor, código, fonte, revisão, chave e vencimento de cinco minutos. 403 para autor indevido, 409 para revisão obsoleta ou tentativa incompatível. A auditoria guarda versão, autor pseudonimizado, fonte, chave e instante. Não publicar documentos de revisão nos logs, pois podem conter metadados anteriores.

## Verificações reproduzíveis

| Execução | Resultado |
|---|---|
| dotnet build CompreiNoTopo.sln -c Release --no-restore | zero erros. Permanecem NU1510 e NU1903 em Microsoft.OpenApi 2.0.0 |
| dotnet test CompreiNoTopo.sln -c Release --no-build | 120/120 após ajustar a contagem do teste para a base de seis eventos |
| dotnet test com filtro FullyQualifiedName~AdminDividend, TEST_DIVIDENDS=1 e FIRESTORE_EMULATOR_HOST=127.0.0.1:18587 | 19/19, incluindo disputa e reversão no emulador isolado. Subconjunto da suíte |
| flutter analyze --no-pub | sem apontamentos |
| flutter test --no-pub --dart-define=PHASE2_LIMITS=true | 1474/1474. Atraso e nova tentativa em 320, 360, 390, 600, 679, 680, 1039, 1040, 1200 e 1440 × 900, claro e escuro, em widgets |
| node tool/contracts/check.cjs e --workspace build/stage01-public.json | ambos passaram. node --test tool/contracts/check.test.cjs passou 5/5 |
| openspec validate com --strict | 01 e 07 válidas. git diff --check sem erros nos três repositórios |

## Consumo e reversão

Diagnóstico faz uma leitura de base, quatro consultas lógicas de mercado e consulta ao dump. Cada adaptador pode realizar várias chamadas. A prévia repete esse trabalho e grava uma revisão apta de até 850.000 bytes de JSON. Confirmação sem disputa lê três documentos e altera três documentos em uma transação. Repetição lê três sem gravar. Retentativas transacionais podem elevar leituras. A validade é lógica, sem limpeza física automática. Monitorar volume de revisões, índices e recibos e definir retenção antes de escala. Nenhum recurso pago provisionado.

Ativar Market__PauseDividendConfirm=true na configuração da API para bloquear confirmações com 503 mantendo consulta. Para reverter, identificar ticker e versão vencedora e executar RestoreDividendWindowAsync no contexto interno autorizado. A transação confere a marca de aplicação e o conteúdo da janela, preserva o exterior e registra restoredAt. Em conflito interromper e revisar a base. Renovar caches em memória dos processos e conferir por nova leitura antes de reabrir. Não há rota pública de restauração.

## Pendências de aceite

* 2.3 — testes sintéticos concluídos. Repetir diagnóstico e prévia de PETR4 e VALE3 com fontes autorizadas e persistência isolada. Medir tempos, quantidade, corte e revisão. Não confirmar no ambiente compartilhado.
* 3.4 — a aba local encontrada estava em Mercado. Não foi comprovado que executava os novos binários com perfil administrativo e banco isolado. Validar a aplicação autenticada em 390 × 844 e 1200 × 900 nos dois temas, incluindo espera, vazio, parcial, recuperação, teclado e retorno. Conferir acesso direto negado aos documentos administrativos no ambiente de destino. Sem evidência de CI, aparelho físico ou custos reais.
