## ADDED Requirements

### Requirement: Recuperação de fechamentos e consulta da carteira
A API SHALL conservar fechamentos diários válidos por símbolo, data e moeda no armazenamento compartilhado sem identificar carteiras. O Flutter SHALL apresentar o retorno gerencial disponível na abertura e separar pendências da Visão Geral.

#### Scenario: Reinício com fonte indisponível
- **WHEN** outro processo consolida a carteira após uma gravação bem-sucedida e a fonte de mercado não responde
- **THEN** recuperar os fechamentos persistidos antes da janela de consulta externa e preservar a referência privada
- **AND** converter preços em dólar somente com PTAX aplicável

#### Scenario: Cobertura desigual entre ativos
- **WHEN** um ativo já tem preço mais recente que outro
- **THEN** calcular o corte por ativo, excluir o dia em curso e preservar preços conhecidos
- **AND** restaurar a série persistida inclusive para ativos fora do limite da consulta externa

#### Scenario: Primeira leitura do dia
- **WHEN** há operações confirmadas e o retorno diário está ausente ou defasado na leitura autenticada
- **THEN** manter a leitura disponível e solicitar atualização silenciosa no máximo uma vez por conta e dia de Brasília por instalação
- **AND** manter o TWR diário como padrão sem seletor de método na Visão Geral

#### Scenario: Consulta das pendências
- **WHEN** o investidor abre Pendências pela Carteira ou pelo menu Mais
- **THEN** explicar o impacto, a próxima ação e os ativos ou períodos disponíveis, separando conferência do usuário e atualização das fontes
- **AND** ocultar o conteúdo sensível em modo privado e manter o histórico detalhado fora da Visão Geral

### Requirement: Leitura gerencial por indicador
A API e o Flutter SHALL manter cada indicador utilizável visível com sua qualidade, independentemente da paridade com uma plataforma externa. Estimativas gerenciais SHALL preservar o histórico e os critérios fiscais.

#### Scenario: Avaliação parcial com retorno calculável
- **WHEN** uma posição está sem valor ou um provento ainda precisa de conferência e a série gerencial é válida
- **THEN** exibir a série selecionada, indicar o escopo e oferecer detalhes da avaliação
- **AND** manter ausências distintas de zero e preservar privacidade e bloqueios de integridade

#### Scenario: Atraso na publicação dos índices
- **WHEN** o último CDI está disponível há até sete dias corridos e falta a taxa de um dia útil posterior
- **THEN** identificar a estimativa gerencial e distinguir datas ausentes de produtos afetados
- **AND** manter a série observada do índice sem preenchimento artificial

#### Scenario: Duas fontes de pagamentos ou conversões
- **WHEN** a referência privada corresponde ao titular e ao histórico
- **THEN** comparar pagamentos na janela sem duplicar recebimentos e aplicar somente pares de conversão explícitos e válidos no cenário diário
- **AND** preservar as movimentações originais e o livro oficial

### Requirement: Seleção gerencial e referência privada
A API SHALL preferir o TWR diário em primaryManagement e oferecer Modified Dietz de controle com o mesmo escopo, sem alterar os retornos canônicos.

#### Scenario: Seleção de método por revisão
- **WHEN** a revisão contém dailyTwr
- **THEN** indicar dailyTwr como série gerencial principal e disponibilizar retorno mensal e acumulado de ambos os métodos
- **AND** não trocar de método automaticamente em mês sem exposição ou base válida

#### Scenario: Revisão anterior
- **WHEN** só existe managementScope
- **THEN** indicar o escopo legado sem RDB e omitir a comparação indisponível ou retorná-la nula

#### Scenario: Substituição exclusiva de pagamentos
- **WHEN** titular e histórico até o corte correspondem ao manifesto validado
- **THEN** usar exclusivamente os pagamentos de referência na janela inclusiva e preservar o livro oficial fora dela e nos demais cálculos
- **AND** invalidar o conjunto privado após edição ou exclusão coberta e preservar sua aplicação em lançamentos posteriores

### Requirement: Cotização gerencial diária com RDB
A API SHALL preservar o Modified Dietz existente e oferecer dailyTwr como série opcional da mesma revisão com controle Dietz de escopo idêntico.

#### Scenario: Carteira com marcações diárias
- **WHEN** há histórico diário configurado e movimentos ativos compatíveis
- **THEN** calcular a partir de cota inicial um, incorporar proventos pagos uma vez, emitir cotas por compras e resgatar por vendas
- **AND** identificar método, escopo, origem dos fluxos RDB, estimativas, impedimentos e mês parcial

#### Scenario: Saldos iniciais do Investidor 10
- **WHEN** existe saldo de referência de um RDB importado para o titular, produto e dia
- **THEN** aplicar o saldo apenas no dia indicado sem retroagir ou criar fluxo externo
- **AND** manter a conferência com o Nubank separada do cenário gerencial

#### Scenario: Compatibilidade e lacunas
- **WHEN** não há arquivo diário configurado ou a revisão é anterior à funcionalidade
- **THEN** aceitar ausência de dailyTwr e preservar managementScope sem RDB
- **AND** quando uma série diária contém impedimento de base não encadear o acumulado pela lacuna

### Requirement: Recuperação autônoma de transferências admitidas
A API SHALL retomar transferências admitidas sem depender de nova visita do titular e SHALL preservar titular, revisão, idempotência, cursor e integridade da cópia.

#### Scenario: Encerramento físico e ausência do cliente
- **WHEN** o processo termina após o commit do lote 25 de clearing ou restoring e o cliente não retorna
- **THEN** o executor recupera o progresso persistido, conclui a fase uma única vez e registra os tempos de detecção e conclusão

#### Scenario: Dois executores e um cliente repetem a mesma operação
- **WHEN** dois executores e o cliente tentam avançar o mesmo cursor ou um executor antigo retorna depois de perder a posse
- **THEN** apenas a transição válida é confirmada e o replay não duplica documentos, recibos ou revisões

#### Scenario: Prévia abandonada ou cópia inconsistente
- **WHEN** não existe autorização persistida para iniciar limpeza ou há divergência de titular, selo, revisão ou parte
- **THEN** não se inicia nova exclusão e o estado permanece diagnosticável, com contenção de operações parciais

### Requirement: Janela efetiva de restauração e descarte seguro
O serviço SHALL garantir a janela de recuperação autorizada após a limpeza e impedir descarte concorrente com uso da cópia.

#### Scenario: Vencimento durante limpeza
- **WHEN** o prazo de admissão expira antes de uma limpeza autorizada terminar
- **THEN** ao concluir a limpeza existe uma janela útil integral conforme política aprovada e os dados continuam verificáveis

#### Scenario: Disputa entre expiração e restauração
- **WHEN** restauração e descarte disputam a mesma cópia no limite de validade
- **THEN** somente uma decisão válida prevalece e nenhuma parte necessária à transferência admitida é removida

#### Scenario: Descarte interrompido
- **WHEN** o executor reinicia após remover parte de uma cópia vencida e elegível
- **THEN** retoma a exclusão sem atingir outra conta, confirma ausência de partes órfãs e registra o resultado sem dados financeiros

### Requirement: Visibilidade e reconciliação do livro segmentado
Todos os consumidores SHALL impedir acesso a saldos parciais e validar a publicação completa antes de liberar a revisão.

#### Scenario: Acesso simultâneo durante transferência
- **WHEN** titular, outra conta, cliente legado ou serviço privilegiado consulta ou tenta modificar o livro durante a transferência
- **THEN** nenhuma superfície revela ou publica dados parciais e a outra conta continua isolada

#### Scenario: Recuperação de carteira grande
- **WHEN** a massa de 20.000 compras TEST3 é restaurada após falhas
- **THEN** os 20.000 registros, identificadores, posições, época, projeções e R$ 200.000 são reconciliados sem divergência, com uma única publicação por fase

#### Scenario: Importação interrompida e edição posterior
- **WHEN** uma confirmação de lote se perde e a revisão é alterada por outra sessão
- **THEN** o cliente recupera o recibo quando aplicável e recusa continuação incompatível sem sobrescrever a gravação posterior

### Requirement: Comparação gerencial com cobertura parcial
A leitura de uma revisão autorizada SHALL disponibilizar o recorte mensal calculável quando faltar a taxa geral e houver memória compatível, mantendo a revisão, as exclusões e a qualidade identificáveis.

#### Scenario: Parte dos instrumentos sem preço
- **WHEN** uma competência sem taxa integral contém instrumentos calculáveis e outros com lacunas
- **THEN** a API publica a razão entre a soma dos resultados e a soma das bases elegíveis, a contagem de estimados e os motivos de exclusão, sem projetar o recorte no acumulado ou no resultado fiscal

#### Scenario: Nenhuma base positiva
- **WHEN** a competência não tem instrumento com resultado e base válida
- **THEN** a taxa do recorte fica ausente e a API conserva as exclusões conhecidas

#### Scenario: Revisão anterior e estimativa na abertura
- **WHEN** o titular consulta a revisão anterior disponível de um relatório Modified Dietz mensal com qualidade v1, abertura estimada e fechamento observado
- **THEN** o recorte identifica a revisão selecionada, conta a estimativa de abertura e preserva o resumo persistido e a revisão atual

#### Scenario: Alcance da leitura parcial
- **WHEN** a API responde ao GET da carteira com recorte gerencial
- **THEN** os contadores abrangem somente as séries de instrumentos representadas naquela competência, a resposta é privada e sem cache e as bases do risco, FIRE, exportação e tributos permanecem separadas

#### Scenario: Memória ausente ou série completa
- **WHEN** falta relatório compatível ou todas as competências têm retorno geral
- **THEN** o campo opcional managementComparison fica ausente, sem alterar a leitura normal

#### Scenario: Falha de autorização ou de revisão
- **WHEN** a sessão não está autorizada, a revisão pedida inexiste ou a carteira está em transferência
- **THEN** a leitura gerencial não contorna a recusa da leitura integral

### Requirement: Conferência limitada da transferência autorizada
Antes de publicar a nova revisão a API SHALL confrontar os registros com a cópia verificada na mesma transação e rejeitar excesso, ausência ou divergência de conteúdo.

#### Scenario: Documento posterior ao último identificador
- **WHEN** o livro contém as movimentações esperadas e uma linha adicional após o último ID da cópia
- **THEN** a consulta interna limitada à contagem verificada mais uma detecta o excesso, conserva o bloqueio e impede publicar a revisão

#### Scenario: Contagem igual e conteúdo diferente
- **WHEN** uma movimentação muda sem alterar a contagem
- **THEN** a comparação de conteúdo impede a conclusão e a paginação pública permanece inalterada

### Requirement: Disponibilidade parcial por domínio
A API SHALL conservar itens independentes que passaram nas validações do domínio e explicitar a cobertura incompleta.

#### Scenario: Continuação contraditória do catálogo
- **WHEN** a fonte declara outra página após consumir o total informado
- **THEN** os itens válidos continuam disponíveis em resposta parcial, sem anunciar outra página ou fixar o total inconsistente

#### Scenario: Câmbio não finito no FIRE
- **WHEN** existe um pagamento válido e outro que exige uma conversão com taxa infinita
- **THEN** o pagamento válido permanece no cálculo, o outro é contado como pendência e a cobertura é incompleta

### Requirement: Evidência oficial suficiente por fato
O serviço SHALL admitir uma fonte oficial competente por fato quando a revisão, a identidade e o período forem verificáveis, distinguindo fatos públicos de créditos individuais.

#### Scenario: Informe vigente sem consenso de calendários comerciais
- **WHEN** o evento tem informe vigente do emissor ou administrador, identificação inequívoca, prazo fechado e fechamento válido
- **THEN** a ausência de concordância de agregadores comerciais não impede o cálculo gerencial, permanecendo as verificações de posição, direitos, parcelas e valores

#### Scenario: Documento sem evidência de crédito ou de mês vazio
- **WHEN** o documento comprova apenas o evento anunciado ou falta uma declaração de ausência de distribuição
- **THEN** a API não atesta crédito individual, custo fiscal ou rendimento zero por inferência

#### Scenario: Reimportação com novos IDs locais
- **WHEN** as mesmas negociações com chaves externas estáveis são reimportadas com IDs locais diferentes
- **THEN** a ordem de cálculo por data, prioridade e chave da origem preserva os percentuais e a revisão mensal sem ajuste de tolerância

### Requirement: Conciliação documental de renda fixa doméstica
A API SHALL segregar contratos e rejeitar vínculos monetários incompatíveis na conferência de renda fixa doméstica e Tesouro.

#### Scenario: Dois CDBs da mesma instituição
- **WHEN** um contrato é encerrado e outro tem resgate parcial
- **THEN** os saldos documentais permanecem separados, sem quantidade de custódia imputada ou indicação de imposto mensal a pagar

#### Scenario: Moeda incompatível
- **WHEN** a operação de renda fixa doméstica está em moeda diferente de BRL
- **THEN** a conferência não informa conciliação bem-sucedida ignorando a comparação monetária

### Requirement: Rentabilidade mensal gerencial com escopo reduzido
A API SHALL permitir comparação mensal do subconjunto elegível sem exigir informes por exercício, comprovante individual da fração de IRDM11 ou comprovante cambial quando existir PTAX aplicável.

#### Scenario: RDB com retorno disponível ou lacuna
- **WHEN** uma série RDB ou RDB- com sufixo participa de um mês sem taxa integral
- **THEN** managementComparison conta uma exclusão rdb_deferred por série, sem incluir seu resultado ou capital e sem alterar o relatório original

#### Scenario: Evidência oficial disponível
- **WHEN** há PTAX de venda aplicável à negociação importada em USD ou termos oficiais da fração de IRDM11
- **THEN** a evidência gerencial pode ser usada sem comprovante individual, mantendo a estimativa distinta de custo efetivo ou crédito confirmado e preservando lacunas de preço e de base

#### Scenario: Nenhum instrumento elegível
- **WHEN** o capital elegível do mês é nulo ou inexistente
- **THEN** subsetReturnPct permanece nulo e os motivos são informados sem gerar taxa integral ou acumulada

### Requirement: Série integral gerencial sem RDB
A API SHALL publicar em consolidatedSummary.returns.managementScope uma série independente de escopo portfolio_ex_rdb com managementOnly verdadeiro, ligada à revisão do relatório. Os resultados observados, o recorte parcial anterior e a apuração fiscal permanecem separados.

#### Scenario: Carteira com RDB e instrumentos elegíveis
- **WHEN** o cálculo percorre as competências do relatório
- **THEN** excluir séries RDB e RDB- de todos os fluxos, saldos e rendimentos gerenciais, registrar deferredRdb e contabilizar os demais instrumentos em instruments
- **AND** calcular Modified Dietz sobre as somas e encadear taxas contíguas desde a origem, sem encadear o subconjunto managementComparison

#### Scenario: Evidência mensal incompleta
- **WHEN** há pagamentos conhecidos no livro ou referência de custo válida para estimar a posição sem preço
- **THEN** registrar cada hipótese em estimates, marcar a qualidade estimada e propagar a qualidade acumulada até o final da cadeia
- **AND** manter separado o cenário de pagamentos conhecidos, sem declarar ausência oficial de proventos

#### Scenario: Impedimento material
- **WHEN** falta fluxo, saldo sem estimativa sustentada ou base positiva, o escopo está vazio ou há posição órfã no escopo
- **THEN** registrar blockers e deixar a taxa indisponível sem substituir o instrumento por zero ou excluí-lo para completar o mês
- **AND** não reiniciar o acumulado desde a origem após lacuna

#### Scenario: Janela parcial e benchmark
- **WHEN** a data de corte antecede o último dia do mês
- **THEN** marcar provisional e limitar o horizonte ao corte do relatório
- **AND** expor commonPortfolioPct e commonCdiPct apenas em janelas coincidentes com CDI disponível

#### Scenario: Relatório antigo e reprocessamento
- **WHEN** uma revisão prévia sem managementScope é lida ou uma nova revisão é gravada
- **THEN** aceitar ausência do campo legado e preservar a série da revisão selecionada na persistência e no GET autenticado

#### Scenario: Evolução mensal da carteira com RDB
- **WHEN** há custo mensal e fechamento consolidado ou valor válido das posições ao fim do mês na mesma revisão
- **THEN** a API SHALL preservar o fechamento observado e preencher apenas lacunas com dailyTwr.months[].closingBalanceBrl
- **AND** manter ausentes saldos inválidos sem substituir por capital, interpolação ou zero e preservar os retornos auditados

#### Scenario: Gráfico principal e comparação por período
- **WHEN** o investidor abre a Visão Geral
- **THEN** o Flutter SHALL exibir um único card com toda a largura disponível, abas Evolução Patrimonial e Rentabilidade, filtro de período interno e cards inferiores preservados
- **AND** manter o TWR diário automático e permitir CDI e IPCA no último intervalo comum consecutivo, recompondo as três séries a partir da mesma origem
- **AND** informar o intervalo e impedir que o IPCA de um mês completo represente um mês parcial
