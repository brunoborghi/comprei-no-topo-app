# Imposto de Renda · fase 3

## Validação autenticada

Flutter Web em sessão Firebase. Viewports emulados no navegador integrado, sem gravação na carteira. O tema inicial foi restaurado. Dois anos permitiram conferir que a seleção acompanhou a troca de aba e que a contagem de exportação representa o conjunto inteiro.

| Ambiente | Apuração mensal | Bens e Direitos | Download confirmado |
|---|---|---|---|
| Desktop claro 1440 × 900 | Limite, estimativa parcial, detalhes e segunda página | Origem do custo e ação de cópia | ir-mensal-2026.csv |
| Mobile claro 390 × 844 | Troca de dezembro para julho preservando o total anual | Conferência de títulos, custo e discriminação | ir-bens-2026.csv |
| Desktop grafite 1440 × 900 | Mudança para 2025, exercício 2026 e retorno a dezembro | Posição histórica, contagem e dados de compras | ir-bens-2025.csv |
| Mobile grafite 390 × 844 | Revisão de classes excluídas e abertura da memória de FIIs | Posição em 31/12 e quebra de textos | ir-mensal-2025.csv |

O navegador confirmou o evento de download. O conteúdo foi verificado com dados sintéticos. Não foram arquivados extratos, valores ou capturas da conta neste relatório. Na última compilação, a competência de FIIs de dezembro de 2025 confirmou “Sem ganho”. Com a privacidade ativa, o navegador confirmou os botões de exportação de ambas as abas e o de cópia desabilitados. A cópia real foi preservada sem acionar a escrita na área de transferência. Tema, privacidade e viewport foram restaurados. A suíte passou com 1.310 testes e a análise estática terminou sem apontamentos. Espera, erro e retorno ao estado pronto foram exercitados com estados de widget nos dois temas e tamanhos, sem provocar interrupção do serviço real.

## Correções e limites

- A seleção do ano saiu do cartão de isenção. Mais de quatro anos usam seletor compacto. O mês afeta apenas as vendas de ações no indicador. O ano corrente vai até hoje e exercícios anteriores usam a posição no fim do ano-calendário.
- Os valores do limite passaram a quebrar linha após um estouro de 23 px a 390 px. A barra vazia começa em zero. Ao atingir exatamente o limite o indicador ainda distingue o caso de excesso.
- Na apuração, cada competência por classe mostra vendas, resultado, compensação, alíquota e estimativa antes de IRRF e pagamentos. A expansão identifica data, ativo, quantidade, despesas, custo e base. Resultado nulo sem compensação recebe “Sem ganho”.
- Custo médio ponderado em reais inclui despesas de compra e desconta despesas de venda. A série anterior ao ano selecionado alimenta custo e perdas. Desdobramento e grupamento ajustam quantidade sem multiplicar o custo total. O cálculo mensal usa centavos. A estimativa compensa somente dentro da mesma classe e depende da completude da série.
- Em ausência de compras, o custo médio atual pode servir de aproximação identificada na memória. Sem custo utilizável, com quantidade insuficiente, possível day trade ou classe não coberta, o mês da classe fica em revisão. A detecção por ativo e dia é conservadora, pois não confirma a corretora. Uma pendência anterior pode afetar perdas de exercícios seguintes.
- O ano corrente admite posições atuais complementares. Para anos anteriores, a reconstrução usa lançamentos disponíveis. A classe histórica vem da compra mesmo quando o ativo deixou a carteira. Os grupos e códigos são sugestões. Câmbio derivado de lançamentos não comprova PTAX oficial.
- CSV em UTF-8 com BOM, ponto e vírgula, campos entre aspas, vírgula decimal e neutralização de fórmulas em texto. Valores tributários pendentes ficam vazios. A exportação inclui todas as páginas e fica desativada durante falha, sob privacidade ou sem registros. O arquivo serve para conferência, sem emissão de guia ou transmissão à Receita.

## Referências e escopo fiscal

O recorte mensal contempla operações comuns à vista em ações brasileiras e vendas de cotas de FIIs. A referência para a faixa de vendas e exceções é o [Perguntas e Respostas IRPF 2026](https://www.gov.br/receitafederal/pt-br/centrais-de-conteudo/publicacoes/perguntas-e-respostas/dirpf/p-r-irpf-2026-v1-00-2026-04-23.pdf#page=326). Alíquotas e despesas seguem as orientações da Receita para [operações em bolsa](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/bolsa-de-valores) e [fundos no Brasil](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/fundos-de-investimento-no-brasil). Esta revisão não certifica regras de todos os exercícios.

## Etapa 2 · dependências de API e dados

| Prioridade | Lacuna | Contrato ou validação necessária |
|---|---|---|
| Alta | Conciliação fiscal | IRRF, DARFs pagos, saldo anterior de prejuízos, mínimos, vencimentos e créditos por período. Comparar com informes. |
| Alta | Modalidade e intermediário | Identificadores de corretora, execução e nota, data e hora, classificação de mercado, day trade e taxas rateadas. |
| Alta | Custo e fechamento | Posição em 31/12 com custo fiscal, data inicial do histórico, cobertura por instituição, transferências, amortizações, bonificações e eventos societários. |
| Alta | Regras por exercício | Regimes de BDR, renda fixa, previdência, exterior e cripto, vigência, exceções e compensações entre categorias permitidas. Não somar essas classes automaticamente ao DARF mensal. |
| Média | Cadastro e conversão | CNPJ, país, identificador do ativo, grupo, código, origem e data do câmbio oficial. Evitar dedução por nome do ativo. |
| Média | Informes e declaração | Rendimentos por natureza e fonte pagadora, saldos comparativos, conciliação oficial e validação de eventual formato de importação. |

Nenhum endpoint foi modificado. As regras adicionais precisam de validação fiscal antes de subsidiar pagamento ou declaração.

## Adendo 2.3e · prioridade da etapa 2

A matriz anterior registra a versão testada em 2.3d. Os totais de registros podem mudar. A interface agora exclui renda fixa e Tesouro da apuração e do CSV mensal, inclusive das pendências de DARF. Para renda fixa privada, a discriminação e a cópia omitem quantidade e preço unitário e o CSV anual deixa a quantidade vazia. O controle interno da posição permanece intacto.

Validar por produto e exercício com informes sintéticos de CDB, RDB, LCI, LCA, debêntures e Tesouro. Conferir emissor, CNPJ, instituição, saldos de abertura e fechamento, rendimentos e retenções separados do principal. Incluir resgates parciais, vencimentos, posições encerradas e múltiplos títulos do mesmo emissor. Reconciliar o saldo com o informe antes de atribuir valor declaratório ao custo registrado. O teste de CDB cobre a apresentação. A homologação das demais regras de negócio continua pendente.

Na versão autenticada revisada, a aba mensal de 2026 não apresentou competências de renda fixa ou Tesouro e a posição de renda fixa exibiu o texto de conferência do emissor sem unidades em desktop e mobile. O CSV foi coberto por teste sintético.
