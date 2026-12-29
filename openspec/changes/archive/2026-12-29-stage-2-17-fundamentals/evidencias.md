# Evidências da change 17

Implementação local, sem publicar ou alterar carteira. Bases da API 5407c46, app f13e7c0 e Web 99404cd, preservando trabalho anterior. [Dicionário](dicionario.md) e [exemplo de resposta parcial](exemplo.json). A homologação das changes 14, 15 e 16 permanece separada.

## Pré-requisitos e diagnóstico

* [09](../2026-12-29-stage-2-09-market-identity/evidencias.md) distingue emissor, instrumento e posição. Mesmo emissor não implica preço único. O cliente continua consultando por ticker compatível com a listagem selecionada.
* [10](../2026-12-29-stage-2-10-official-series/evidencias.md) documenta cobertura e limitações de séries. Extremos de 52 semanas e variação da sessão não demonstram retorno, beta ou volatilidade.
* [16](../2026-12-29-stage-2-16-market-catalog/evidencias.md) separa elegibilidade e cotação. Ausência de preço, classe e múltiplo são estados independentes.
* Antes, a API usava 78% do ROE como ROIC no dump e na referência. O cálculo de CAGR removia valores negativos e aceitava dois pontos. O dump mantinha a última linha lida por ano, a API externa dependia da ordem e o balanço podia pertencer a outro exercício. O perfil calculava uma média financeira com preço e volume de uma sessão. A Web usava o universo ilustrativo para escolher vencedores.

## Oráculos e observações

| Massa sintética | Resultado verificado |
|---|---|
| PETR3 e PETR4, CVM sintético 9512, mesmos demonstrativos em ordem inversa | Mesmas razões e tickers distintos. Preços de 30 e 24 e LPA de 2 exemplificam P/L de 15 e 12 no teste Flutter |
| 2020 a 2025, receita de 100 até 2024, 2025 retificado de 100 para 200, lucro de 10 para 0, PL de 50 | Versão 2 escolhida mesmo quando aparece primeiro. CAGR de receita 14,87%, ROE e margem líquida zero, CAGR de lucro pendente |
| Cinco anos, lacuna no meio, ano duplicado sem versão superior | Sem CAGR de cinco anos. Motivo por campo. ROE de 20% preservado quando a falha é histórica |
| Receita zero, negativa ou ausente | Sem compactar anos. Nenhum ROIC substituto. Sem dívida líquida se faltar caixa ou dívida |
| FII, ETF ou código CVM incompatível | Demonstração corporativa recusada quando o registro declara a incompatibilidade |
| Sessão de 12.345 unidades e preço 42 | Volume de 12.345, média financeira nula. Sem ponto por P/VP ausente |
| Cliente enviando ROIC 78 e score 98 | Contexto reconstruído sem o score nem o valor injetado. Sem relatório de outro ticker ou classe |

As massas validam regras e transporte. Não representam demonstrações reais, cotações atuais ou recomendação de investimento.

## Comparação entre consumidores

| Consumidor | Decisão |
|---|---|
| Buscador Flutter | Mantém campos indisponíveis separados de zero. Perfil por papel. Filtros locais não certificam cobertura do universo |
| Comparador Flutter | Usa relatório anual quando presente e mantém proteção para contratos antigos. Não premia múltiplos não positivos, classes distintas ou razões anuais de exercícios diferentes. Exibe ausência de série sem inventar beta ou volatilidade |
| Comparador Web | Busca perfil e relatório por ticker selecionado, ignora referência e protege resposta após troca de seleção. Indicadores sem origem observada ficam N/D. A linha de score local não participa das vitórias |
| Raio-X | Flutter apresenta exercício, origem e restrição de CAGR. Volume da sessão separado. A Web utiliza perfil e painel CVM da API .NET. Valores ilustrativos do universo local continuam fora das razões anuais observadas |
| Score e checklist | Flutter bloqueia score fundamental incompleto e exige margens disponíveis no checklist pessoal. Web não atribui aprovação aos registros de referência do catálogo local e não importa nota sem critérios avaliados. O checklist da carteira continua tendo finalidade diferente do ranking por papel |
| IA | A rota .NET ignora razões, DRE, valuation e score enviados pelo cliente. Reconstrói o contexto com até seis linhas anuais do ticker e razões publicadas para ações BR. Sem origem apta o contexto contábil fica vazio. Testado sem chamar o modelo externo |

## Contratos, custo e reversão

As rotas de financials e profile e respectivos aliases continuam existentes. Os dois YAML descrevem método, ano, revisões, motivos, razões e volume. Leitores tratam saldos ausentes como nulos. Foram atualizados superfície Web, referências e inventário da 01. A captura .NET usa resultados dinâmicos e não exigiu nova rota ou troca de política. Firestore e índices permanecem iguais. O servidor Node de prévia não estima mais ROIC ou CAGR e não calcula média com volume de sessão.

Para N papéis selecionados e A ações brasileiras, o limite lógico da nova leitura do Comparador Web é N perfis e A relatórios por seleção, independentemente da quantidade de indicadores. Flutter carrega perfis sob demanda e reutiliza razões por ticker. A API pode atender do dump ou de cache. Em falta de cache, a consulta externa de demonstrações pode envolver emissoras, DRE, balanço, DFC e documentos. Não foi criado endpoint em lote. Uma consulta por IDs de listagem e revisão permitiria amortizar a busca do emissor entre PETR3 e PETR4, mantendo cotações distintas, mas requer vínculo de emissor e revisão confiável. Reavaliar com latência real e taxa de acerto. Não foram contratados serviços.

DISABLED_FUNDAMENTALS aceita chaves separadas por vírgula, por exemplo roePct,cagrRevenue5yPct. Publicar uma cópia desativada conserva data e relatório original. O teste verifica retirada seletiva, outro campo com zero, restauração da cópia original e bloqueio de referências e snapshots antigos sem método. A política também compõe a chave do cache de perfis. O ensaio não substitui implantação nem mantém histórico durável de todas as versões anteriores.

## Verificação local e limites

* .NET Release, 218 testes aprovados, incluindo FundamentalsTests. Permanecem os avisos anteriores NU1903 em Microsoft.OpenApi e NU1510 de referência de pacote.
* Flutter, 01:23 +1497: All tests passed!. Análise global com dois apontamentos informativos anteriores em portfolio_api_datasource.dart e investor_history_replay_test.dart, sem erro. Os testes de interface usam dados simulados.
* Web, TypeScript sem erro, sete testes gerais e conferência de superfície aprovados. Cinco testes de contratos aprovados. Comparação com o snapshot anterior stage01-public.json, 75 rotas locais .NET, 41 operações na referência pública e 24 rotas Node. Sem coleta da implantação atual.
* OpenSpec strict aprovado. Alterações revisadas nos três diretórios. Sem deploy, IA externa ou alteração de dados reais.

### 3.4 em aberto

Validar com sessão autenticada nas larguras 360, 390, 1200 e 1440 nos dois temas, em navegador e dispositivo. Conferir contratos do provedor para período, escala e unidades de volume, comparar relatórios reais retificados de um mesmo emissor, verificar estado de referência, recuperação, máscara, expiração e navegação. Medir p95, bytes e chamadas efetivas por seleção antes da decisão de lote. Validar o ciclo de atualização do dump antigo. A suíte não comprova cobertura real dos fornecedores nem execução dos fluxos visuais em produção.
