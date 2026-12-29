# Fase 3 · Item 2.2 · Lançamentos e arquivos

Complemento da [validação de Proventos e Extrato](proventos-extrato.md).

## Conferência autenticada no Flutter Web

| Janela | Tema | Compra sem ticker e cancelar | JSON truncado e tentar novamente | Prévia e cancelar | Exportação sintética |
|---|---|---|---|---|---|
| 1440 × 900 | Papel quente | OK | OK | CSV, XLSX, JSON | XLSX |
| 1440 × 900 | Grafite sóbrio | OK | OK | CSV, XLSX, JSON | XLSX, posições, extrato, proventos e JSON |
| 390 × 844 | Papel quente | OK | OK | CSV, XLSX, JSON | XLSX |
| 390 × 844 | Grafite sóbrio | OK | OK | CSV, XLSX, JSON | XLSX |

Sessão Firebase preservada. Acesso pelo menu da conta no desktop e pela busca de comandos no celular. Tema e tamanho restaurados. A matriz usa o navegador com janela móvel. Não inclui aparelhos nativos.

1. Em Proventos, abrir Registrar aporte / provento, deixar o ticker vazio e tentar registrar. A mensagem deve pedir o ticker e manter os dados editáveis. No celular, rolar até Cancelar. O seletor de data ainda pode exibir o mês em inglês conforme a localização do aplicativo.
2. Abrir Importar / Exportar. O JSON truncado deve permitir Tentar novamente. Os três formatos válidos devem produzir uma compra DEMO3 em 15/08/2026, 100 unidades a R$ 31,50, total de R$ 3.150,00. Cancelar deve retornar à seleção sem gravar.
3. Exportar a planilha. O cartão informa o arquivo preparado. A confirmação do destino depende do navegador. O CSV de proventos deste exemplo contém apenas cabeçalho, pois a única operação é uma compra.

A compilação de conferência forneceu os bytes sintéticos diretamente ao fluxo de leitura e bloqueou a confirmação dos exemplos. Nenhum arquivo da carteira real foi exportado. O seletor de arquivos do sistema, o cancelamento do compartilhamento nativo e o download em disco não foram verificados. A versão padrão usa os dados da conta. Para repetir em desenvolvimento, usar a opção de compilação `--dart-define=UX_TRANSFER_EXAMPLES=true`. Os atalhos finais incluem CSV e JSON. A geração e releitura XLSX ficam nos testes de serviço após separar a apresentação da camada de dados.

## Antes e depois

- Lançamento com preço apagado podia manter o total anterior. Recalcular ao editar e limpar o total inválido. Validar quantidade, preço e taxas antes de enviar.
- Seleção e análise agora usam o skeleton oficial. Informar o possível uso de IA para formatos desconhecidos. Oferecer CSV, XLSX e JSON. Converter XLS antigo para XLSX antes de importar.
- Revisão identifica origem, data, moeda, situação e motivo. Duplicatas e conflitos começam ignorados. A inclusão é explícita. Somente a aba Extrato do arquivo nativo alimenta a revisão para evitar repetir proventos.
- A confirmação em andamento impede o fechamento do painel. Quando o resultado é incerto, informar lote e registros confirmados. Conferir Extrato antes de reenviar. Cancelar a revisão invalida retornos pendentes.
- Exportação com descrição por formato, alerta de privacidade, estado de preparação e retorno no cartão. A limpeza da carteira fica recolhida.

## Regressões e segunda etapa

Os testes usam repositório simulado para 850 linhas em lotes de 400, 400 e 50. Na falha do segundo lote, mostrar os 400 confirmados, solicitar atualização e interromper o terceiro. A leitura cancelada deve ignorar erros tardios. A suíte verifica valores e taxas do extrato CSV e XLSX, duplicação no JSON e arquivos malformados.

Sem alteração de API. Na segunda etapa, avaliar chave idempotente e consulta de resultado por lote após perda de resposta, contrato explícito de resolução de conflitos e restauração versionada de configurações, metas e dados adicionais. A revisão do backup hoje trabalha com lançamentos e posições. Conciliar ainda os proventos do extrato com eventos consolidados exibidos na tela.
