# Estrutura de dados · diagnóstico e proposta

[Sequência](plano.md) · [Mapa técnico e testes](execucao.md)

Este estudo é uma leitura do código, das evidências UX e dos contratos do workspace. Não houve inspeção dos documentos de produção, medição de fatura ou alteração de banco. Um limite encontrado no código é um risco reproduzível com massa controlada. Não demonstra que uma carteira específica já perdeu registros.

## 1. O que existe e onde pode falhar

| Plano | Constatação no checkout | Implicação e decisão |
| --- | --- | --- |
| Cliente autenticado | PortfolioRepositoryImpl.watchPortfolio usa fetchPortfolio quando há datasource API. O fluxo Firestore direto é alternativo. Convidado usa base local. | Medir separadamente. Não somar os dois limites nem projetar que todo usuário vê só 250 lançamentos. Convidado não grava na nuvem automaticamente. |
| Snapshot privado | FirestorePortfolioRepository.GetSnapshotAsync lê em paralelo perfil, assets 500, transactions 5000, customProducts 100, priceAlerts 100, corporateEventOverrides 200 e consolidated/summary. O mapeamento descarta entradas inválidas. | Uma resposta 200 não garante cobertura. O contrato Firestore e o caminho direto usam 150/250 para os primeiros dois conjuntos. Identificar o limite de cada consumidor. Evitar confundir corte com dado inexistente. |
| Escrita e derivação | AddTransactionUseCase grava movimento e ativos antes de salvar o resumo. DeleteTransactionAndReconcileAsync exclui e atualiza posições. O resumo não é escrito nesse batch. GetPortfolioUseCase recompõe quando o resumo está ausente. | Um resumo existente pode estar antigo. Distinguir revisão do livro, revisão calculada e geração das fontes. Uma falha no recálculo não autoriza repetir uma compra. |
| Lotes | API recebe até 1000 registros por requisição. Firestore confirma blocos de 400 e depois grava posições. O resumo é outra gravação. | Separar arquivo, requisição, bloco de persistência e linha. Um timeout pode ocorrer em qualquer fronteira. Progresso baseado em índice de tela não é recibo. |
| Reset | Backup é o snapshot anterior. Remoção itera lotes de 400 até esvaziar cinco coleções. | Acima do limite de leitura, a remoção pode abranger mais dados que a cópia. Restringir antes de liberar um novo reset. Não alterar escopo de alertas ou perfil sem decisão registrada. |
| Dados públicos | FirestoreSharedMarketRepository usa market/shared/snapshots, catalog, corporateEvents e monthlyCloses. O contrato descreve também /market/snapshots, /market/catalog e /market/financials. | Conferir caminhos lógicos, físicos e fontes sem persistência. Nada de mover coleções a partir do nome no YAML. Inventariar limites por documento antes de acrescentar séries diárias. |
| Proventos | Cache de eventos serializa até 250. O motor limita a lista a 500 após calcular os agregados. No Flutter existe alternativa de 60 símbolos em lotes de 12 e cinco anos. | Não fechar o total somando o recorte da tela. Separar paginação, lacuna da fonte e cobertura do direito privado. |
| Fontes oficiais | A rotina existente em .github/workflows/sync-official-market-data.yml aciona sync-official. Há consultas limitadas a 20 usuários e 2000 movimentos no caminho de descoberta do universo. | Confirmar o modo de execução. Cobrir o universo necessário sem varrer todas as carteiras em cada solicitação. Não expor a relação usuário e instrumento. |
| Cache e IA | GeminiAiService considera só parte dos insumos ao selecionar entradas. Serviços de mercado usam memória e dados compartilhados. | Tratar cache de processo como descartável. Reutilizar em nível global somente dados públicos. Validar isolamento com sentinelas sintéticas. |
| Contratos | Rotas de reconcile, edição de valuation e atualização administrativa do catálogo aparecem no serviço sem caminho equivalente no YAML local. | Corrigir a matriz de compatibilidade antes de propor endpoint concorrente. Verificar o OpenAPI da versão publicada, inclusive políticas e aliases. |

## 2. O que consolidar e o que consultar

A API .NET continua como fronteira das regras compartilhadas. A primeira decisão é definir a responsabilidade dos dados. Cada linha descreve um modelo lógico proposto, sem obrigar a criação de uma coleção por linha.

| Informação e chave lógica | Autoridade e retenção | Estratégia de consulta | Quando atualizar |
| --- | --- | --- | --- |
| Movimento privado por proprietário e transactionId | Livro de lançamentos, correções e documentos de origem | Cursor por data econômica e ID. Buscas por período, classe, instrumento e natureza. Leitura integral só para processamento que exige história completa | Mutação confirmada incrementa revisão e sinaliza primeira competência afetada |
| Tentativa por proprietário, tipo e chave | Recibo técnico separado do ID financeiro | Busca pontual antes de repetir. Prazo de consulta maior que janela de repetição acordada | Transição validada pelo servidor, expiração sem permitir reenvio cego |
| Posição e resumo por carteira e revisão | Projeções reconstruíveis do livro e das premissas | Visão Geral consulta resumo e série da janela. Meus Ativos usa páginas de posições. Raio-X busca dados privados de um instrumento e dados públicos separados | Mudança de livro, override, evento, preço ou método. Não reescrever movimentos por oscilação de mercado |
| Produto privado, instituição, contrato e vencimento | Cadastro confirmado pelo usuário, parâmetros com vigência | Pontual por produto. Lotes e títulos do mesmo emissor separados | Edição válida, novo saldo manual ou vencimento |
| Emissor, instrumento, listagem e alias temporal | Cadastro público versionado com fonte | Resolver ticker na praça e data antes de unir. Reusar dados contábeis por emissor e cotação por instrumento | Troca de ticker, classe, deslistagem ou retificação |
| Preço e série por instrumento, sessão, frequência e ajuste | Fechamento e intradiário com origens distintas | Cotação recente em lote sob demanda. Histórico diário ou mensal em janelas delimitadas. Avaliar partições por período pelo tamanho medido | Fechamento, correção e evento de capital. Não sobrescrever preço bruto com preço ajustado |
| Evento público por instrumento, tipo, parcela e ID de origem | Histórico de revisões e relação de equivalência entre fontes | Buscar uma vez por instrumento e janela. Em ambiguidade manter candidatos separados | Anúncio, retificação, cancelamento e alteração de pagamento |
| Direito por carteira, evento e parcela | Projeção privada da quantidade na data de direito e vínculo ao lançamento | Agregar por mês, situação e moeda quando a consulta for recorrente. Pagar o custo de detalhar só ao abrir | Alteração retroativa de posição, evento, imposto ou FX |
| Demonstração financeira por emissor, período, escopo e versão | Publicação identificável e fórmula versionada | Comparador consulta bloco de métricas solicitadas. Série de DRE só no detalhe | Nova publicação, retificação ou mudança de metodologia |
| Macro por série, competência e versão publicada | Observação ou expectativa. Focus inclui semana de coleta, indicador e ano-alvo | Janela e frequência explícitas. Distinguir taxa diária, anual e índice acumulado | Calendário da fonte e revisões. Nunca inferir publicação pelo horário de download |
| Notícia e agenda | Item público com ID, URL quando existir e atualização | Cursor de publicação ou ocorrência. Interseção com lista privada na consulta | Atualização da fonte ou da janela. Não gravar cópia personalizada em cache público |
| Metas, notas, alertas e preferências | Propriedade privada com versão por conjunto | Leitura pontual. Não carregar todo o livro ao alterar tema | Edição com precondição e confirmação. Não usar memória local como autoridade entre dispositivos |
| IR e relatórios | Fatos fiscais e informes privados. Resultado derivado por exercício, revisão e regra | Fechamento histórico em data de corte. Gerar exportação integral da mesma revisão | Correção de livro, informe, regime ou regra aprovada |
| Risco e FIRE | Séries verificadas, parâmetros e cenário local | Pré-calcular retornos básicos reaproveitáveis. Avaliar matriz e simulação sob demanda. Sem persistência automática de hipóteses | Revisão das séries ou alteração explícita de cenário |

## 3. Contratos propostos para discussão na 01

Exemplos ilustrativos de semântica. Adaptar ao modelo efetivo antes de alterar o OpenAPI. Preservar clientes atuais, adicionar campos opcionais primeiro e versionar incompatibilidades. Não tornar a presença do novo envelope condição de funcionamento de um cliente antigo.

```json
{
  "ledgerRevision": 42,
  "projectionRevision": 41,
  "projectionState": "pending",
  "coverage": {
    "state": "partial",
    "reason": "source_timeout",
    "requestedFrom": "2025-01-01",
    "through": "2025-11-30"
  },
  "page": {"returned": 50, "eligibleTotal": null, "hasMore": true, "nextCursor": "synthetic-page-2"}
}
```

Página com continuidade não significa fonte incompleta. Um total integral pode coexistir com página parcial. Uma consulta sem continuação não prova completude se a origem falhou. Ausência de um campo legado significa desconhecido. O servidor valida proprietário e permissão independentemente do cursor.

```json
{
  "instrumentId": "SYN-01",
  "metric": "sessionChange",
  "value": 0,
  "unit": "percent",
  "nature": "observed",
  "source": "synthetic-fixture",
  "observedAt": "2025-10-03T17:00:00-03:00",
  "fetchedAt": "2025-10-03T20:12:00Z",
  "revision": "r2",
  "availability": "available"
}
```

Separar natureza (observação, cálculo, estimativa, referência), disponibilidade (disponível, ausente, não aplicável, falha), vigência e cobertura. Um dado vencido pode continuar sendo uma observação válida na data histórica. Em cálculo guardar versão da fórmula e IDs das entradas. Definir escala de preço, quantidade, moeda, FX, percentual e pontos percentuais. Não usar zero ou taxa unitária como sentinela. Registrar timezone da sessão e manter data civil quando inexiste horário.

### Fluxo de escrita

1. Resolver proprietário autenticado e intenção antes de validar chave e revisão. Gerar tentativa no cliente antes de transmitir. Mesmo valor com outra intenção não é duplicidade técnica.
2. Associar mutação e recibo de forma recuperável. Se a resposta for perdida, consultar o estado da tentativa. Um resultado confirmado pode ter projeção pendente. Distinguir esse caso de rejeição e de estado indeterminado.
3. Ler o livro completo em blocos, capturar revisão inicial e conferir no fim. Não inferir consistência entre coleções a partir de leituras paralelas. Se houver concorrência descartar o cálculo obsoleto e reagendar com limite.
4. Construir nova geração fora da leitura ativa. Validar contagens, totais, cobertura, identidade e custo. Publicar com precondição na revisão. Não impor transação única a volume ilimitado.
5. Em exclusão ou correção retroativa invalidar posição, direitos, histórico, IR e indicadores desde a primeira data afetada. Comparar reconstrução completa com incremental. Não modificar o livro quando a diferença é de provedor.

### Critérios de consulta e custo

- Preferir leitura direta para chave única ou detalhe eventual. Materializar quando o mesmo agregado for lido repetidamente, houver invalidação determinística e a economia medida superar reprocessamento, gravações e armazenamento. Se o filtro não for representado pelo agregado, consultar a fonte adequada.
- Medir por jornada o número de chamadas do cliente, fan-out por provedor, documentos e bytes lidos e gravados, duração do cálculo, volume transferido, latência fria e quente, acertos, expiração e falhas. Registrar número de execuções e distribuição, sem afirmar p95 com uma única medição.
- Comparar em 0, 250, 500, 501, 2000, 5000, 5001 e 20000 transações. Incluir baixa e alta diversidade de ativos. Medir abertura de resumo, detalhe, mudança de filtro, primeiro registro, recálculo, exportação e restauração. Registrar medição local separada de consumo faturado.
- Começar por índices comprovados pelo padrão de consulta. Candidatos lógicos são data e ID por carteira, instrumento mais data e ID, situação mais competência e chave estável de catálogo. Não criar índices para todo cruzamento. Testar tamanho máximo de documento e custo de regravar mapas extensos antes de particionar.
- Para dados públicos usar memória como primeira camada descartável, Firestore compartilhado como última versão validada e consulta externa limitada quando necessário. Agrupar requisições simultâneas iguais, diferenciar resultado vazio confirmado de erro transitório, limitar retentativas e observar cancelamento. Não atualizar o horário econômico ao servir cache.
- Não assumir que fonte gratuita ou infraestrutura existente gera custo marginal zero. Projetar leituras, gravações, armazenamento, tráfego e execução mensal com volumes observados. Se a cota, permissão de uso ou despesa não estiver clara, apresentar alternativas e obter aprovação antes de elevar capacidade ou frequência.

## 4. Referência finbr

O [README do finbr](https://github.com/renanmoretto/finbr) documenta módulos Python reutilizados pela CLI, saídas estruturadas e consultas a séries brasileiras. A inspiração aqui é separar obtenção e apresentação e tornar a conferência repetível.

| Referência | Aplicação proposta na API .NET | Limite |
| --- | --- | --- |
| [Cache de SGS e COTAHIST](https://github.com/renanmoretto/finbr#cache) | Cache observável por série, período e versão. Comparar consulta normal e atualização controlada | Cache de disco de ferramenta local não é armazenamento durável da API |
| [Macro e metadados](https://github.com/renanmoretto/finbr#macro) | Dicionário de frequência, unidade, origem e vigência. Conferir fator acumulado contra os pontos | Taxas em bases diferentes não são intercambiáveis |
| [Dados de pregão](https://github.com/renanmoretto/finbr#b3) | Comparar uma amostra diária com o fechamento mensal derivado do mesmo mês. Verificar classe, praça, ajuste e calendário | COTAHIST não resolve por si só retorno total, direitos privados ou tributação |
| [Biblioteca e interface](https://github.com/renanmoretto/finbr) | Adaptadores de fonte e serviços de consulta tipados reutilizados pela API e pelas rotinas existentes. Resultados determinísticos em JSON e CSV | Sem biblioteca nova no runtime, agente com acesso à carteira ou coletor Python em produção |

**Prova de comparação prevista na 10.** Identificar uma versão do finbr e a origem primária efetivamente usada. Usar somente símbolos e dados públicos em janela fechada. Congelar exemplos de CDI diário e anual, IPCA mensal, pregão e feriado, duas classes de ação, FII e uma retificação quando disponível. Registrar versão, data consultada, unidades, ajustes e divergências por ponto. Separar diferença de calendário, escala, publicação, atraso e revisão. Se ambos consumirem a mesma fonte, a comparação verifica transformação e transporte, sem constituir confirmação independente. A consulta ao projeto nesta etapa foi documental. Não foram executadas comparações numéricas.

**Regras fiscais.** Iniciar pelo [portal de tabelas da Receita Federal](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/tabelas/2026) e localizar as orientações e atos aplicáveis a cada exercício antes de homologar. O exemplo de 2026 não fixa regras para outros anos. O finbr não é fonte normativa. Não houve nova validação tributária neste planejamento.
