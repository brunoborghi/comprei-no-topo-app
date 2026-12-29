# Fase 3 · Notícias e Calendário

Parte do item 2.3. A revisão cobre as cinco abas da rota `/#/noticias` no Flutter Web. A sessão autenticada foi preservada. Nenhuma operação de carteira foi executada.

## Comparativo e roteiro de aceite

| Área | Antes | Comportamento esperado e verificado |
|---|---|---|
| Notícias | O feed esperava o Focus e o calendário. A manchete saía do app. Uma publicação sem data recebia a hora atual. | Carregar cada fonte separadamente. Mostrar veículo, horário disponível, categoria e ativos. A manchete abre detalhes e o link explícito leva ao veículo. Sem data ou link, indicar a ausência. |
| Boletim Focus | Histórico vazio ou deslocado artificialmente entre anos. | Tocar no indicador para comparar os anos do mesmo boletim. Omitir horizontes ausentes e mostrar valores textuais se a comparação por barras não for adequada. Manter taxas e curva de juros separadas das projeções. |
| Tesouro | Categorias fora da área visível. Série de referência com aparência de oferta oficial. | Categorias em mais de uma linha. Abrir o título para ver vencimento, preço, mínimo, taxa, indexador e liquidez disponíveis. Omitir aporte em série ilustrativa. |
| Fluxo B3 | Comparação entre séries de granularidades diferentes. Risco de exibir o intervalo anterior após uma falha. | Selecionar 30D, 12M ou 5A. Saldo e sequência usam as observações do período. A resposta do pedido mais recente prevalece. O painel preserva o seletor durante a recuperação. |
| Calendário | Eventos sem detalhe, busca pelo título original e alcance implícito. | Buscar por título traduzido, categoria, data brasileira ou ticker. Abrir o evento para ver data, tipo, contexto e atalho do ativo quando disponível. Datas ausentes ou impossíveis aparecem como “Data a confirmar”. |
| Resumo com IA | Texto técnico citava a infraestrutura. | A chamada informa o uso de até 12 códigos de ativos, alocação por classe, manchetes e projeções. Geração sob demanda. |

### Estados

- Primeira leitura com o componente oficial da área em Notícias e Calendário. Tesouro usa linhas compactas. Indicadores, Focus e Fluxo usam cartões e gráfico com pulso limitado.
- Na atualização da mesma consulta, manter o último dado e mostrar progresso. Na falha, preservar dados compatíveis e permitir nova tentativa. Não usar resultados de outra carteira ou de outro intervalo como se fossem atuais.
- O recorte da carteira trata o sufixo .SA e mantém eventos sem ticker no calendário. O feed e a agenda recarregam se os códigos mudam, inclusive quando a quantidade permanece igual ou zera.

## Matriz autenticada

| Cenário | Notícias | Focus e ETTJ | Tesouro | Fluxo B3 | Calendário |
|---|---|---|---|---|---|
| 1440 × 900 · Papel quente | Manchete e ficha | Selic e ponto da curva | Selic e ficha | 30D, 12M, 5A e ponto | Provento, Copom e filtros |
| 1440 × 900 · Grafite | Manchete e ficha | Curva e projeções | Selic e ficha | Três períodos | Provento e ativo |
| 390 × 844 · Papel quente | Manchete e ficha | Curva, gráfico e tabela anual | Selic e ficha | Três períodos | Provento e ativo |
| 390 × 844 · Grafite | Ficha, busca e limpeza | Curva e projeções | Selic e ficha | Seletor e períodos | Provento e ativo |

Na amostra, AAPL reduziu 106 notícias a 7 e a limpeza restaurou 106. Copom reduziu 21 eventos a 6 e a limpeza restaurou 21. Contagens variam com o tempo e com a carteira. As séries de Tesouro e Fluxo B3 vieram como referência local. O ensaio autenticado não atesta a atualidade de preços, taxas ou fluxos. A versão móvel foi emulada no navegador. Não houve envio para geração de resumo, abertura de portais externos ou confirmação de aporte.

## Gaps para a segunda etapa de API e dados

| Prioridade | Evidência e impacto | Contrato e aceite propostos |
|---|---|---|
| Alta · proveniência | `DadosDeMercadoService.GetMacroAsync` começa em `BuildReferenceMacro` e substitui partes. Uma origem global pode representar taxas, Focus e curva de fontes diferentes. A curva pode usar juro real padrão. | Entregar origem, data de referência, horário de coleta e indicador de estimativa por série e por vértice. Campos sem dados devem ser nulos. Um indicador real não deve validar os demais. |
| Alta · séries ilustrativas | `BuildReferenceTreasury` e `BuildReferenceInvestorFlow` podem devolver números fixos com horário de geração recente. | Separar horário da geração e data da observação. Entregar estado de disponibilidade e motivo do fallback. Em produção, permitir preços e ações operacionais só com proveniência verificável. |
| Alta · calendário | `MarketCalendarService` usa janela padrão de um mês anterior a três posteriores e cache de seis horas. Fontes indisponíveis podem produzir listas vazias. O DTO expõe identificador, título, categoria, data e ticker. | Retornar cobertura por fonte, intervalo efetivo, atualização, status confirmado ou estimado, horário com fuso, URL de origem e datas de direito e pagamento separadas. Diferenciar ausência de eventos de indisponibilidade. |
| Média · universo | `LiveMarketRepositoryImpl` limita a personalização a 35 códigos e a paginação a 40 páginas no feed e 10 na agenda. São limites do cliente. O servidor também filtra símbolos elegíveis e pode adotar o universo do dump. | Negociar paginação estável, lista de símbolos considerados e ignorados e marcador de resultado parcial. Validar carteiras acima de 35 ativos sem duplicação entre lotes. |
| Média · Focus | O adaptador de projeções não popula tendência por indicador. O DTO macro contém `history8w` para um subconjunto de indicadores e anos, sem garantia de origem homogênea. Os horizontes do cliente são fixos de 2026 a 2029. | Retornar pontos por indicador, semana e ano de referência, com anos dinâmicos. Exibir histórico somente quando houver observações verificáveis. |
| Média · Fluxo | O retorno de referência mistura datas diárias, meses e anos conforme o intervalo. Não há janela anterior equivalente garantida. | Fornecer granularidade, datas reais, total conciliado e janela anterior comparável. Só calcular variação entre janelas completas de mesma frequência. |
| Média · notícias | Falta de horário ou URL impede verificar atualidade e abrir o veículo. | Normalizar publicação com fuso, origem, URL canônica, identificação estável e vínculos de ativos. Distinguir publicação de coleta. |

Nenhuma alteração de backend nesta entrega. O horizonte da agenda e os termos usados ainda precisam de validação com usuários, conforme o item 2.3.
