# Conta, preferências e administração da carteira · 2.3e

## Resultado

A sessão autenticada tinha perfil de administrador. As jornadas pessoais e as ações de alcance global foram inspecionadas separadamente. A confirmação de escrita global, o recálculo real, a exclusão, a saída da conta e a gravação de produtos não foram executados na carteira real. A consulta de proventos apresentou timeout para PETR4 e VALE3. A validação integrada do caminho de sucesso permanece aberta em 2.3f.

## Matriz autenticada

Flutter Web no navegador integrado. O mobile foi emulado. Os ajustes temporários de tema, máscara, escala do texto e viewport foram restaurados.

| Ambiente | Verificações |
|---|---|
| Desktop claro · 1440 × 900 | Perfil, API online, escopo dos dados compartilhados, oito conjuntos informados, abertura e cancelamento da confirmação de atualização global. Menu da conta e início da consulta de fontes. |
| Mobile claro · 390 × 844 | Mais → Conta e Nuvem, atalhos durante atualização e após a leitura, horário em 24 h, preferências, formulário de Outros Ativos, taxa inválida de 501, categoria VGBL por extenso, arquivos e bloqueio da exclusão. Skeleton e erro na consulta de fontes. |
| Desktop grafite · 1440 × 900 | Identidade oculta no painel e na barra lateral, contraste das preferências e do estado da carteira, catálogo de arquivos e área de risco expandida com botão inativo. |
| Mobile grafite · 390 × 844 | Identidade protegida, abertura e fechamento do painel, indicadores administrativos, estado de consulta e catálogo com categoria e regime em linhas próprias. |

Caminho da gestão de dados — Conta e Nuvem → Importar / Exportar → Exportar → Gerenciar dados da carteira. O painel diferencia o backup disponível para exportação antes da exclusão e o arquivo recebido após um reset confirmado. O último depende da sessão e da resposta do serviço.

## Antes e depois

| Problema | Comportamento revisado |
|---|---|
| Login indicava sincronização e verificação da API exibia offline | Autenticação, permissão, leitura da carteira e API têm estados separados. O usuário pode repetir a leitura e consultar a conexão independentemente. Um resultado antigo de saúde não substitui o novo. |
| Identidade continuava exposta | A máscara oculta nome, foto, iniciais e e-mail no painel, além dos dados do perfil na barra lateral. A exportação geral de carteira continua contendo dados pessoais, como informa o aviso dessa tela. |
| Indicador de entrada animado continuamente | Skeleton oficial na verificação da sessão, carregamento da conta, primeira leitura da carteira e do catálogo, checagem da administração, consulta, prévia e arquivos de mercado. |
| Taxa inválida virava 0 ou 500 | Intervalo explícito, salvamento bloqueado e indicação das referências fixas de CDI e IPCA. O cadastro aguarda retorno antes de limpar o formulário. |
| Exclusão durante atualização e backup apenas por cópia | Bloqueio em leitura, falha e operações pendentes ou incertas. Confirmação textual ZERAR e download JSON quando o serviço devolve backup. |
| Ações globais sem explicação de impacto | Confirmação antes de atualizar snapshots e enviar arquivos. O diagnóstico é leitura. A gravação depende da seleção de fonte elegível e da prévia correspondente. |
| Consulta anterior podia ser reaproveitada | Alterar o ticker invalida o diagnóstico. Consultas simultâneas ficam bloqueadas. A consulta pode ser cancelada e a resposta tardia é descartada. Nova consulta manual após falha. |

## Testes isolados e limites

As matrizes de widgets simulam leitura em atraso, erro de conta, indisponibilidade de API, proteção da exclusão, backup sintético, diagnóstico em espera, falha, nova tentativa e troca do ticker nos dois temas e tamanhos. Os testes existentes cobrem entrada, conta sem permissão, opções de interface, confirmação de reset com repositório simulado, prévia sem escrita e confirmação com recálculo único. A disponibilidade da ação de backup foi testada com dados sintéticos. O arquivo gerado por uma exclusão real não foi verificado.

## Etapa 2 · API e dados

| Prioridade | Evidência ou lacuna | Critério para fechar |
|---|---|---|
| Alta | GET /api/v1/admin/market/dividends/{ticker}/sources expirou nas consultas autenticadas. O serviço agrega cache, B3, Yahoo, Brapi e CVM com Task.WhenAll. Não foi possível isolar o provedor responsável. | Instrumentar duração de cada fonte e do cache. Fixar orçamento por provedor, devolver dados parciais identificados e diferenciar timeout, erro e ausência de eventos. Revalidar a consulta e a prévia em 2.3f. |
| Alta | A prévia e a confirmação refazem o diagnóstico no serviço. O conjunto pode mudar entre as duas chamadas. | Versionar prévia, validar vigência e autoria no servidor, recusar divergência e tratar repetição de confirmação. Auditar o impacto global em ambiente isolado. |
| Alta | Backup de reset chega na resposta da operação. | Confirmar atomicidade e recuperação em perda de resposta. Homologar restauração de ativos, lançamentos, metas e produtos numa carteira descartável. |
| Média | A leitura atual não comprova sincronização integral nem diferencia todos os serviços. | Retornar versão e horário do último fechamento, pendências por carteira, erros de preferência e saúde por serviço. |
| Média | Outros Ativos usa referências fixas para a estimativa. | Fornecer taxas, origem, data-base e regras de composição do indexador. Validar códigos duplicados, salvamento e recuperação por produto. |

A revisão de negócio de renda fixa, informes e CDB está no [adendo de IR](imposto-de-renda.md). Não houve mudança de endpoints ou do backend.

## Verificação final

Na versão compilada, Cancelar consulta retornou a Consultar fontes sem habilitar confirmação. O aplicativo cancela a requisição de diagnóstico e impede repetição automática desse GET. O tempo de recebimento para diagnóstico e prévia foi configurado em 45 segundos. O timeout observado antes da inclusão do botão continua registrado e não foi considerado resolvido.

A suíte com PHASE2_LIMITS=true passou em 1.329 testes, incluindo descarte de resposta tardia. Flutter Analyze sem apontamentos. Validação estrita das changes ux-phase-3-core-journeys e improve-portfolio-ux concluída.
