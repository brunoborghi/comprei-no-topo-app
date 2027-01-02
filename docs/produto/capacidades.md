# Capacidades

Para sócio ou investidor. Ao fim, você sabe o que o produto já faz, o que está sendo feito e onde está a regra de cada parte.

**Estados**

- **Em produção:** já faz parte do produto. Pode faltar uma conferência, e a coluna diz qual.
- **Em andamento:** uma parte já funciona e outra ainda está sendo construída.
- **Planejada:** decidida, sem nada entregue.

**Onde funciona:** navegador e Android. No navegador, cada mudança chega assim que é aprovada. No Android, chega quando uma nova versão do aplicativo é gerada. O código também atende o iPhone, mas ainda não há publicação para ele.

Na coluna "Regra", os links abrem documentos técnicos: **app** é o que a pessoa vê e usa, e **API** é o serviço que calcula e guarda os dados. **Titular** é o responsável pelo produto. Os termos próprios estão no [glossário](glossario.md).

## Carteira

| Capacidade | O que a pessoa consegue | Estado | Regra |
|---|---|---|---|
| Visão geral | Ver patrimônio, resultado, rentabilidade, distância do topo e alocação numa tela. Inclui a lista de pendências | Em produção | [app](../../openspec/specs/portfolio-overview/spec.md) |
| Meus ativos e Raio-X | Ver as posições por classe e abrir cada ativo: fundamentos, proventos, movimentações e compras marcadas no gráfico. Inclui previdência e renda fixa | Em produção | [app](../../openspec/specs/assets-and-custom-curves/spec.md) |
| Proventos e Extrato | Ver o que foi recebido e o que está a receber, comparar anos e consultar todas as movimentações | Em produção | [app](../../openspec/specs/dividends-and-ledger/spec.md) |
| Risco e metas | Ver oscilação, concentração e maior queda, definir metas e simular um aporte pelo Diagrama do Cerrado | Em produção | [app](../../openspec/specs/risk-and-cerrado/spec.md) |
| Bússola | Ver o que mudou e merece atenção, ler a carta da semana, responder perguntas prontas e escrever a tese de um ativo | Em produção, falta a aprovação final | [app](../../openspec/changes/jornada-de-ia/specs/compass-and-insights/spec.md) |
| Registro e carga da carteira | Registrar, corrigir e importar movimentações, e ver a carteira recalculada | Em produção | [app](../../openspec/specs/portfolio-client/spec.md) |
| Regras de uso da carteira | Confirmar uma operação, recuperar uma falha e ler em tela estreita do mesmo jeito em todas as telas | Em produção | [app](../../openspec/specs/portfolio-user-experience/spec.md) |

## Mercado e notícias

| Capacidade | O que a pessoa consegue | Estado | Regra |
|---|---|---|---|
| Mercado e Panorama | Acompanhar cotações em gráfico de velas, notícias, projeções do Banco Central e agenda | Em produção | [app](../../openspec/specs/live-market-and-news-focus/spec.md) |
| Dados públicos de mercado | Consultar juros, Tesouro, fluxo de investidores e demonstrativos | Em produção | [app](../../openspec/specs/dados-de-mercado-public-and-dumps/spec.md) |
| Atualização automática | Ver os dados se renovarem com a tela aberta, sem pedir | Em produção | [app](../../openspec/specs/market-refresh/spec.md) |

## Planejamento

| Capacidade | O que a pessoa consegue | Estado | Regra |
|---|---|---|---|
| Explorar, Independência financeira e Imposto de Renda | Buscar e comparar ativos, criar alertas, simular a renda futura e reunir o que a declaração pede. O imposto é cálculo auxiliar e não substitui a apuração oficial | Em produção | [app](../../openspec/specs/explore-fire-and-tax/spec.md) |
| Travessia | Ver os marcos do caminho, os topos superados, a renda, os hábitos e a retrospectiva do ano | Em produção, falta conferir com a carteira real | [app](../../openspec/specs/journey-and-milestones/spec.md) |

## Em todo o app

| Capacidade | O que a pessoa consegue | Estado | Regra |
|---|---|---|---|
| Inteligência artificial, importação e exportação | Receber análises em texto, trazer o histórico de uma planilha com revisão antes de gravar e levar os dados embora | Em produção | [app](../../openspec/specs/ai-and-smart-import-export/spec.md) |
| Navegação e identidade visual | Usar o app em celular, tablet e computador, em tema claro ou escuro, com busca, valores ocultos e telas que a pessoa organiza | Em produção | [app](../../openspec/specs/shell-and-design-system/spec.md) |
| Listas longas | Percorrer listas por página ou por rolagem, conforme a tela | Em produção | [app](../../openspec/specs/list-pagination/spec.md) |
| Marca e abertura | Reconhecer o produto no ícone, na abertura e na página de entrada | Em produção | [app](../../openspec/specs/app-branding-and-splash/spec.md) |

## Conta, privacidade e segurança

| Capacidade | O que a pessoa consegue | Estado | Regra |
|---|---|---|---|
| Acesso | Entrar com a conta Google, por convite, e ver só a própria carteira | Em produção | [app](../../openspec/specs/auth-and-security/spec.md) |
| Conta em vários aparelhos | Encontrar preferências, metas e alertas iguais em todos os aparelhos | Em produção | [app](../../openspec/specs/auth-and-sync/spec.md) |
| Modo rua | Bloquear o app fora das redes Wi-Fi que cadastrou. Não cobre o iPhone | Em produção, falta o teste completo em aparelho | [app](../../openspec/changes/modo-rua/specs/street-mode/spec.md) |
| Widget do Android | Ver a variação do dia na tela inicial. O tamanho médio está pronto, e faltam os outros três | Em andamento | [app](../../openspec/changes/widget-android/specs/home-widget/spec.md) |
| Medição de uso | Saber o que é medido e desligar quando quiser | Em andamento | [app](../../openspec/changes/medicao-de-produto/specs/product-analytics/spec.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/medicao-de-produto/specs/product-analytics/spec.md) |

## O que sustenta os números

Estas partes não têm tela própria. São os cálculos, os dados e as regras por trás das telas.

| Capacidade | O que garante | Estado | Regra |
|---|---|---|---|
| Cálculo e guarda da carteira | Saldo, proventos, rentabilidade e risco calculados num lugar só e guardados por pessoa | Em produção | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/portfolio-api-and-persistence/spec.md) |
| Leituras de mercado | Cotações, índices, notícias e séries oficiais com a origem identificada | Em produção | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/dados-de-mercado-public-and-dumps/spec.md) |
| Coleta de documentos oficiais | Documentos de fundos e empresas revisados antes de virar dado | Em produção | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/market-data-pipeline/spec.md) |
| Cobertura de proventos de fundos | Comprovação do histórico de proventos de cada fundo, por período | Em produção | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/dividend-coverage/spec.md) |
| Conciliação de proventos nacionais | Cada pagamento ligado ao ativo, à posição e à data | Em produção | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/domestic-reconciliation/spec.md) |
| Proventos do exterior | Moeda, imposto retido e câmbio identificados em cada pagamento | Em produção | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/international-income/spec.md) |
| Apuração fiscal | Conta do ano com a memória de cada parcela e as pendências à vista | Em produção, com o aceite fiscal suspenso | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/tax-report/spec.md) |
| Aceite financeiro | Regras que dizem quando um número pode ser tratado como definitivo | Em produção, com o aceite financeiro suspenso | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/financial-acceptance/spec.md) |
| Uso da inteligência artificial | Limite de uso, troca automática de modelo e dados de uma conta separados dos de outra | Em produção | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/ai-orchestration/spec.md) |
| Textos da Bússola | Carta, tese e explicações guardadas por pessoa, sem valores em reais | Em produção, falta conferir uma semana de uso | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/jornada-de-ia/specs/investor-insights/spec.md) |
| Configuração da plataforma | Limites e intervalos ajustados sem publicar o app de novo | Em produção, falta medir o consumo | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/recargas-e-configuracao/specs/platform-settings/spec.md) |
| Entrega do app | Toda mudança testada antes de chegar a quem usa | Em produção | [app](../../openspec/specs/repo-governance-and-cicd/spec.md) |
| Entrega da API | O mesmo, para o serviço que calcula e guarda os dados | Em produção | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/specs/repo-governance-and-cicd/spec.md) |

**Aceite suspenso** quer dizer que os cálculos funcionam e aparecem no app, mas ainda não foram conferidos por completo com documentos independentes. Até lá, servem para acompanhar, não para declarar.

## Mudanças abertas

Cada linha é uma mudança com alguma tarefa em aberto em 02/01/2027. Quando o app e a API participam, há um plano em cada um.

### Recursos

| Mudança | Estado | O que falta | Plano |
|---|---|---|---|
| Bússola | Em produção | Aprovação final do titular e uma semana de uso dentro do limite da inteligência artificial | [app](../../openspec/changes/jornada-de-ia/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/jornada-de-ia/proposal.md) |
| Modo rua | Em produção | Teste completo em aparelho e uma semana de uso | [app](../../openspec/changes/modo-rua/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/modo-rua/proposal.md) |
| Organizar telas | Em produção | Roteiro completo em dois aparelhos e medição de desempenho | [app](../../openspec/changes/organizar-telas/proposal.md) |
| Página de entrada que apresenta o produto | Em produção | Conferência em aparelho e medição de desempenho | [app](../../openspec/changes/entrada-travessia/proposal.md) |
| Widget do Android | Em andamento | Três tamanhos e uma semana de uso | [app](../../openspec/changes/widget-android/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/widget-android/proposal.md) |
| Previdência por extrato e renda fixa por contrato | Em andamento | Contrato do título no Raio-X, devolução de parte do valor aplicado mostrada como amortização e reflexo no imposto | [app](../../openspec/changes/previdencia-renda-fixa-e-sinais-twr/proposal.md) |
| Correção de movimentação registrada | Em produção | Conferência no produto publicado | [app](../../openspec/changes/edicao-de-lancamentos/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/edicao-de-lancamentos/proposal.md) |
| Medição de uso | Em andamento | Medir as áreas do app e montar o painel | [app](../../openspec/changes/medicao-de-produto/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/medicao-de-produto/proposal.md) |

### Carteira e cálculo

| Mudança | Estado | O que falta | Plano |
|---|---|---|---|
| Patrimônio dia a dia, com o maior valor e a maior queda | Em produção | Conferência no produto publicado | [app](../../openspec/changes/patrimonio-diario/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/patrimonio-diario/proposal.md) |
| Lista de pendências só com o que importa | Em produção | Conferência no produto publicado | [app](../../openspec/changes/pendencias-da-carteira/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/pendencias-da-carteira/proposal.md) |
| Plano de previdência como um ativo só | Em produção | Conferência do titular | [app](../../openspec/changes/previdencia-um-ativo/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/previdencia-um-ativo/proposal.md) |
| Recálculo sem aviso de falha indevido | Em produção | Conferência no próximo recálculo | [app](../../openspec/changes/recalculo-sem-aviso-falso/proposal.md) |
| Meses estimados na rentabilidade do ativo | Em produção | Conferência no produto publicado | [app](../../openspec/changes/meses-estimados-do-ativo/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/meses-estimados-do-ativo/proposal.md) |
| Meses do ativo mantidos depois de um registro | Em produção | Conferência no produto publicado | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/meses-do-ativo-apos-lancamento/proposal.md) |
| Motivo quando falta provento de um ativo | Em andamento | Mostrar o motivo no app, se for o caso, e conferir | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/cobertura-de-proventos/proposal.md) |
| Soma anual de proventos sem repetição | Em produção | Conferência no produto publicado | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/proventos-em-dobro/proposal.md) |
| Três correções de leitura em risco, gráfico e calendário | Em produção | Conferência no produto publicado | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/achados-telas-producao/proposal.md) |

### Dados de mercado

| Mudança | Estado | O que falta | Plano |
|---|---|---|---|
| Fonte contratada (BRAPI) como principal para a bolsa brasileira | Em andamento | Comparar as fontes e retirar os caminhos antigos | [app](../../openspec/changes/brapi-fonte-principal/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/brapi-fonte-principal/proposal.md) |
| Resultados e indicadores de empresas e fundos pela fonte contratada | Em andamento | Comparar por indicador e desligar as fontes antigas | [app](../../openspec/changes/brapi-fundamentos/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/brapi-fundamentos/proposal.md) |
| Notícias com relevância, agenda de resultados, opções e alertas avaliados sem o app aberto | Em andamento | Ligar a avaliação automática dos alertas e testar um aviso | [app](../../openspec/changes/brapi-acompanhamento/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/brapi-acompanhamento/proposal.md) |
| Duas vacâncias e origem do rendimento em fundos imobiliários | Em produção | Conferência no produto publicado | [app](../../openspec/changes/fii-vacancia-e-dy/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/fii-vacancia-e-dy/proposal.md) |
| Preço de ações dos Estados Unidos e de cripto em Explorar | Em andamento | Explicar no app quando falta o preço e conferir | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/preco-eua-e-cripto/proposal.md) |
| Coleta de proventos que não trava por um ativo sem resposta | Em produção | Conferência na próxima coleta | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/proventos-sem-resposta/proposal.md) |
| Histórico longo de proventos aceito na coleta | Em produção | Conferência na próxima coleta | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/limite-do-historico-oficial/proposal.md) |
| Coleta oficial na virada do ano | Em produção | Conferência na próxima coleta | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/virada-do-ano-na-coleta-oficial/proposal.md) |
| Menos consultas repetidas e limites ajustáveis | Em andamento | Medir o consumo e concluir a limpeza | [app](../../openspec/changes/recargas-e-configuracao/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/recargas-e-configuracao/proposal.md) |

### Confiança e qualidade

| Mudança | Estado | O que falta | Plano |
|---|---|---|---|
| Aceite financeiro e fiscal com documentos independentes | Planejada | Tudo: conferências, matriz fiscal e revisor | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/homologacao-financeira-fiscal/proposal.md) |
| Conferência do app com a carteira real | Planejada | Tudo | [app](../../openspec/changes/homologacao-carteira-real/proposal.md) |
| Acessibilidade em aparelho e com pessoas | Planejada | Tudo: leitor de tela, teclado e teste com cinco pessoas | [app](../../openspec/changes/acessibilidade-em-aparelho/proposal.md) |
| Revisão geral de segurança e qualidade | Em andamento | Auditoria e correções | [app](../../openspec/changes/revisao-geral/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/revisao-geral/proposal.md) |
| Documentação do produto e ajuda de quem usa | Em andamento | As demais páginas e o item de ajuda no app | [app](../../openspec/changes/documentacao-do-produto/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/documentacao-do-produto/proposal.md) |
| Testes e publicação mais rápidos | Em produção | Comparar os tempos com as metas | [app](../../openspec/changes/esteira-rapida/proposal.md) e [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/esteira-rapida/proposal.md) |
| Serviço de dados com o login no endereço do produto | Em andamento | Conferir a configuração e testar | [API](https://github.com/brunoborghi/comprei-no-topo-api/blob/main/openspec/changes/login-oauth-dominio-proprio/proposal.md) |

A ordem em que elas avançam está em [Rumo](rumo.md).

Conferido em 2027-01-02.
