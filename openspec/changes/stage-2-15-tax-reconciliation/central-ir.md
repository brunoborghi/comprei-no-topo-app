# Central de Imposto de Renda

Revisão de 25/12/2026. O ano-calendário identifica os eventos. O exercício identifica a declaração do ano seguinte. O servidor escolhe o último ano encerrado na primeira consulta.

## Referências e decisões

| Referência | O que orientou o desenho | Como aplicar |
|---|---|---|
| [Status Invest e Grana IR](https://investidor.statusinvest.com.br/imposto-de-renda) | Calendário com períodos de 12, 24 e 36 meses e histórico completo. Resumo mensal, modalidades, negócios ordenáveis e acesso à declaração anual. | Manter o mesmo ano para as fichas e a navegação mensal. Separar a origem das operações da simulação. |
| [Grana Capital](https://blog.grana.capital/grana-capital/calculadora-de-ir-da-bolsa/) | Sequência entre controle mensal, prejuízos e declaração. | Um cenário usa uma modalidade por vez. Pagamentos e compensações documentados têm sua própria conferência. |
| [myProfit](https://myprofit.com.br/pricingpro.aspx) | Organização de produtos e relatórios por mercado. | Filtrar classe, natureza, ativo e fonte sem incluir renda fixa, exterior ou cripto nas vendas mensais em bolsa brasileira. |
| [Manual do ReVar](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/manual) | Pendências, operações e custódia. | Abrir as divergências primeiro. Conservar a trilha de nota, instituição, informe e execução na expansão de cada linha. |

O painel da Grana oferece um PDF e um fluxo de preenchimento automático. O caderno do Comprei no Topo é um PDF auxiliar. O JSON é intercambiável com a API do próprio produto. Não gerar arquivo oficial, dar baixa em guias, transmitir declarações ou atribuir classificação tributária definitiva aos registros. O acesso às ferramentas da Receita é externo, sem envio de valores.

## Como usar

1. Escolha o ano e confira a data de corte. O calendário mostra a quantidade de vendas registradas por mês e o total nominal em reais. Um valor indisponível em uma venda impede totalizar o período. O extrato não diferencia automaticamente operações comuns e intradiárias.
2. Selecione um mês para consultar os registros. Clique outra vez para voltar ao ano. A aba Negócios inclui as compras. A expansão detalha os registros e permite copiar referências.
3. Em Simular IR, informe as vendas brutas de todas as corretoras da mesma modalidade, custo das unidades vendidas incluindo despesas de aquisição, despesas de venda e perda anterior elegível. Não duplique custos nem repita o mesmo prejuízo entre cenários. A troca de mês ou categoria limpa o formulário.
4. Em Conferir informes, use o formulário para um informe por ativo e contrato ou o JSON para casos com múltiplos intermediários e transferências. Informe datas e valores conforme documentos. Um campo vazio indica informação ausente. Os controles mensais precisam de modalidade, mês e comprovante. Para salvar o arquivo de conferência, use Salvar JSON. O arquivo pode ser submetido diretamente em Conferir JSON preenchido.
5. No retorno da API, priorize Pendências. Confira Saldos, Operações, Rendimentos, Créditos e Resumo mensal. Sem diferença indica igualdade nos documentos comparados. A revisão manual de uma linha não altera o status do servidor. O CSV abrange a seção anual completa e o PDF abrange todas as seções da consulta, independentemente dos filtros. Os arquivos contêm dados pessoais.
6. Os controles de revisão são temporários. Reabrir o relatório, trocar de ano ou alterar os lançamentos reinicia a consulta. Os informes não são gravados na carteira. Ao ativar a privacidade, a tela e os painéis ocultam valores e ações sensíveis.

## Alcance da simulação

O endpoint POST /api/v1/portfolio/tax-report/scenario é autenticado, sem armazenamento e independente da carteira. Aceita competências já iniciadas de 2025 e 2026. São exemplos para pessoa física residente no Brasil em uma única modalidade. Nenhuma simulação altera as regras de conferência documental habilitadas por exercício. A conciliação depende da disponibilidade do modelo para o ano-calendário de 2025 e da configuração TAX_RECONCILIATION_PRODUCTS.

- [Ações à vista](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/bolsa-de-valores) seguem o cenário comum de 15% e o cenário intradiário de 20%. A [faixa de isenção](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/isencoes) até R$ 20.000 mensais entra apenas no cenário comum elegível. Ganhos isentos preservam a perda anterior.
- [FIIs](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/fundos-de-investimento-no-brasil) usam o cenário de venda comum em bolsa a 20%, sem o limite das ações. Não inclui rendimentos distribuídos nem resgates.
- A [compensação](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/compensacoes) depende do prejuízo elegível que o usuário fornece. Não transportar o saldo automaticamente. IRRF, outros mercados, pagamentos, créditos, mínimos e vencimentos ficam fora da estimativa. Validar no [ReVar](https://www.gov.br/pt-br/servicos/apurar-imposto-sobre-renda-variavel) antes de [emitir uma guia](https://www.gov.br/pt-br/servicos/emitir-darf-para-pagamento-de-tributos-federais).

## Entrega

Publicar a API antes do Flutter. Uma API anterior mantém a lista, exportação CSV e conferência de arquivos já existentes. Os novos campos de calendário e origem permitem o painel detalhado. Não há migração de banco. A referência contratual registra também as quatro rotas de fundamentos já presentes no servidor.
