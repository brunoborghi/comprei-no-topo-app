# Registro de execução da change 24

**Atualização de escopo em 24/12/2026.** O [aceite gerencial mensal](gerencial-24.md) substitui as exigências anteriores de comprovantes para IRDM11 e PTAX. RDBs e informes por exercício ficam para outra etapa. Os resultados históricos e as restrições fiscais permanecem registrados abaixo.

[Auditoria de navegação autenticada](auditoria-navegacao.md) · diagnóstico da versão publicada. Os dois bloqueios de privacidade foram corrigidos e reavaliados na build local. Ver [execução da recuperação](recuperacao-visual.md). Não constitui aceite financeiro ou integral da change.

**Estado inicial em 24/12/2026 · proposta, sem execução.** Os testes citados no [desenho](design.md) pertencem à change 23. O [inventário](pendencias.md) é a referência inicial.

## Como registrar

Acrescentar uma linha por origem e variante. Vincular múltiplas origens quando a mesma evidência resolver mais de uma. Guardar capturas, métricas e relatórios anonimizados por rodada em arquivos separados. Não versionar credenciais, carteiras, informes nem logs pessoais.

| Data e versão | Origem e tarefa 24 | Produto, plataforma e variante | Massa e oráculo | Esperado e tolerância | Observado e evidência | Estado, responsável e próxima ação |
|---|---|---|---|---|---|---|

Usar Impedido, Executado, Bloqueado ou Aprovado conforme [protocolo da 23](../2026-12-29-stage-2-23-acceptance/evidencias.md). Manter entradas ainda sem ensaio como não executadas. Registrar rejeição, ausência ou aprovação de despesa separadamente. Para cada incidente, anexar reprodução, causa, correção, regressão e retorno seguro. Guardar resultado da execução de aceite.cjs com os escopos fornecidos e confrontar com a lista integral de escopos aplicáveis.

## Passagem entre chats

Registrar ao fim de cada rodada a última tarefa concluída, os arquivos alterados, os comandos realmente executados, os bloqueios com evidência faltante, a primeira tarefa retomável e se existe transferência ativa que exige contenção.

## Rodada local de 24/12/2026 · candidata de trabalho da API

[Decisão por escopo](matriz.md) · [Retomada](continuidade.md) · [Operação](operacao-api.md) · [Comparação gerencial](guardrails-api.md)

| Data e versão | Origem e tarefa 24 | Produto, plataforma e variante | Massa e oráculo | Esperado e tolerância | Observado e evidência | Estado, responsável e próxima ação |
|---|---|---|---|---|---|---|
| 24/12 · 24 local | 05 · 1–2 | API Release e emulador nomeado | 401, 850, 5.001 e 20.000 compras | Zero diferenças por ID e uma revisão por fase | Quatro de quatro em cada rodada. Host encerrado nos cursores 24/25/50/51 nas duas fases de 20 mil. R$ 200.000, revisão 3, 51 partes removidas. | Executado · API. Medir pico e orçamento no alvo. |
| 24/12 · 24 local | 05 · 2.2, 2.4–5 | API e relógio controlado | 850 compras e cópia mínima v1 | Nunca apagar durante uso ou iniciar preparação | Concorrência, prazo após limpeza, política alterada, selo, órfão, legado e reinício exercitados. | Executado · API. Validar política do ambiente. |
| 24/12 · 24 local | 01–08 · 3 | API HTTP e emulador | 800/850, replay e edição posterior | Sem duplicação | 851 compras após edição. Recibo mantido. Ver operação. | Executado · API. Pendências de plataforma na matriz. |
| 24/12 · 24 local | 14 · 4.2 | API gerencial | Bases 100 e 300 com terceiro instrumento excluído | 2,5% parcial e sem taxa quando nenhum elegível | Confirmado em teste. Nenhuma taxa fiscal derivada. | Executado · API. Interface em frente separada e revisão financeira reservada. |

A suíte Release com filtro FullyQualifiedName!~PortfolioBackupTests, TEST_BACKUP=1 e RECOVERY_24=1 em 18585 passou em 246/246 casos em 17 s. Testes condicionados a outras flags podem retornar sem executar integração. Os conjuntos direcionados se sobrepõem. Não somar como cobertura independente. A rodada física de BackupAndRecovery passou em 4/4, duração da suíte 2 min 55 s. Rodada de retomada pelo executor sem filhos em 18586 passou em 4/4, 3 min 14 s. Sem autorização nem contratação de serviço novo.

Incidentes de laboratório. O primeiro emulador não respondeu no contexto restrito. Repetição em loopback acessível. Uma tentativa concorrente de semeadura sofreu timeout e foi repetida em instância isolada. O primeiro digest de política usou inteiro de 32 bits, rejeitado pela codificação canônica. Corrigido para 64 bits e repetidas as massas. Sob contenção o emulador pode abortar as transações concorrentes. O teste aguarda ambas, exige cópia intacta se nenhuma venceu e comprova a remoção pelo ciclo seguinte. Nenhum desses ensaios autoriza liberar a trava manualmente.

Verificações finais da API e da especificação. OpenSpec estrito válido para 23 e 24, gerador da 23 consistente, dez testes do avaliador aprovados, verificador Web tools/contract-surface.cjs e git diff --check nos três repositórios sem erros. O controle de cobertura da 24 sem arquivo de provas identificou 76 origens e 1.971 escopos impedidos conforme a grade conservadora da matriz. Não há aprovação integral.

## Segunda rodada de 24/12/2026 · API, seções 3 e 4

| Origem | Escopo e massa | Resultado observado | Estado e próxima ação |
|---|---|---|---|
| 01, 02, 05 · 3.1 | [Conferência final e benchmark](desempenho-api.md) | Recuperação integral em 17,633 s na referência instrumentada e 2,633 s e 2,856 s na candidata. Testes rejeitaram documento extra, faltante e alterado na publicação. | Executado localmente. Pico de processo 3,7% acima de A na primeira B. Repetir no alvo. |
| 03–08 · 3.2–3.5 | [Operação](operacao-api.md) | 53/53. Kestrel perdeu resposta em 800/850, retomou sem duplicar. Cache privado no CSV. Prévia cancelada não persistiu. | Executado na API. Faltam os clientes, regras reais e validações externas. |
| 09–14e · 4.1–4.2 | [Guardrails](guardrails-api.md) e [cruzamento](desempenho-api.md) | 60/60 direcionados. Recorte HTTP em revisões diferentes, 10% e −5%. Quatro de quatro cruzamentos de backup, extrato, projeção e CSV em memória. | Executado localmente. Não autoriza a divulgação de taxa integral nem aceite fiscal. |
| 16–22 · 4.3–4.4 | [Domínios](dominios-api.md) | 55/55 em duas rodadas. Continuação contraditória perde o total e preserva itens. Câmbio infinito exclui apenas a parcela afetada. | Executado localmente. Conferir fontes e reversão independente. |

Suíte principal Release com TEST_BACKUP=1 e RECOVERY_24=1 em 18585 e filtro FullyQualifiedName!~PortfolioBackupTests, 253/253 em 19 s. As quatro massas de BackupAndRecovery com CROSS_24 e BENCH_24 passaram em execução separada. As contagens direcionadas se sobrepõem e testes de integração com flags não habilitadas podem retornar sem exercitar o ambiente. Além da falha injetada da transferência e do corte de rede da importação, repetimos [a regressão física da massa de 20 mil](desempenho-api.md) após a otimização. Os oito cortes confirmaram os cursores persistidos. Restauração em 15,072 s incluindo reinícios. Nenhum deploy, dado de carteira real ou alteração de frontend.

## Rodada reservada de 24/12/2026 · seções 5 e 6

Os números a seguir são agregados. O livro, taxas de retorno individuais, extratos, logs e bases de comparação permaneceram nos diretórios privados locais. Não houve alteração de frontend nem publicação.

| Origem | Observado | Decisão |
|---|---|---|
| 14 e 14a–e · 5.1 | [K](referencia-k-24.md) reproduzida com 1.682 movimentos e 1.259 pagamentos. 980 compatíveis em bruto e líquido e 279 pendentes. | Executado. Vetor idêntico, nenhuma tolerância ajustada. Não encerrar a aprovação financeira. |
| 14b–e · 5.2 | [Fonte oficial única](fonte-oficial.md), [manifesto](manifesto-oficial.json) e [comparação decimal por janela](resultado-k-24.json). 953/2.760 pontos de instrumentos e 104/473 de classes. Recorte parcial em 79/82 competências. | Executado parcialmente. Permanecem 81 primeiras lacunas de proventos e uma de fechamento. Três baixas coincidiram em bruto por grupo, uma fora do extrato, nenhuma com composição integral por lote. |
| 08 e 15 · 5.3 | [25 casos fiscais](fiscal-24.md). Contenção de moeda divergente, separação de CDBs, controle de cópia e CSV. | Impedido o aceite. Extrato de movimentações de RDB não substitui informes fiscais anuais. |
| 23 · 6.1–6.5 | [Controles e reversão](fechamento-24.md). Nove testes de retorno seguro e 13 de governança. Matriz da 23 regenerada e consistente. Sem submissões de aceite formal, 1.971 escopos impedidos e nenhuma dispensa presumida. | Executado o controle. Pendentes homologação nas interfaces, telemetria faturada e reversão entre versões. |

Incidente de precisão reproduzido em duas de seis datas sintéticas antes da correção. O desempate de fluxos importados agora usa a chave externa antes do ID local. Seis casos aprovados depois da correção, duas importações finais da mesma candidata com relatório e revisão idênticos. O resultado não autoriza alterar o livro fiscal, imputar um mês sem distribuição ou liberar pagamentos em revisão.

## Publicação da API · 24/12/2026

[Reconciliação e releitura em produção](producao-api-24.md). PR 23 integrado, cinco arquivos de mercado instalados na revisão 00032-led com 100% do tráfego. Escala a zero preservada, recover ativo enquanto a API executa e descarte desligado. Login regional concluído. Sem mudança de interface, IAM ou Firebase.

Aceite técnico da comparação mensal parcial em produção. 79 de 82 meses com taxa, 77 com estimativa. Abril a junho de 2020 indisponíveis. Zero meses integrais e percentual total ausente após reconciliação. Pendentes cobertura de proventos e base de desdobramentos, aceite financeiro integral e verificação visual.

## Cenário gerencial sem RDB

[Ensaio integral5 e integral6](integral-gerencial-24.md). 281 testes Release aprovados, 18 testes Node de contratos e aceite, verificação de contratos, validações estritas 23 e 24, gerador da matriz 23 em modo de conferência e git diff --check nos três repositórios sem erros. Nenhuma publicação ou alteração no frontend nesta rodada.

[PR 24 e deploy 00033-h6n](producao-api-24.md) confirmados. A publicação é independente do recálculo da carteira. Sem alteração de frontend.

[Investigação da revisão 8](investigacao-r8.md). Reprodução de 82 taxas TWR, sensibilidades de fluxo, preço, evento e proventos. Fontes atualizadas até 23/12 em simulação privada, sem publicação.

[Publicação e reconciliação do PR 26](publicacao-twr-26.md). Projeção 8 conferida no GET atual, GET por revisão e Firestore. 1.682 movimentações intactas, 1.091 de RDB. Ambos os métodos encadeados em 82 competências. Dezembro provisório.

[TWR gerencial principal](twr-principal-24.md). Revisão posterior ao ensaio inicial com 119.711 observações, integração local por titular, 310 testes Release e auditoria dos dois encadeamentos. Sem alteração em produção.

[TWR diário local e RDB](twr-diario-24.md). Replay de 82 competências com Dietz de controle e referência do Investidor 10. A validação de produção abaixo permanece referente à série anterior.

[Validação de produção antes da limpeza](producao-api-24.md). Confirmadas 82 taxas e 82 acumulados estimados sem RDB, com 80 meses de CDI comum. A [validação após as quatro exclusões](producao-api-24.md) confirmou novamente 82 taxas e acumulados, 2.590 pares incluídos e 170 pares RDB adiados, sem divergências no histórico restante.

[Interface Flutter do TWR diário e Dietz](interface-twr-24.md). Evidência de apresentação com fixtures e sem publicação desta frente.
