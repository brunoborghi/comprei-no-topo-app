# Change 23 · Recuperação segmentada · 24/12/2026

[Voltar à matriz](matriz.md) · [Medições extraídas dos testes](segmentos.log.txt) · [Linha de base anterior](rodada-p0.md)

**Aceite técnico local da 05 para 20.000 movimentações.** Publicação retida até medir o ambiente alvo. O cenário substitui o bloqueio preventivo por tamanho observado na primeira rodada. A massa específica de recuperação usa 20.000 compras TEST3 de R$ 10 em 01/01/2025. Não confundir com o cenário legado de leitura de R$ 200.990. Sem conta real, deploy ou nova infraestrutura.

## Evidência de integridade

| Compras | Lotes de dados por fase | Total observado | Revisão final | Interrupção durante as duas fases na segunda execução |
|---:|---:|---:|---:|---|
| 401 | 2 | R$ 4.010 | 3 | Não |
| 850 | 3 | R$ 8.500 | 3 | Não |
| 5.001 | 13 | R$ 50.010 | 3 | Lote 3 |
| 20.000 | 51 | R$ 200.000 | 3 | Lote 25 |

O ensaio introduziu falha após os primeiros 400 documentos da cópia em todos os tamanhos. Para 20 mil houve duas execuções. Na primeira a limpeza e a restauração transcorreram sem interrupção adicional. Na segunda, cada fase parou após 10.000 movimentos. Uma nova instância de repositório retomou a partir do cursor persistido. A injeção de IOException simula falha após commit. Não houve encerramento físico do processo.

As consultas da API durante a transferência foram recusadas, inclusive após o reinício do repositório. A revisão incorreta foi rejeitada. A restauração com outro titular e a presença de escrita posterior foram recusadas. Houve nova chamada após conclusão. A revisão avançou de 1 para 2 e 3 sem duplicação. A comparação ordenada por identificador confrontou todos os registros de domínio antes e depois. Também foram conferidos quantidade, investido, época de importação, histórico, metas, produto personalizado, substituição de evento, perfil, alerta e marcador da outra conta. A trava foi removida ao final. O cenário HTTP e CSV segue com duas compras. Os 20 mil foram verificados na camada de persistência .NET.

## Protocolo e compatibilidade

1. A prévia aplica o mesmo particionamento da escrita, até 128 partes com no máximo 400 registros e soma de até 600.000 bytes canônicos dos itens por parte. O limite antigo de 6.000.000 bytes agregados saiu. O teto de partes limita o trabalho total sem garantir suporte a qualquer forma de documento. Dados não representáveis impedem a operação.
2. Após conferir a cópia, titular, prazo e revisão, a mesma transação inicia a fase no manifesto e grava transfer, phase, cursor e transferSeal em consolidated/revision. Os estados externos seguem preparing → clearing → cleared → restoring → restored. O progresso do manifesto continua representando a cópia. O cursor interno controla a fase.
3. A cada lote, a transação confere revisão, operação, integridade e posição. Valida o conteúdo antes de excluir e exige ausência antes de criar. A gravação do cursor acompanha as mutações. As coleções são atualizadas no lugar. A visibilidade depende dos leitores respeitarem a trava. A API, a descoberta das séries oficiais e as regras das quatro coleções diretamente acessíveis foram ajustadas.
4. A conclusão confere o livro observado antes de publicar resumo, histórico, revisão e estado final na mesma transação. O acesso é temporariamente indisponível durante a transferência. Não há troca de geração em coleção paralela.
5. Após timeout o Flutter consulta o status. Se identificador, revisão e fase coincidirem, reenvia uma vez o mesmo comando. Não repete em cancelamento explícito ou revisão incompatível. Um POST de reset retomado pode retornar ResetStatus. O fluxo original continua retornando a cópia quando concluído diretamente.

## Desempenho e consumo local

| Observação para 20.000 | Execução A | Execução B |
|---|---:|---:|
| Leitura com reset desativado, média de 2 | 10.092,5 ms | 10.201 ms |
| Leitura com reset ativado, média de 2 | 10.190 ms | 11.009,5 ms |
| Limpeza após interrupção da preparação | 33.392 ms | 23.435 ms |
| Restauração completa | 11.951,46 ms | 12.354 ms |
| Apenas chamada de retomada da restauração | Não aplicável | 11.210,92 ms |

Ordem de medição da prévia em cada rodada foi desligada, ligada, ligada e desligada. Médias conjuntas de 10.146,75 e 10.599,75 ms. Diferença de 453 ms ou 4,46%. Quatro leituras por modo são insuficientes para p95 ou atribuição causal. A prévia adiciona serialização local, sem nova consulta própria. A limpeza A inclui releitura pelo caso de uso. A B parte da base já lida e inclui falha, verificações e retomada direta. Não comparar como aceleração. O cronômetro de ambas começa após a preparação parcial. A duração B de restauração inclui a interrupção e os controles intermediários. O teste completo dos cinco casos levou 2,53 e 2,40 minutos.

A cópia medida em B tinha 7.764.990 bytes canônicos em 51 partes. O processo .NET registrou 1.639.684.496 bytes alocados durante a limpeza e 1.126.654.056 durante a recuperação, via GC.GetTotalAllocatedBytes. São alocações cumulativas do processo de testes, incluindo instrumentação e verificações. Não medem heap vivo, pico de RAM, tráfego ou consumo do processo Java.

Modelo lógico por fase para esta massa, sem contar retries, preparação e publicação final. O bloco de dados contém 20.003 documentos regulares, incluindo posição, produto e evento. Há 51 transações de dados com até 400 mutações e uma atualização de cursor cada. São 20.054 escritas ou exclusões por fase, mais as escritas de admissão e publicação. Os lotes consultam 20.003 alvos e dois controles por lote, totalizando 20.105 consultas pontuais de documentos por fase antes de retries. A preparação tem partes e manifesto próprios. Conferências completas, leitura de projeções e retomadas somam trabalho adicional. A cópia é verificada novamente na retomada. Não converter esses valores em fatura. A memória ainda cresce com a carteira por causa das materializações do livro e da cópia. Medir pico de memória, limites de tempo, índices e custo cobrados antes de promover.

## Operação, reversão e pendências

- Publicar primeiro regras e leitores compatíveis com a trava. Confirmar que todos os consumidores diretos e serviços privilegiados a respeitam. Manter reset desligado até validar no banco nomeado alvo. A regra Web foi carregada no emulador e recusou leitura anônima com 403. Falta repetir com proprietário autenticado antes, durante e depois.
- Em falha consultar GET /api/v1/portfolio/reset/{id}. Em clearing reapresentar ZERAR pelo POST original com a mesma chave e revisão inicial. Em restoring reapresentar RESTAURAR na rota de recuperação. Preservar manifesto e partes. Não editar cursor, suprimir trava ou publicar binário antigo durante transferência. Diante de divergência manter contenção e investigar em cópia isolada.
- O prazo impede iniciar novas operações vencidas. Transferências já admitidas podem concluir após o prazo. O descarte deve excluir transferências ativas. Uma cópia que termine a limpeza após vencer não dá nova janela de restauração. Validar retenção e recuperação operacional nessa fronteira antes de habilitar. Não existe trabalhador automático para retomar após abandono do aplicativo.
- A próxima medição deve isolar alocações por requisição e testar concorrência, processo encerrado, indisponibilidade prolongada, latência e índices reais. Ainda não há aceite remoto nem aprovação de despesa.

## Reprodução

Usar o protocolo de [ambiente local](rodada-p0.md) com Firestore Emulator 1.19.8 vazio em 127.0.0.1:18585, banco acceptance-p0, TEST_BACKUP=1 e ACCEPTANCE_BACKUP apontando para a pasta build do app. Executar em Release com logger detalhado e filtro FullyQualifiedName~BackupAndRecovery|FullyQualifiedName~ResetHttpRecovery. Manter INTERRUPT_23 desligada para A e definir 1 para B. As linhas PREVIEW23 mostram retenção em dias e ms. RESET23 e FULL23 incluem alocações em B, RESTORE23 mede apenas a última chamada. COPY23 registra tamanho, partes e bytes. STOP23 indica fase e lote. VERIFIED23 registra tamanho, revisão e total.

Dois ensaios 5/5 no emulador. Suíte Release 246/246 com condicionais e seleção dirigida de 34/34. Flutter 30/30 em stage23_acceptance_test e onda2_portfolio_api_reset_and_admin_test com ACCEPTANCE_BACKUP e ACCEPTANCE_23 ativadas. Web 18/18 e TypeScript. Contratos 5/5, 75 rotas .NET, 41 operações públicas congeladas, 24 Node. Captura runtime preservada. Os campos opcionais da revisão, o enum do manifesto e a descrição do POST foram atualizados nos contratos e referências derivadas. Persistem os alertas NU1903 e NU1510.
