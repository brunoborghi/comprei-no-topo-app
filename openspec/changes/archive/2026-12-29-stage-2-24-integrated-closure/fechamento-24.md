# Fechamento operacional · seção 6 · 24/12/2026

**Atualização de escopo em 24/12/2026.** O [aceite gerencial mensal](gerencial-24.md) substitui as exigências anteriores de comprovantes para IRDM11 e PTAX. RDBs e informes por exercício ficam para outra etapa. Os resultados históricos e as restrições fiscais permanecem registrados abaixo.

**Promoção retida.** As verificações abaixo são locais. A execução de controles sintéticos não concede aprovação financeira, fiscal, visual nem operacional. Nenhuma contratação ou implantação foi realizada nesta frente.

## 6.1 e 6.4 · Aplicabilidade e decisão

A [matriz](matriz.md) liga as 76 origens do [inventário](pendencias.md) às condições de retomada. O controle recontou 39 itens de produto, quatro da 23 e 33 de UX. A agenda da 23 inclui três plataformas de interface, três perfis, quatro larguras e dois temas. Conservar as 72 variantes por produto e acrescentar a API produz uma grade inicial de 1.971 escopos.

* Sem sessão, aplicar testes de recusa e de não exposição para dados privados. Um bloqueio de acesso correto não comprova a jornada autenticada.
* Para funções administrativas, exigir recusa ao perfil comum e execução autorizada separada. Avaliar o retorno do administrador ao escopo pessoal.
* Nos fluxos autenticados, cruzar dois titulares, duas sessões, expiração e troca de perfil. O registro API agregado ainda precisa dessas provas identificadas.
* Separar Android e iOS, modelo e dimensões reais no dossiê nativo. Não inferir acessibilidade por simulação de largura em navegador. Associar as correções da [auditoria](auditoria-navegacao.md) a novas provas por variante antes de retirar bloqueios.
* Nenhuma dispensa foi aplicada. Para excluir uma combinação, identificar produto, versão, plataforma, perfil e razão técnica, vincular o contrato que a torna inaplicável, obter decisão registrada e revisar a grade antes da execução. Não simular aprovação de item ausente.

Na pasta desta change, executar os controles seguintes.

```powershell
node ../2026-12-29-stage-2-23-acceptance/gerar.cjs --check
node --test cobertura.test.cjs ../2026-12-29-stage-2-23-acceptance/aceite.test.cjs
node cobertura.cjs
```

O gerador conferiu as fontes. Os 13 testes passaram, incluindo três novos controles da grade. Uma prova sintética válida permanece restrita ao próprio escopo. A ausência de revisão especial impede 08 e 14a. Falha de reversão bloqueia 05. Duplicata e versão divergente são rejeitadas. A execução efetiva sem submissões formais resultou em 1.971 impedidos, nenhum aprovado, código 1 esperado. Registros de laboratório não foram transformados em provas formais. Manter os bloqueios da auditoria em paralelo.

## 6.2 · Operações, tempo e orçamento

Consultar [desempenho](desempenho-api.md), [continuidade](continuidade.md) e [domínios](dominios-api.md). A amostra física de 20 mil terminou em revisão 3, R$ 200 mil e 51 partes descartadas. Não misturar o custo de inicialização dos processos filhos com o ensaio de falha única. As diferenças observadas em tempo e memória não equivalem a redução de cobrança.

| Cenário por instância | Modelo de consumo, sem repetição transacional | Limite da interpretação |
|---|---|---|
| Manutenção desligada | Zero consultas do executor | Demais requisições da aplicação permanecem fora desta conta. |
| Descoberta em regime contínuo | Duas consultas de grupo por rodada. Até quatro manifestos e 16 referências, mais até 16 leituras de pais distintos. | Com 43.200 rodadas hipotéticas em 30 dias, 86.400 consultas e até 1.555.200 documentos ou referências examinados, antes de retomar ou descartar. |
| Transferência ativa | No máximo quatro manifestos por página, 27 avanços por manifesto e 400 documentos regulares por lote. | Até 43.200 documentos de lote por rodada no cenário extremo. Somar verificações da cópia, controle, publicação final, releituras e concorrência. |
| Descarte de 51 partes | Sete rodadas elegíveis para exclusão em grupos de oito, mais uma confirmação vazia para remover o manifesto. | São oito visitas ao mesmo manifesto. Paginação e contenção podem atrasar a próxima visita. |

A hipótese de uma rodada por minuto ignora tempo de processamento, reinícios e escala a zero. Multiplicar pelas instâncias realmente ativas e somar ciclos de inicialização. A projeção de documentos não constitui medição de leituras faturadas. Separar consultas vazias, índices, operações repetidas, armazenamento das cópias em bytes-dia, saída de rede, CPU, memória e custo de manter instâncias. Para cache, medir acertos divididos por consultas elegíveis por adaptador em janela comum. Não extrapolar os ramos forçados de resumo. O custo mensal em moeda permanece impedido até obter telemetria autorizada, região, tabela de preços vigente, franquias e orçamento aprovado. Evitar ativar manutenção remota por esta estimativa.

## 6.3 · Reversão local

Executado no repositório API usando a saída Release padrão.

```powershell
dotnet test tests/CompreiNoTopo.Tests -c Release --no-build --filter 'Rollback|OverrideIsAuditableAndManualRemainsWhenFeedDisabled|ProjectionIsReadOnlyAndReversible|LastMonthPurchaseNeverRepricesPastRights|IndependentSwitchAndReference'
```

Nove testes passaram. O ensaio HTTP de 04 usou repositório simulado e pausa de transações. Nova escrita e remoção retornaram 503, o recibo anterior permaneceu idêntico e restou um único lançamento. Os demais controles cobriram colisões de identidade (09), manutenção do manual (11), reconstrução dos pontos de retorno (14), geração anterior do catálogo (16), desligamento de fundamentos (17), relógios independentes (18), remoção da projeção de risco (21) e saída FIRE sem mutação (22). O tempo de teste não mede o tempo de recuperação do serviço.

Para 05, pausar novas admissões, suspender descarte e manter executor compatível em recover até concluir as operações admitidas. Diante de divergência, isolar o titular e preservar cópia e recibos. Conferir selo, revisão, histórico, posição, perfil e replay antes de reabrir. Não instalar versão antiga que interprete apenas expiresAt durante a janela ancorada em clearedAt. Exigir ensaio com binário anterior, bloqueio de leitores incompatíveis, duas sessões e tempo até a primeira leitura consistente. O [manual da 23](../2026-12-29-stage-2-23-acceptance/reversao.md) continua aplicável por domínio. Os outros domínios e os clientes precisam de evidência própria.

## 6.5 · Limite da validação

Na árvore integrada passaram a compilação e os 265 casos .NET Release, 24 testes Python e 18 testes Node (13 de governança e cinco de contrato). Há testes condicionados a flags de ambiente na suíte principal. Os replays privados foram executados separadamente no emulador. Passaram o verificador Web e a comparação de 75 rotas .NET, 41 operações públicas e 24 rotas Node. Regenerada a matriz da 23 e verificada com --check. Validação estrita das changes 23 e 24 e git diff --check nos três repositórios sem erro. Não arquivar com base nesta rodada.
