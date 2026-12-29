# Change 16 · Catálogo de mercado

Implementação local na API .NET, Flutter e Web. Base da API 5407c46, app f13e7c0 e Web 99404cd com alterações anteriores preservadas. Nenhuma escrita em carteira, Firestore ou servidor de produção. As pendências financeiras da 14 e fiscais da 15 seguem para homologação final.

## Reprodução e referência independente

A [09](../2026-12-29-stage-2-09-market-identity/evidencias.md) introduziu identidade de listagem e rastreabilidade. A consulta numérica anterior limitava a página a 25 no serviço e no transporte Flutter. O cliente percorria até 25 páginas automaticamente. O provedor contava fundos antes de filtrar ETFs. Um nome igual ao símbolo e preço ausente ou abaixo de 2 podia excluir um registro. Erro de origem podia virar lista vazia com zero. As observações anteriores de 410 e 431 FIIs não permitem determinar o universo correto do mercado.

[Instantâneo parametrizado](catalogo-sintetico.json) e [sequência por página](paginas-esperadas.csv). A massa é determinística, sem dados de investidores. Onze páginas de 60 e uma de 43. Na segunda há 60 ETFs. Na terceira, a posição 121 repete o primeiro instrumento e a 122 tem subtipo desconhecido. O oráculo é 703 − 60 − 1 − 1 = 641 FIIs únicos. Todos sem preço. Na página 2, zero itens e continuação. Na página 3, 58 novos. Na página 12, 43 novos e total conhecido. É contagem da amostra, sem extrapolação para o mercado real.

## Contrato

GET /api/v1/market/catalog e alias GET /api/market/catalog com AllowlistedInvestor. Exemplo inicial `?market=fiis&limit=60&page=1`. Na próxima leitura manter mercado, busca, setor e tamanho, incrementar page e enviar cursor igual ao nextCursor recebido. Cada cursor é opaco e reutilizável apenas naquela consulta e página. A autorização permanece independente do cursor.

| Campo | Semântica |
|---|---|
| rawTotal e rawRead | Total anunciado quando disponível e registros já lidos antes da filtragem |
| eligibleTotal | Únicos classificados na revisão completa, nulo enquanto inconclusivo |
| unknownCount | Linhas sem identificação ou classificação segura já observadas |
| totalKnown e totalCount | Clientes novos verificam o booleano. Zero no campo legado pode ser provisório |
| revision e fetchedAt | Identificação da geração local e instante de abertura |
| status e nextCursor | continue permite prosseguir mesmo sem itens. end encerra. interrupted sinaliza falha ou incoerência. expired exige reinício. partial informa recorte |

O consumidor precisa interpretar status antes de hasMore. O servidor interrompe página inteira repetida inclusive reordenada, página com número incorreto, mudança do total declarado, fechamento incompatível, ausência de metadados de continuação ou erro HTTP. Páginas interrompidas não alteram a contagem. A página numérica isolada fora da sequência pode ser consultada como parcial, sem inventar totais anteriores. Limite defensivo de 250 páginas com recorte explícito.

A leitura brasileira usa tipo de origem, subtipo, identificação textual de FII ou ETF e lista conhecida de ETFs. Fundos genéricos sem evidência ou com sinais conflitantes ficam desconhecidos. Sufixo 11 e preço não habilitam a inclusão. Fracionários não entram como nova posição. A comparação usa MarketTrace.Key da 09, com chave de listagem quando falta identidade registrada. Uma cotação ausente permanece nula. Os ativos de mercado não consultam identidade de proprietário, lote, conta ou posição. EUA e cripto continuam como descoberta limitada com presets e busca complementar, sem declarar cobertura integral. O modo todos da nova janela B3 não injeta os presets ilustrativos na contagem brasileira.

## Estratégia, custo e estabilidade

| Ação | Páginas sob demanda implementadas | Índice materializado integral alternativo |
|---|---|---|
| Abrir 703 registros | 1 GET de origem para a primeira página fria de 60 | 12 GETs para construir a primeira geração antes de servir |
| Completar e repetir a mesma consulta | 12 GETs no total e zero novos para páginas em cache | Leitura por fatia após materialização |
| Busca ou setor novo | Série independente iniciada com 1 GET | Filtragem local se os campos necessários estiverem indexados |
| Ordenação | Volume ou capitalização na origem, desempate ordinal por identidade dentro da página congelada | Reordenação global e índices adicionais por critério |
| Atualização | Nova série após expiração. Nenhuma escrita persistente | Reconstrução de todas as páginas e publicação de geração íntegra |

A medição é de chamadas à origem simulada por consulta. Buscador e Radar abertos juntos são duas consultas. Não há serviço adicional ou nova despesa contratada. Não foi medido custo financeiro, tráfego ou p95 real. Cada série serializa leituras por chave. Até 128 entradas de cache, validade de 15 minutos e retenção da última sequência completa por até uma hora, sujeitas a evicção. O cache é compartilhado por usuários **na mesma instância**. Reinício ou balanceamento para outra instância pode expirar a continuação. As páginas já recebidas permanecem congeladas. A origem não fornece aqui um instantâneo transacional entre páginas. Uma alteração de composição com o mesmo total pode escapar à detecção. A contagem se refere às identidades observadas na sequência, sem garantia de completude externa.

## Consumidores e migração

Flutter carrega uma janela por ação para respostas versionadas. O Radar tem busca com espera de 350 ms, proteção contra resposta tardia, recuperação, união por identidade e indicação de recorte. Os filtros de métricas e segmento atuam nos itens carregados. Respostas antigas sem status preservam o percurso legado limitado. A Web guarda cursores por página e permite reiniciar em falha. A consulta Web usa a API .NET autenticada no host já empregado pelo projeto. O servidor Node de prévia não recebe a regra de classificação.

Os dois YAML OpenAPI e as referências de verificação foram atualizados. A captura de runtime permaneceu igual porque o cursor opcional é lido pelo HttpContext e a resposta é dinâmica. A referência de campos percorre schemas nomeados, enquanto a resposta é inline. O inventário de rotas, caminhos físicos, regras de Firestore e aliases não mudaram. A verificação usa o snapshot público anterior build/stage01-public.json, sem nova consulta ao ambiente publicado.

## Verificação e reversão

* CatalogWindowTests usa HTTP sintético e serialização JSON real. Cobertura de 12 páginas, ETF intermediário, lacuna bruta, página 26, duplicata, ausência de preço, total desconhecido, erro, número incorreto, resposta repetida, tentativa posterior, isolamento de filtro, troca de instância e limite. Oito pedidos da mesma página resultaram em uma leitura da origem.
* RollbackKeepsLastAndStableOrder mantém a ordem por identidade no empate. MARKET_CATALOG_MODE=legacy reativa o leitor anterior indicando parcial. MARKET_CATALOG_MODE=last recupera a última sequência íntegra em memória quando disponível. O teste trocou o modo na mesma instância com origem alterada e confirmou igualdade serializada da geração anterior. Em uma implantação com reinício, a memória não sobrevive. Sem cache anterior o modo last inicia nova leitura.
* Flutter cobre continuação sob demanda até 26, descarte da busca antiga, falha e recuperação, abas independentes e o caso antigo de 703 brutos. O primeiro teste novo também contou a inicialização independente do Buscador. O teste foi corrigido para identificar as chamadas do Radar por mercado.
* API em Release com 203 testes aprovados. Um teste anterior de prazo de proventos falhou na primeira execução e passou nas repetições sem alterações. O simulador de reversão foi corrigido para aceitar página 1 implícita. Permanecem avisos anteriores NU1903 de Microsoft.OpenApi e NU1510 de Microsoft.Extensions.Configuration.
* Web com npm run lint, node tools/contract-surface.cjs e 7 testes aprovados. Contratos com 5 testes e comparação de 75 rotas locais .NET, 41 operações da referência pública e 24 rotas Node. Os testes gerais da Web não substituem a conferência visual.

* Flutter com flutter test --no-pub --dart-define=PHASE2_LIMITS=true, 1.494 testes aprovados. flutter analyze --no-pub manteve dois apontamentos informativos anteriores em portfolio_api_datasource.dart e investor_history_replay_test.dart. OpenSpec strict aprovado.

## Pendência 3.4 · Homologação final

Conferir em sessão autenticada com API atualizada, dispositivos e navegador em 360, 390, 1200 e 1440 nos temas claro e escuro. Exercitar página filtrada vazia, recuperação, atualização, busca e limpeza rápida, troca de abas, ausência de preço, navegação de retorno, rotação de instância, setores e filtros. Medir latência e consumo e confrontar amostra real de subtipos desconhecidos. A suíte local não comprova esse aceite. Não houve deploy ou alteração dos aceites das changes 14 e 15.
