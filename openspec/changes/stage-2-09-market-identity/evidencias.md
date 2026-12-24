# 09 · Entrega local e limites

Base API 5407c46, Flutter f13e7c0 e Web 99404cd com alterações anteriores preservadas. [Oráculo](oraculo.md) · [Dicionário](dicionario.md) · [Aliases](aliases.csv) · [Relatório de ambiguidades](ambiguidades.csv).

## Implementação

A busca em MarketProxyService usava DisplayTicker em atribuições, TryAdd e deduplicação do catálogo global. A troca para MarketTrace.Key resolve primeiro a identidade registrada e conserva as demais listagens por praça, moeda, tipo, classe e símbolo de origem. Os campos originais permanecem. O protótipo Node continua legado. A extensão está no produtor .NET e nos leitores Flutter e React.

A busca devolve linhas separadas quando há candidatos de praças diferentes. No Flutter a união das páginas usa listingKey, o comparador não escolhe entre homônimos e a hidratação por ticker ignora colisões conhecidas. O perfil continua legado e seus dados não recebem a procedência do catálogo. No React, linhas usam chave de listagem, a leitura de preço e variação aceita zero e ignora preço vencido ou ilustrativo como atual.

## Dependências

01 atualiza os dois OpenAPI manuais, campos e referências. Sem rota, autorização ou schema de entrada novo. A captura de runtime mantém 72 rotas locais, 41 operações na captura pública anterior e 24 rotas Node. 02 mantém a cobertura parcial explícita. 03 não expõe titular ou produto privado no catálogo. 04 a 06 não recebem comandos de migração, reimportação ou recálculo. 07 não altera cache de proventos ou publica correção. 08 não transforma referência de mercado em saldo fiscal. As pendências anteriores continuam abertas.

## Ensaios

* MarketIdentityTests.HistoryUsesEffectiveAliasAndVenue verifica a fronteira da troca de código, ON e PN e duas praças. LegacyReadAndRollbackKeepCollisionReport compara PETR3 e PETR4 e alterna a leitura exata e legada em memória. AB exato identifica PN, AB legado encontra A-B e AB e recusa vinculação. A auditoria sintética conserva dois conjuntos em quarentena. Mesmo emissor não iguala contratos ou lotes.
* JsonKeepsStatesAndPrecision verifica ida e volta JSON, valor 1,234567, zero e vencimento no instante limite. A série é associada pelo ID na data, sem mover documentos históricos. Os testes Dart market_identity_test.dart e Node market-reading.test.mjs cobrem os quatro estados, compatibilidade e tratamento de ausência.
* dotnet build CompreiNoTopo.sln -c Release --no-restore passou com NU1510 e NU1903 preexistentes. dotnet test CompreiNoTopo.sln -c Release --no-build passou 132/132.
* flutter analyze --no-pub sem apontamentos após corrigir chaves. flutter test --no-pub --dart-define=PHASE2_LIMITS=true passou 1471/1471.
* Web npm run lint passou. node --test tools/market-reading.test.mjs tools/portfolio-coverage.test.mjs tools/private-insights.test.cjs passou 7/7. node tools/contract-surface.cjs passou.
* node tool/contracts/check.cjs e modo --workspace build/stage01-public.json passaram. Testes do verificador 5/5. openspec validate em modo strict para 01 e 09 e git diff --check nos três repositórios sem erros.

## Custos, reversão e aceite

Zero chamadas externas ou leituras Firestore adicionais por resolução. Busca linear no registro local de dois aliases para cada item. Quatro grupos de metadados por item aumentam a resposta. Antes de ampliar, medir bytes, p95 e cache em homologação e indexar aliases por praça e data. Sem novo serviço, migração ou despesa contratada.

Retornar ao leitor escalar preservando registro e relatório de colisões. Não voltar à fusão por ticker. Ensaios locais comprovam leitura sem trace e resolução legada conservadora. Não houve deploy, reversão operacional, captura de custos reais, CI remota ou conferência autenticada de ponta a ponta. A tarefa 3.4 permanece aberta por esses limites. A 3.5 aguarda publicação e retorno em homologação.

A cobertura real inicial é só PETR3 e PETR4 na B3 desde o corte documentado. Outros itens permanecem sem ID definitivo. O relatório de ambiguidades é sintético, não inventário da carteira. As estruturas de contrato, posição e lote não migraram o Firestore. As próximas changes devem resolver históricos na data econômica, verificar unidade do volume, validade e revisão da fonte e propagar identidade aos detalhes ainda baseados em ticker.
