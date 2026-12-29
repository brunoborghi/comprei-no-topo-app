# RC23.1 · Rodada 1 de integridade e recuperação · 24/12/2026

**Atualização posterior da 05** · [Recuperação segmentada](segmentos.md) substitui o bloqueio anterior de 20 mil e atualiza as instruções de reversão. Preservar transferências ativas até a conclusão.

[Voltar à matriz](matriz.md) · [Leituras brutas](23-p0-coverage.json) · [Manual](reversao.md)

**Execução local concluída com restrições. Liberação retida.** Mesmas bases de trabalho da RC23.1 com correções internas de backup e novos testes. Sem alteração de rotas, campos, aliases, schema ou regras de cálculo. Dados sintéticos e projetos demo em loopback. Não houve deploy, ação em carteira do usuário ou nova despesa.

## 01 a 04 · leitura, isolamento e recibos

- 01. Captura runtime comparada ao arquivo versionado sem diferenças funcionais. Inventário de 75 rotas .NET, 41 operações públicas congeladas e 24 Node. Cinco testes do verificador passaram. O build Release ainda acusa NU1903 para Microsoft.OpenApi 2.0.0. A versão pública vigente, custos e taxa real de cache não foram certificados.
- 02. Em 14 tamanhos incluindo zero, o gerador compara quantidade mapeada, rejeições e total com o esperado. A leitura legada de 20.000 linhas produziu 81 páginas, 80 verificações de revisão, 7.712.366 bytes e R$ 200.990 em 9.709,88 ms. O recorte anterior de 5.000 retornaria R$ 50.000. A massa de backup abaixo tem outra composição.
- 03. Cinco testes .NET de insights e seleção de seis testes Node de insights e cobertura. Incluem dois titulares, rotas legada e v1 e política de cache. Não aprovar exposição em telas, telemetria ou cota real com base nesses resultados.
- 04. Duas solicitações simultâneas da mesma operação produziram recibos iguais. Após reinício, leitura por outro titular retornou 404. Duas vendas disputando o mesmo saldo produziram uma criação e um conflito. Operação cancelada recusada e recibo expirado retornou 410. Na restauração HTTP, o primeiro recibo foi recuperado e reenviado com a revisão original sem duplicar a compra. Falta reproduzir desconexão real no cliente.

## 05 · recuperação em banco nomeado local

| Movimentos | Resultado | RestoreAsync |
|---|---|---|
| 401 | Restauração e repetição idempotente | 21,48 ms |
| 850 | Restauração e repetição idempotente | 50,33 ms |
| 5.001 | Manifesto inconsistente recusado, correção e retomada | 241,81 ms |
| 20.000 | Prévia desabilitada e execução recusada com livro intacto | Não executado |

Banco acceptance-p0 no Firestore Emulator 1.19.8. Uma observação por tamanho, sem inferir SLA. Interrupção após os primeiros 400 documentos. Conferidos titular, expiração, revisão, checksum, falta de parte, preservação do perfil, produtos, alertas, posição, histórico e operação repetida. No caso de 5.001 foram introduzidas contagem de partes incorreta, regressão do progresso, valor extremo por coleção e divergência de uma transação. A cópia permaneceu com uma parte antes da retomada válida.

**Correções aplicadas.** A leitura anunciava reset habilitado para uma carteira cuja cópia ultrapassava o limite preventivo de 6.000.000 bytes canônicos. A prévia agora aplica o mesmo limite, mantendo a conferência na execução. A retomada passou a verificar número de partes, progresso por coleção com soma em 64 bits e existência e conteúdo das partes já declaradas antes de avançar. Parte inesperada exige conflito e revisão, sem sobrescrita. Há custo adicional de serialização na prévia quando a funcionalidade está ativa e de leitura por parte na retomada. Medir antes de promover.

A primeira tentativa com 20 mil excedeu o limite antes da interrupção induzida. A regressão comprova que nenhum manifesto ou parte foi criado, o token de leitura permaneceu igual e o livro conservou 20 mil compras e R$ 200 mil investidos. O limite depende dos bytes. 5.001 não é um teto universal. A recuperação integral de uma cópia acima do limite permanece bloqueada. Para liberar, implementar e ensaiar recuperação segmentada com publicação atômica, controle de revisão, retenção e descarte no ambiente alvo. Não elevar o limite sem validar os limites de transação.

### Mesmo livro nos cinco estágios

Duas compras SYN3 de uma unidade a R$ 10, em 01/01 e 03/02/2025. O host HTTP de teste com Firestore emulado capturou revisão 2 antes de zerar e 4 após restauração. A revisão 3 decorre da transição esperada, sem captura Flutter intermediária. Repetir a restauração e a primeira compra manteve revisão 4, duas transações idênticas, posição 2 e R$ 20 investidos. LedgerQuery gerou o extrato de cada snapshot. O Flutter leu as capturas via Dio, conferiu quantidade, datas, valores e revisão e comparou as oito colunas de dados do CSV, incluindo IDs. Revisão conferida separadamente e queryId excluído da igualdade. Sem arredondamento ou tolerância monetária. Teste do consumidor com captura, sem navegador autenticado.

## 06 a 08 · retomada, administração e contenção fiscal

- 06. Importação HTTP em 400 + 400 + 50. Data inválida e salto de lote recusados. Reinício em 800, outro titular sem acesso. Repetição aceita, linha alterada rejeitada e pausa em 503 preservando checkpoint. Final de 850 compras unitárias no mesmo ativo, revisão 3, R$ 8.500 e CSV de 851 linhas incluindo cabeçalho. Faltam conversões e edição concorrente em sessão real.
- 07. Quatro testes HTTP administrativos e 18 na seleção de conciliação e séries. Cobertura de permissão, pausa, validade de versão, resposta tardia e preservação da escolha. Não houve confirmação no cache compartilhado real. Repetir com dois administradores, cancelamento e retificação.
- 08. Nove testes de relatório e quinze de reconciliação passaram. Aceite impedido até confronto independente de informes, exercícios, baixas e produtos. O aceite financeiro da 14 permanece adiado.

## Reprodução e contabilidade

API Release com 246 resultados positivos. As seleções de 34 testes dirigidos e 26 com flags de emulador são reexecuções. O total geral inclui métodos que retornam quando a flag está desligada. Repetir o [protocolo local](evidencias.md#reprodução) com emulador vazio em cada porta. Usar as seleções do relatório anterior e saída detalhada. Definir ACCEPTANCE_BACKUP no processo .NET para a pasta absoluta build do Flutter, existente. TEST_BACKUP=1 em 127.0.0.1:18585, TEST_OPERATIONS=1 em 18581, TEST_IMPORT=1 em 18586 e TEST_DIVIDENDS=1 em 18587. Desligar as demais flags entre execuções. A captura original 23-http.json é gerada com ACCEPTANCE_23 no teste SyntheticSnapshotToFlutter. Não versionar os arquivos HTTP.

No app, executar após sucesso dos produtores das capturas.

~~~powershell
flutter test --no-pub test/features/stage23_acceptance_test.dart --dart-define=ACCEPTANCE_BACKUP=true --dart-define=ACCEPTANCE_23=true -r expanded
node openspec/changes/archive/2026-12-29-stage-2-23-acceptance/gerar.cjs --check
openspec validate stage-2-23-acceptance --strict
~~~

Os dois testes Flutter foram selecionados nesta rodada. A suíte completa da rodada anterior não foi recontada. O CSV inicial de 108 escopos permanece uma fotografia anterior à homologação remota. A coluna de estado da matriz incorpora p0.json e não concede aprovação por plataforma.
