# Change 12 · Extrato paginado e totais auditáveis

Implementação local. Aceite integrado em aberto nos itens 2.3 e 3.4. Bases API 5407c46, app f13e7c0 e Web 99404cd com mudanças anteriores presentes. Sem deploy, escrita em conta, importação, reset ou confirmação de eventos. Apenas dados sintéticos.

## Origem e decisão

O teste Boundaries invoca primeiro o motor com o limite padrão. Com 501 lançamentos ele devolve 500 linhas, embora apure os valores antes do corte. O caminho alternativo do Flutter também recorta a lista de ativos. A consulta nova parte do livro completo e passa o limite ampliado exclusivamente para a leitura transitória. O resumo persistido mantém 500 entradas e 500 direitos. Nenhuma coleção, índice, regra de escrita, migração ou despesa fixa adicionada.

| Dependência | Decisão verificada |
| --- | --- |
| 01 | Comparação com inventário local e captura pública anterior. O diff de runtime adicionou somente GET /api/v1/portfolio/ledger e sua política AllowlistedInvestor. Atualizados OpenAPI do app, mapa de rotas e campos, referência e guarda de diferenças locais. |
| 02 | ReadCompleteAsync, RequireComplete e RequireCurrent. Snapshot inconsistente ou projeção pendente gera conflito. Revisão e marca de leitura participam da continuidade. |
| 03–06 | Consulta somente leitura. Não repete comandos, não altera recibos, importações, restaurações ou backup. Não presume distinguir digitação de importação quando ambas persistem o mesmo movimento. |
| 07–08 | Cache compartilhado lido sem publicação. Ausência ou inconsistência reconhecida reduz cobertura. CSV de conferência não substitui informe fiscal ou cálculo de imposto. |
| 09–10 | Símbolos mantidos com a identidade gravada. Câmbio mensal do provedor existente quando há eventos USD. Sem conversão pelo preço corrente. |
| 11 | Mesmo motor para vínculo, parcela, situação, retenções e substituições. A consulta não aciona enriquecimento de cotações. Diferenças de cache e câmbio frente à reconciliação devem ser conferidas na homologação. |

## Como reproduzir

Com um usuário autorizado, abrir Análise, Extrato ou Mapa anual e expandir “Consultar histórico na API”. Análise inicia em renda paga, Extrato em movimentos, Mapa em renda paga no ano escolhido. Os filtros do painel são independentes. Trocar de visão redefine os filtros. Os gráficos e cartões locais continuam no caminho anterior identificado como limitado. A presença de cache não atesta que o fornecedor publicou toda a série histórica.

1. Solicitar GET /api/v1/portfolio/ledger?view=transactions&size=1 na massa de dois registros de SerializedExample. Ver [JSON real da serialização Web](pagina.json). Esperados um exibido, um omitido na página, dois conhecidos e 2,46 BRL. Fevereiro tem zero.
2. Repetir os mesmos parâmetros com cursor igual ao nextCursor recebido. A última página encerra sem continuação. Usar exportQuery igual ao queryId original, sem cursor, para obter todas as linhas. O Flutter grava revisão e identificador no CSV, escapa aspas, quebras e prefixos de fórmula. O arquivo local não é enviado a terceiros.
3. Mudar titular, tamanho, filtro, data de corte, revisão ou conteúdo selecionado e repetir a continuação. Divergência resulta em 409 ledger_restart_required. O cursor é um deslocamento com verificação de consistência, não uma autorização. O titular vem da sessão. Resposta privada no-store. Evitar registrar parâmetros de busca em telemetria.
4. Período inclusivo ISO, tamanho 1 a 200, padrão 50. Status, classe, origem e instrumento são exatos sem diferenciar caixa. Busca parcial por ID, instrumento, tipo, origem, status ou classe. Data decrescente, ID e instrumento ordinais. Direitos usam data-base, renda usa pagamento, movimentos usam data lançada. A soma dos movimentos é bruta, não saldo líquido. Não somar visões.
5. coverageStart é a primeira operação da carteira. knownCount e knownAmountBrl abrangem todo o filtro observado. unpriced conta valores ausentes. omitted representa linhas conhecidas fora da página quando há cobertura. Em lacuna, totalCount, omitted e valores mensais são indeterminados. Não exportar. Cobertura parcial é conservadora para o conjunto inteiro. Ausência de eventos em mês coberto dentro da série vale zero.

## Resultados reproduzíveis

[Oráculo anterior à implementação](oraculo.md). Data fixa 28/02/2025. Valores comparados em decimal sem tolerância nos casos em BRL.

| Linhas | Ativos | Resumo | Consulta e exportação |
| ---: | ---: | ---: | ---: |
| 499 | 60 | 499 | 613,77 |
| 500 | 61 | 500 | 615,00 |
| 501 | 61 | 500 | 616,23 |
| 2.000 | 61 | 500 | 2.460,00 |
| 20.000 | 61 | 500 | 24.600,00 |

- Em 501, dez páginas de 50 e uma de 1 coincidem em ordem e conteúdo com a exportação. A soma coincide com o mês e o agregado. A busca exclusiva de 00500 em 31/12/2024 alcança 1,23 além dos 500 mais recentes. A fonte ausente deixa fevereiro sem valor e impede exportar.
- Um direito de dezembro vinculado a um lançamento de janeiro aparece como linked e como uma única renda de 17,00. Filtros compostos exercitados. Troca de titular, revisão e busca rejeitadas tanto em navegação como em exportação.
- Flutter com Dio simulado, CntTheme claro e escuro em 360×844, 390×844, 1200×900 e 1440×900. Busca, limpeza, três respostas fora de ordem e revisão trocada na página seguinte. Cancelamento e sequência local descartam atrasos. Exportação desativada sob máscara.
- Build Release sem restore e testes .NET sem rebuild. 150 passaram. Alertas NU1510 e NU1903 do Microsoft.OpenApi 2.0.0 já existentes. Flutter analyze sem apontamentos. Suíte PHASE2_LIMITS anterior à ampliação da matriz com 1.471 aprovações. Rodada dirigida final com 82 aprovações incluindo as oito combinações, CSV e regressão da carteira.
- Reversão ensaiada com LEDGER_ANALYSIS, LEDGER_TRANSACTIONS e LEDGER_MAP em false por dart-define. Cada chave pode ser desligada isoladamente em novo build. O resumo local exibe aviso e o painel com exportação sai da árvore. Publicar API antes de habilitar os leitores. Não há reversão de dados.
- check.cjs --workspace build/stage01-public.json e modo padrão passaram, 73 rotas .NET, 41 operações públicas da captura e 24 rotas Node. Cinco testes de contratos aprovados. Web/Node não chama a nova rota e não teve alteração desta entrega. Sem regenerar superfície Web. OpenSpec strict de 01 e 12 e diff --check nos três diretórios.

## Limites e próximos critérios de aceite

A paginação limita tráfego de saída. Cada consulta ainda relê a carteira completa em páginas internas de 250, ordena e calcula a identidade em memória. Para 20 mil lançamentos, pelo menos 20 mil leituras de documentos por consulta sem contar demais coleções ou repetições. Percorrer 400 páginas de 50 implica pelo menos 8 milhões de leituras de lançamentos nessa estratégia. Renda e direitos ainda consultam um documento por símbolo listado com concorrência quatro, além do câmbio quando necessário. Exportação integral é materializada em memória. Não habilitar em escala sem medir custos, latência e memória e avaliar materialização versionada compatível com escritores legados. A revisão isolada não detecta todos esses escritores.

O ensaio de 20 mil linhas é de domínio, não de rede ou Firestore. Os endereços locais 51939 e 5080 não responderam à verificação. Faltam Web autenticada nas quatro larguras e dois temas, comparação de gráficos locais com o painel sob os mesmos filtros, retorno, teclado, máscara, indisponibilidade real, gravação e reabertura do CSV, medição de leituras e latência com infraestrutura autorizada. Repetir na 23 e conferir a separação de pagamentos e direitos na 15. Não usar o resumo recortado como entrada fiscal.
